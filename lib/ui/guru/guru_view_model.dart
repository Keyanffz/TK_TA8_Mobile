import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/absensi_guru_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/kamera_hp.dart';
import '../../domain/models/absensi.dart';
import '../../domain/models/absensi_guru.dart';
import '../../utils/format.dart';
import '../absensi/absen_view_model.dart';
import '../absensi/absensi_view_model.dart';
import '../core/form/form_view_model.dart';

/// Semua guru di satu tanggal. Daftar hari ini memuat ulang dirinya tiap menit, karena guru absen dari HP masing-masing.
final absensiHarianProvider = FutureProvider.autoDispose
    .family<AbsensiHarian, DateTime>((ref, tanggal) async {
      final harian = await ref
          .watch(absensiGuruRepositoryProvider)
          .harian(tanggal);
      if (ref.mounted && tanggal == hariIniDiSekolah()) {
        final pengingat = Timer(const Duration(minutes: 1), ref.invalidateSelf);
        ref.onDispose(pengingat.cancel);
      }
      return harian;
    });

/// Satu bulan, kuncinya tanggal 1 bulan itu.
final rekapGuruProvider = FutureProvider.autoDispose
    .family<List<RekapGuru>, DateTime>(
      (ref, bulan) => ref.watch(absensiGuruRepositoryProvider).rekap(bulan),
    );

/// Absensi satu orang dalam satu bulan. Kuncinya id akun dan tanggal 1 bulan itu.
final riwayatSeorangProvider = FutureProvider.autoDispose
    .family<List<HariAbsensi>, ({int id, DateTime bulan})>(
      (ref, k) =>
          ref.watch(absensiGuruRepositoryProvider).riwayat(k.id, k.bulan),
    );

final nomorGuruProvider = FutureProvider.autoDispose<Map<int, String>>(
  (ref) => ref.watch(absensiGuruRepositoryProvider).nomorHp(),
);

/// Swafoto orang lain hanya ada di memori selama halamannya terbuka.
final swafotoProvider = FutureProvider.autoDispose.family<Uint8List, int>(
  (ref, idAbsensi) async => Uint8List.fromList(
    await ref.watch(absensiGuruRepositoryProvider).foto(idAbsensi),
  ),
);

/// Lampiran koreksi yang berupa gambar, kuncinya alamatnya.
final fotoLampiranProvider = FutureProvider.autoDispose
    .family<Uint8List, String>(
      (ref, url) async => Uint8List.fromList(
        await ref.watch(absensiGuruRepositoryProvider).lampiran(url),
      ),
    );

typedef FotoDilampirkan = ({File? foto, String? galat});

final lampiranProvider =
    NotifierProvider.autoDispose<LampiranViewModel, FotoDilampirkan>(
      LampiranViewModel.new,
    );

/// Foto surat yang akan ikut dikirim. Dibuang dari HP saat halamannya ditutup.
class LampiranViewModel extends Notifier<FotoDilampirkan> {
  @override
  FotoDilampirkan build() {
    ref.onDispose(ref.watch(kameraHpProvider).buang);
    return (foto: null, galat: null);
  }

  Future<void> pilih() async {
    final kamera = ref.read(kameraHpProvider);
    File? foto;
    String? galat;
    try {
      foto = await kamera.ambil(untuk: untukLampiran, galeri: true);
    } on PlatformException catch (_) {
      galat = 'Foto itu tidak dapat dibuka. Pilih foto lain.';
    }
    if (!ref.mounted) {
      await kamera.buang();
    } else if (foto != null || galat != null) {
      state = (foto: foto ?? state.foto, galat: galat);
    }
  }

  void lepas() => state = (foto: null, galat: null);

  Uint8List? baca() {
    final foto = state.foto;
    if (foto == null) return null;
    if (foto.existsSync()) return foto.readAsBytesSync();
    lepas();
    throw const GalatApi(
      KodeGalat.isianSalah,
      'Foto sebelumnya sudah tidak ada di HP. Pilih foto itu lagi.',
    );
  }
}

final tindakanProvider =
    NotifierProvider.autoDispose<TindakanViewModel, KeadaanForm>(
      TindakanViewModel.new,
    );

/// Terpisah dari [tindakanProvider], karena halaman detail tetap ada di bawah form.
final cabutSusulanProvider =
    NotifierProvider.autoDispose<TindakanViewModel, KeadaanForm>(
      TindakanViewModel.new,
    );

/// Isian satu tindakan. [status] null untuk absen pulang dan akses susulan.
typedef IsianTindakan = ({
  StatusAbsensi? status,
  JenisAbsen jenis,
  String catatan,
});

/// Mengubah absensi seseorang, lalu memuat ulang semua yang menampilkannya.
class TindakanViewModel extends FormViewModel {
  AbsensiGuruRepository get _repo => ref.read(absensiGuruRepositoryProvider);

  /// [saatDiterima] mendapat kalimat dari backend, dan ditunggu sebelum formnya selesai.
  Future<GalatApi?> jalankan(
    TindakanAbsen tindakan,
    PesertaAbsensi peserta,
    IsianTindakan isian, {
    required Future<void> Function(String pesan) saatDiterima,
  }) => _kirim(() {
    final (:status, :jenis, :catatan) = isian;
    final HariAbsensi(:tanggal, :masuk) = peserta.hari;
    return switch (tindakan) {
      TindakanAbsen.koreksi => _repo.koreksi(
        masuk!.id,
        status: status!,
        catatan: catatan,
        lampiran: ref.read(lampiranProvider.notifier).baca(),
      ),
      TindakanAbsen.catatMasuk || TindakanAbsen.catatPulang => _repo.catat(
        idGuru: peserta.id,
        tanggal: tanggal,
        jenis: jenis,
        status: status,
        catatan: catatan,
        lampiran: ref.read(lampiranProvider.notifier).baca(),
      ),
      TindakanAbsen.susulan => _repo.beriSusulan(
        idGuru: peserta.id,
        tanggal: tanggal,
        jenis: jenis,
        catatan: catatan,
      ),
    };
  }, saatDiterima);

  /// Hasilnya kalimat untuk ditampilkan: dari backend, atau sebab gagalnya.
  Future<String> cabut(AksesSusulan akses) async {
    var hasil = '';
    final galat = await _kirim(
      () => _repo.cabutSusulan(akses.id),
      (pesan) async => hasil = pesan,
    );
    return galat?.pesan ?? hasil;
  }

  Future<GalatApi?> _kirim(
    Future<String> Function() aksi,
    Future<void> Function(String pesan) saatDiterima,
  ) async {
    // Bertahan walau halamannya ditutup selama mengirim, supaya daftarnya tetap dimuat ulang dan hasilnya diketahui.
    final tahan = ref.keepAlive();
    try {
      await kirim(() async {
        final pesan = await aksi();
        _muatUlang();
        await saatDiterima(pesan);
      });
      final galat = state.galat;
      // Ditolak karena absensinya sudah berubah sejak dimuat, misalnya gurunya baru saja absen.
      if (galat?.kode == KodeGalat.aturanBisnis) _muatUlang();
      return galat;
    } finally {
      tahan.close();
    }
  }

  void _muatUlang() => ref
    ..invalidate(absensiHarianProvider)
    ..invalidate(rekapGuruProvider)
    ..invalidate(riwayatSeorangProvider)
    // Kepala Sekolah juga bisa mengoreksi absennya sendiri.
    ..invalidate(absensiHariIniProvider)
    ..invalidate(riwayatAbsensiProvider);
}
