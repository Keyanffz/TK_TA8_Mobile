import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/anak_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/akun_google.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/kamera_hp.dart';
import '../../data/services/klien_api.dart';
import '../../data/services/pembuka_berkas.dart';
import '../../data/services/penyimpanan.dart';
import '../../data/services/push_hp.dart';
import '../../domain/models/data_anak.dart';
import '../../domain/models/pengguna.dart';

sealed class Sesi {
  const Sesi();
}

class BelumMasuk extends Sesi {
  const BelumMasuk({this.pesan});

  /// Sebab pengguna dikeluarkan, ditampilkan di halaman masuk.
  final String? pesan;
}

/// Guru atau Kepala Sekolah yang sudah masuk.
class StafMasuk extends Sesi {
  const StafMasuk(this.staf);

  final Staf staf;
}

/// Wali murid yang sudah masuk.
class WaliMasuk extends Sesi {
  const WaliMasuk(this.pengguna, {this.idAnakTerpilih});

  final Pengguna pengguna;
  final int? idAnakTerpilih;

  Anak? get anakAktif => pengguna.anakAktif(idAnakTerpilih);
}

final sesiProvider = AsyncNotifierProvider<SesiViewModel, Sesi>(
  SesiViewModel.new,
);

/// Akun guru atau Kepala Sekolah yang sedang masuk, atau null.
final idStafProvider = Provider<int?>(
  (ref) => switch (ref.watch(sesiProvider).value) {
    StafMasuk(:final staf) => staf.id,
    _ => null,
  },
);

class SesiViewModel extends AsyncNotifier<Sesi> {
  static const _sesiHabis = 'Sesi Anda sudah berakhir. Silakan masuk kembali.';

  KlienApi get _klien => ref.read(klienApiProvider);
  AuthRepository get _auth => ref.read(authRepositoryProvider);
  Penyimpanan get _penyimpanan => ref.read(penyimpananProvider);

  @override
  Future<Sesi> build() async {
    final langganan = _klien.penolakanSesi.listen(_tanganiPenolakan);
    ref.onDispose(langganan.cancel);

    final token = await _penyimpanan.baca(KunciSimpan.token);
    if (token == null) {
      // Diulang di sini karena menghapusnya butuh internet, dan wali bisa keluar saat tidak ada internet.
      unawaited(ref.read(pushHpProvider).lupakan());
      return const BelumMasuk();
    }

    _klien.token = token;
    final idAnak = await _penyimpanan.baca(KunciSimpan.anakTerpilih);
    try {
      return _sesi(await _auth.saya(), int.tryParse(idAnak ?? ''));
    } on GalatApi catch (galat) {
      if (!galat.menolakSesi) rethrow;
      return _hapusSesi(galat);
    }
  }

  /// [nama] berisi NIS anak, atau email untuk Kepala Sekolah.
  /// [saatDiterima] ditunggu sebelum sesinya berganti, karena pergantian itu yang menutup halamannya.
  Future<void> masuk({
    required String nama,
    required String password,
    Future<void> Function()? saatDiterima,
  }) async =>
      _mulai(await _auth.masuk(nama: nama, password: password), saatDiterima);

  Future<void> masukGoogle() async => _mulai(
    await _auth.masukGoogle(await ref.read(akunGoogleProvider).pilih()),
  );

  Future<void> _mulai(
    ({String token, Akun akun}) hasil, [
    Future<void> Function()? saatDiterima,
  ]) async {
    _klien.token = hasil.token;
    await _penyimpanan.tulis(KunciSimpan.token, hasil.token);
    await saatDiterima?.call();
    state = AsyncData(_sesi(hasil.akun));
  }

  static Sesi _sesi(Akun akun, [int? idAnak]) => switch (akun) {
    Pengguna() => WaliMasuk(akun, idAnakTerpilih: idAnak),
    Staf() => StafMasuk(akun),
  };

  Future<void> gantiPassword({
    required String lama,
    required String baru,
    required String ulangi,
    Future<void> Function()? saatDiterima,
  }) async {
    await _auth.gantiPassword(lama: lama, baru: baru, ulangi: ulangi);
    await saatDiterima?.call();
    final sesi = state.value;
    if (sesi is WaliMasuk) _perbarui(sesi.pengguna.setelahGantiPassword());
  }

  Future<void> simpanProfil({
    required String nama,
    required String noHp,
    required String alamat,
    required String pekerjaan,
    required String? nik,
    Future<void> Function()? saatDiterima,
  }) async {
    final pengguna = await _auth.simpanProfil(
      nama: nama,
      noHp: noHp,
      alamat: alamat,
      pekerjaan: pekerjaan,
      nik: nik,
    );
    await saatDiterima?.call();
    _perbarui(pengguna);
  }

  /// Menautkan anak lain ke akun ini, lalu menampilkan datanya.
  Future<void> tambahAnak({
    required String nis,
    required DateTime tanggalLahir,
    required HubunganAnak hubungan,
  }) async {
    final id = await ref
        .read(anakRepositoryProvider)
        .tambah(nis: nis, tanggalLahir: tanggalLahir, hubungan: hubungan);
    state = AsyncData(_sesi(await _auth.saya()));
    await pilihAnak(id);
  }

  Future<void> pilihAnak(int id) async {
    final sesi = state.value;
    if (sesi is! WaliMasuk) return;
    state = AsyncData(WaliMasuk(sesi.pengguna, idAnakTerpilih: id));
    await _penyimpanan.tulis(KunciSimpan.anakTerpilih, '$id');
  }

  /// Token di HP tetap dihapus walau server tidak terjangkau.
  Future<void> keluar() async {
    try {
      await _auth.keluar();
    } on GalatApi catch (_) {
    } finally {
      state = AsyncData(await _hapusSesi());
    }
  }

  void _perbarui(Pengguna pengguna) {
    final sesi = state.value;
    state = AsyncData(
      WaliMasuk(
        pengguna,
        idAnakTerpilih: sesi is WaliMasuk ? sesi.idAnakTerpilih : null,
      ),
    );
  }

  Future<void> _tanganiPenolakan(GalatApi galat) async {
    // Penolakan saat memuat sesi ditangani build().
    if (state.isLoading) return;
    if (galat.kode == KodeGalat.passwordWajibDiganti) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData(await _hapusSesi(galat));
  }

  Future<BelumMasuk> _hapusSesi([GalatApi? sebab]) async {
    _klien.token = null;
    unawaited(ref.read(pushHpProvider).lupakan());
    await _penyimpanan.kosongkan();
    await ref.read(pembukaBerkasProvider).bersihkan();
    await ref.read(kameraHpProvider).buang();
    await ref.read(kameraHpProvider).buangKegiatan();
    return BelumMasuk(
      pesan: switch (sebab?.kode) {
        null => null,
        KodeGalat.akunNonaktif => sebab!.pesan,
        _ => _sesiHabis,
      },
    );
  }
}
