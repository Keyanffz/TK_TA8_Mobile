import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/models/absensi.dart' show Posisi;

final lokasiHpProvider = Provider<LokasiHp>((_) => LokasiHp());

/// Sebab lokasi tidak bisa dibaca, dan tombol yang memperbaikinya.
enum HalanganLokasi {
  ditolak(
    'Lokasi belum diizinkan sehingga absen ini belum dapat dikirim.',
    'Izinkan Lokasi',
  ),

  /// Android tidak mau menanyakannya lagi.
  ditolakTerus(
    'Lokasi belum diizinkan. Di Pengaturan HP, buka Izin, lalu izinkan Lokasi.',
    'Buka Pengaturan',
  ),
  perkiraan(
    'Baru lokasi perkiraan yang diizinkan. Di Pengaturan HP, buka Izin, pilih Lokasi, lalu nyalakan lokasi akurat.',
    'Buka Pengaturan',
  ),
  mati('Lokasi di HP ini sedang mati.', 'Nyalakan Lokasi'),
  tidakTerbaca(
    'Lokasi Anda belum terbaca. Pindahlah ke tempat terbuka atau ke dekat jendela.',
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

  /// Tawaran itu benar-benar ditolak, bukan hanya terlambat dijawab.
  bool _menolak = false;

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
      _hanyaGps = _menolak = false;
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
    final (:posisi, :ditolak) = await _baca(cukup);
    if (posisi != null) return posisi;
    if (ditolak && !_hanyaGps) {
      _hanyaGps = _menolak = true;
      return (await _baca(cukup)).posisi;
    }
    // Waktunya habis tanpa satu bacaan pun, bisa jadi karena tawaran Google masih terbuka dan belum dijawab. Percobaan
    // berikutnya memakai cara yang satunya, supaya menjawabnya tidak langsung memunculkan tawaran yang sama.
    if (!_menolak) _hanyaGps = !_hanyaGps;
    return null;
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
