import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/absensi_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/kamera_hp.dart';
import '../../data/services/lokasi_hp.dart';
import '../../domain/models/absensi.dart';
import '../notifikasi/notifikasi_view_model.dart';
import 'absensi_view_model.dart';

/// Yang sudah diisi sebelum foto diambil. Ikut disimpan selama kamera terbuka, karena Android bisa mematikan app.
class IsianAbsen {
  const IsianAbsen(
    this.mode, {
    this.idSusulan,
    this.berhalangan,
    this.keterangan = '',
  });

  factory IsianAbsen.dariTeks(String teks) {
    final json = jsonDecode(teks) as Map<String, dynamic>;
    return IsianAbsen(
      ModeAbsen.values.byName(json['mode'] as String),
      idSusulan: json['idSusulan'] as int?,
      berhalangan: switch (json['berhalangan']) {
        final String nilai => StatusAbsensi.dariApi(nilai),
        _ => null,
      },
      keterangan: json['keterangan'] as String,
    );
  }

  final ModeAbsen mode;
  final int? idSusulan;

  /// Izin atau sakit.
  final StatusAbsensi? berhalangan;
  final String keterangan;

  String keTeks() => jsonEncode({
    'mode': mode.name,
    'idSusulan': idSusulan,
    'berhalangan': berhalangan?.nilaiApi,
    'keterangan': keterangan,
  });
}

typedef AbsenTerputus = ({IsianAbsen isian, File foto});

/// Penanda foto lampiran koreksi, yang alurnya tidak dibuka lagi kalau app dimatikan Android.
const untukLampiran = 'lampiran';

/// Alur yang fotonya diambil sesaat sebelum app dimatikan Android, atau null.
Future<AbsenTerputus?> pulihkanAbsen(KameraHp kamera) async {
  final sisa = await kamera.tertinggal();
  if (sisa == null) return null;
  if (sisa.untuk == untukLampiran) {
    await kamera.buang();
    return null;
  }
  return (isian: IsianAbsen.dariTeks(sisa.untuk), foto: sisa.foto);
}

sealed class KeadaanLokasi {
  const KeadaanLokasi();
}

class LokasiDicari extends KeadaanLokasi {
  const LokasiDicari();
}

class LokasiTerbaca extends KeadaanLokasi {
  const LokasiTerbaca(this.posisi);

  final Posisi posisi;
}

class LokasiTerhalang extends KeadaanLokasi {
  const LokasiTerhalang(this.sebab);

  final HalanganLokasi sebab;
}

/// [lokasi] null untuk absen yang tidak memakai lokasi.
typedef KeadaanAbsen = ({KeadaanLokasi? lokasi, File? foto, String? galatFoto});

final absenProvider =
    NotifierProvider.autoDispose<AbsenViewModel, KeadaanAbsen>(
      AbsenViewModel.new,
    );

/// Lokasi dan foto dari satu alur absen. Keduanya bertahan kalau kirimannya gagal, dan dibuang saat halamannya ditutup.
class AbsenViewModel extends Notifier<KeadaanAbsen> {
  LokasiHp get _hp => ref.read(lokasiHpProvider);

  @override
  KeadaanAbsen build() {
    ref.onDispose(ref.watch(kameraHpProvider).buang);
    return (lokasi: null, foto: null, galatFoto: null);
  }

  set _lokasi(KeadaanLokasi lokasi) =>
      state = (lokasi: lokasi, foto: state.foto, galatFoto: state.galatFoto);

  void pakaiFoto(File? foto, {String? galat}) =>
      state = (lokasi: state.lokasi, foto: foto, galatFoto: galat);

  /// Selesai begitu pencariannya mulai, supaya kamera tidak menutupi pertanyaan izin dari Android.
  /// False kalau ada yang harus dibereskan dulu.
  Future<bool> cariLokasi() async {
    _lokasi = const LokasiDicari();
    final sebab = await _hp.halangan(minta: true);
    if (!ref.mounted) return false;
    if (sebab != null) {
      _lokasi = LokasiTerhalang(sebab);
      return false;
    }
    _baca();
    return true;
  }

