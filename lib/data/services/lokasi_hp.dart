import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/models/absensi.dart' show Posisi;

final lokasiHpProvider = Provider<LokasiHp>((_) => LokasiHp());

/// Sebab lokasi tidak bisa dibaca, dan tombol yang memperbaikinya.
enum HalanganLokasi {
  ditolak(
    'Lokasi belum diizinkan, jadi absen ini belum bisa dikirim.',
    'Izinkan Lokasi',
  ),

  /// Android tidak mau menanyakannya lagi.
  ditolakTerus(
    'Lokasi belum diizinkan. Di Pengaturan HP, buka Izin, lalu izinkan Lokasi.',
    'Buka Pengaturan',
  ),
  perkiraan(
    'Yang diizinkan baru lokasi perkiraan. Di Pengaturan HP, buka Izin, Lokasi, lalu nyalakan lokasi akurat.',
    'Buka Pengaturan',
  ),
  mati('Lokasi di HP ini sedang mati.', 'Nyalakan Lokasi'),
  tidakTerbaca(
    'Lokasi Anda belum terbaca. Pindah ke tempat terbuka atau dekat jendela.',
    'Cari Lagi',
  );

  const HalanganLokasi(this.pesan, this.tombol);

  final String pesan;
  final String tombol;
}

/// Pembungkus GPS HP. Lokasi hanya dibaca selama halaman absen terbuka.
class LokasiHp {
  LokasiHp({this.batasTunggu = const Duration(seconds: 20)});

  final Duration batasTunggu;

  /// Google menawarkan menyalakan "Location Accuracy" setiap kali lokasi dicari selama itu mati.
  /// Yang menolaknya memakai GPS saja, supaya tidak ditanya terus.
  bool _hanyaGps = false;

  /// Null kalau lokasi siap dibaca. Pertanyaan izin dari Android hanya muncul kalau [minta].
  Future<HalanganLokasi?> halangan({required bool minta}) async {
    try {
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied && minta) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.deniedForever) {
        return HalanganLokasi.ditolakTerus;
      }
      if (izin == LocationPermission.denied) return HalanganLokasi.ditolak;
      if (await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced) {
        return HalanganLokasi.perkiraan;
      }
      if (await Geolocator.isLocationServiceEnabled()) return null;
      _hanyaGps = false;
      return HalanganLokasi.mati;
    } on PermissionRequestInProgressException {
      return HalanganLokasi.ditolak;
    } on PlatformException {
      return HalanganLokasi.mati;
    }
  }

  /// Bacaan pertama sering meleset jauh lalu membaik, jadi ditunggu sampai [cukup], paling lama [batasTunggu].
  /// Kalau tidak pernah cukup, hasilnya bacaan yang paling tepat, atau null kalau tidak ada.
  Future<Posisi?> cari({required bool Function(Posisi) cukup}) async {
    final hasil = await _baca(cukup);
    if (hasil.posisi != null || !hasil.ditolak || _hanyaGps) {
      return hasil.posisi;
    }
    _hanyaGps = true;
    return (await _baca(cukup)).posisi;
  }

  Future<({Posisi? posisi, bool ditolak})> _baca(
    bool Function(Posisi) cukup,
  ) async {
    Posisi? terbaik;
    var ditolak = false;
    final selesai = Completer<void>();
    void berhenti() {
      if (!selesai.isCompleted) selesai.complete();
    }

    final langganan =
        Geolocator.getPositionStream(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.best,
            intervalDuration: const Duration(seconds: 1),
            forceLocationManager: _hanyaGps,
          ),
        ).listen(
          (p) {
            // 0 berarti HP tidak tahu ketepatannya, dan backend menolaknya.
            if (p.accuracy <= 0 || p.accuracy > (terbaik?.akurasi ?? 100000)) {
              return;
            }
            final posisi = (
              latitude: p.latitude,
              longitude: p.longitude,
              akurasi: p.accuracy,
            );
            terbaik = posisi;
            if (cukup(posisi)) berhenti();
          },
          onError: (_) {
            ditolak = true;
            berhenti();
          },
          onDone: berhenti,
        );
    await selesai.future.timeout(batasTunggu, onTimeout: () {});
    await langganan.cancel();
    return (posisi: terbaik, ditolak: ditolak);
  }

  Future<void> bukaPengaturan(HalanganLokasi halangan) =>
      halangan == HalanganLokasi.mati
      ? Geolocator.openLocationSettings()
      : Geolocator.openAppSettings();
}
