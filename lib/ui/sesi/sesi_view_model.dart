import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/anak_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/galat_api.dart';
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

  /// Sebab wali dikeluarkan, ditampilkan di halaman masuk.
  final String? pesan;
}

class SudahMasuk extends Sesi {
  const SudahMasuk(this.pengguna, {this.idAnakTerpilih});

  final Pengguna pengguna;
  final int? idAnakTerpilih;

  Anak? get anakAktif => pengguna.anakAktif(idAnakTerpilih);
}

final sesiProvider = AsyncNotifierProvider<SesiViewModel, Sesi>(
  SesiViewModel.new,
);

class SesiViewModel extends AsyncNotifier<Sesi> {
  static const _sesiHabis = 'Sesi Anda sudah berakhir. Silakan masuk lagi.';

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
      return SudahMasuk(
        await _auth.saya(),
        idAnakTerpilih: int.tryParse(idAnak ?? ''),
      );
    } on GalatApi catch (galat) {
      if (!galat.menolakSesi) rethrow;
      return _hapusSesi(galat);
    }
  }

  Future<void> masuk({required String nis, required String password}) async {
    final hasil = await _auth.masuk(nis: nis, password: password);
    _klien.token = hasil.token;
    await _penyimpanan.tulis(KunciSimpan.token, hasil.token);
    state = AsyncData(SudahMasuk(hasil.pengguna));
  }

  Future<void> gantiPassword({
    required String lama,
    required String baru,
    required String ulangi,
  }) async {
    await _auth.gantiPassword(lama: lama, baru: baru, ulangi: ulangi);
    final sesi = state.value;
    if (sesi is SudahMasuk) _perbarui(sesi.pengguna.setelahGantiPassword());
  }

  Future<void> simpanProfil({
    required String nama,
    required String noHp,
    required String alamat,
    required String pekerjaan,
    required String? nik,
  }) async => _perbarui(
    await _auth.simpanProfil(
      nama: nama,
      noHp: noHp,
      alamat: alamat,
      pekerjaan: pekerjaan,
      nik: nik,
    ),
  );

  /// Menautkan anak lain ke akun ini, lalu menampilkan datanya.
  Future<void> tambahAnak({
    required String nis,
    required DateTime tanggalLahir,
    required HubunganAnak hubungan,
  }) async {
    final id = await ref
        .read(anakRepositoryProvider)
        .tambah(nis: nis, tanggalLahir: tanggalLahir, hubungan: hubungan);
    _perbarui(await _auth.saya());
    await pilihAnak(id);
  }

  Future<void> pilihAnak(int id) async {
    final sesi = state.value;
    if (sesi is! SudahMasuk) return;
    state = AsyncData(SudahMasuk(sesi.pengguna, idAnakTerpilih: id));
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
      SudahMasuk(
        pengguna,
        idAnakTerpilih: sesi is SudahMasuk ? sesi.idAnakTerpilih : null,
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
    return BelumMasuk(
      pesan: switch (sebab?.kode) {
        null => null,
        KodeGalat.akunNonaktif => sebab!.pesan,
        _ => _sesiHabis,
      },
    );
  }
}