  /// Dipanggil saat app dibuka kembali, misalnya dari Pengaturan HP. Tidak bertanya izin lagi.
  Future<void> periksaLokasiLagi() async {
    if (state.lokasi is! LokasiTerhalang) return;
    final sebab = await _hp.halangan(minta: false);
    if (!ref.mounted) return;
    if (state.lokasi case LokasiTerhalang(sebab: final lama)) {
      if (sebab == null) {
        _lokasi = const LokasiDicari();
        await _baca();
      } else if (sebab != HalanganLokasi.ditolak ||
          lama != HalanganLokasi.ditolakTerus) {
        // Tanpa bertanya, Android tidak menyebut bahwa izinnya ditolak seterusnya.
        _lokasi = LokasiTerhalang(sebab);
      }
    }
  }

  Future<void> atasi(HalanganLokasi sebab) async => switch (sebab) {
    HalanganLokasi.ditolak || HalanganLokasi.tidakTerbaca => await cariLokasi(),
    _ => await _hp.bukaPengaturan(sebab),
  };

  Future<void> _baca() async {
    final posisi = await _hp.cari(
      cukup: (p) =>
          !ref.mounted ||
          (ref.read(absensiHariIniProvider).value?.jelas(p) ?? false),
    );
    if (!ref.mounted) return;
    _lokasi = posisi == null
        ? const LokasiTerhalang(HalanganLokasi.tidakTerbaca)
        : LokasiTerbaca(posisi);
  }

  Future<void> ambilFoto(IsianAbsen isian, {bool galeri = false}) async {
    final kamera = ref.read(kameraHpProvider);
    File? foto;
    String? galat;
    try {
      foto = await kamera.ambil(untuk: isian.keTeks(), galeri: galeri);
    } on PlatformException catch (_) {
      galat = galeri ? 'Foto itu tidak bisa dibuka. Pilih foto lain.' : 'Kamera tidak bisa dibuka. Tutup aplikasi lain yang memakai kamera, lalu coba lagi.';
    }
    if (!ref.mounted) {
      // Halamannya sudah tertutup selama kamera terbuka, misalnya karena jam absennya tutup.
      await kamera.buang();
    } else if (foto != null || galat != null) {
      pakaiFoto(foto ?? state.foto, galat: galat);
    }
  }

  /// Kalimat dari backend, misalnya "Absen masuk tercatat pukul 07:02."
  Future<String> kirim(IsianAbsen isian) async {
    final foto = state.foto;
    if (foto == null || !foto.existsSync()) {
      const pesan = 'Foto tadi sudah tidak ada di HP. Ambil foto lagi.';
      pakaiFoto(null, galat: pesan);
      throw const GalatApi(KodeGalat.isianSalah, pesan);
    }
    final isi = foto.readAsBytesSync();
    final repo = ref.read(absensiRepositoryProvider);
    final pesan = isian.mode == ModeAbsen.susulan
        ? await repo.susulan(isian.idSusulan!, isi)
        : await repo.absen(
            jenis: switch (isian.mode) {
              ModeAbsen.pulang || ModeAbsen.pulangAwal => JenisAbsen.pulang,
              _ => JenisAbsen.masuk,
            },
            foto: isi,
            posisi: switch (state.lokasi) {
              LokasiTerbaca(:final posisi) => posisi,
              _ => null,
            },
            berhalangan: isian.berhalangan,
            keterangan: isian.keterangan.trim(),
          );
    if (ref.mounted) {
      ref
        ..invalidate(absensiHariIniProvider)
        ..invalidate(riwayatAbsensiProvider)
        ..invalidate(jumlahBelumDibacaProvider);
    }
    return pesan;
  }
}
