import 'dart:async';

import 'package:app/data/services/lokasi_hp.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _GpsPalsu extends GeolocatorPlatform {
  LocationPermission izin = LocationPermission.whileInUse;
  LocationPermission jawaban = LocationPermission.whileInUse;
  LocationAccuracyStatus ketepatan = LocationAccuracyStatus.precise;
  bool menyala = true;
  int ditanya = 0;
  int pengaturanApp = 0;
  int pengaturanLokasi = 0;
  Stream<Position> bacaan = const Stream.empty();

  /// Bacaan dari GPS saja, tanpa bantuan Google.
  Stream<Position>? bacaanGps;
  final List<bool> hanyaGps = [];

  @override
  Future<LocationPermission> checkPermission() async => izin;

  @override
  Future<LocationPermission> requestPermission() async {
    ditanya++;
    return izin = jawaban;
  }

  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() async => ketepatan;

  @override
  Future<bool> isLocationServiceEnabled() async => menyala;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) {
    final gpsSaja = (locationSettings! as AndroidSettings).forceLocationManager;
    hanyaGps.add(gpsSaja);
    return gpsSaja ? bacaanGps ?? bacaan : bacaan;
  }

  @override
  Future<bool> openAppSettings() async => ++pengaturanApp > 0;

  @override
  Future<bool> openLocationSettings() async => ++pengaturanLokasi > 0;
}

Position _bacaan(double akurasi) => Position(
  latitude: -6.99,
  longitude: 110.42,
  timestamp: DateTime(2026),
  accuracy: akurasi,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late _GpsPalsu gps;
  late LokasiHp hp;

  setUp(() {
    GeolocatorPlatform.instance = gps = _GpsPalsu();
    hp = LokasiHp(batasTunggu: const Duration(milliseconds: 50));
  });

  test('izin ditanyakan sekali, hanya kalau diminta', () async {
    gps.izin = LocationPermission.denied;
    expect(await hp.halangan(minta: false), HalanganLokasi.ditolak);
    expect(gps.ditanya, 0);
    expect(await hp.halangan(minta: true), isNull);
    expect(await hp.halangan(minta: true), isNull);
    expect(gps.ditanya, 1);
  });

  for (final (nama, atur, hasil) in [
    (
      'ditolak',
      (_GpsPalsu g) => g.izin = g.jawaban = LocationPermission.denied,
      HalanganLokasi.ditolak,
    ),
    (
      'ditolak seterusnya',
      (_GpsPalsu g) => g
        ..izin = LocationPermission.denied
        ..jawaban = LocationPermission.deniedForever,
      HalanganLokasi.ditolakTerus,
    ),
    (
      'hanya lokasi perkiraan',
      (_GpsPalsu g) => g.ketepatan = LocationAccuracyStatus.reduced,
      HalanganLokasi.perkiraan,
    ),
    ('lokasi mati', (_GpsPalsu g) => g.menyala = false, HalanganLokasi.mati),
  ]) {
    test(nama, () async {
      atur(gps);
      expect(await hp.halangan(minta: true), hasil);
    });
  }

  test('berhenti di bacaan pertama yang cukup', () async {
    var dibatalkan = false;
    final sumber = StreamController<Position>(
      onCancel: () => dibatalkan = true,
    );
    gps.bacaan = sumber.stream;
    [900.0, 0.0, 40.0, 5.0].map(_bacaan).forEach(sumber.add);

    final posisi = await hp.cari(cukup: (p) => p.akurasi <= 100);
    expect(posisi?.akurasi, 40);
    expect(dibatalkan, isTrue);
  });

  test('kalau waktunya habis, dipakai bacaan yang paling tepat', () async {
    final sumber = StreamController<Position>();
    gps.bacaan = sumber.stream;
    [900.0, 250.0, 600.0].map(_bacaan).forEach(sumber.add);
    final posisi = await hp.cari(cukup: (_) => false);
    expect(posisi?.akurasi, 250);
  });

  test('null kalau tidak ada bacaan atau GPS-nya galat', () async {
    gps.bacaan = StreamController<Position>().stream;
    expect(await hp.cari(cukup: (_) => true), isNull);
    gps
      ..bacaan = Stream.error(const LocationServiceDisabledException())
      ..bacaanGps = Stream.error(const LocationServiceDisabledException());
    expect(await hp.cari(cukup: (_) => true), isNull);
  });

  test('tawaran Google yang ditolak tidak diulang, GPS saja cukup', () async {
    gps
      ..bacaan = Stream.error(const LocationServiceDisabledException())
      ..bacaanGps = Stream.value(_bacaan(15)).asBroadcastStream();
    expect((await hp.cari(cukup: (_) => true))?.akurasi, 15);
    expect(gps.hanyaGps, [false, true]);

    gps.bacaanGps = Stream.value(_bacaan(9));
    expect((await hp.cari(cukup: (_) => true))?.akurasi, 9);
    expect(gps.hanyaGps, [false, true, true]);

    // Setelah lokasinya sempat dimatikan, bantuan Google dicoba lagi.
    gps.menyala = false;
    await hp.halangan(minta: false);
    gps.bacaan = Stream.value(_bacaan(5));
    expect((await hp.cari(cukup: (_) => true))?.akurasi, 5);
  });

  test(
    'tawaran Google yang lama tidak dijawab tidak langsung diulang',
    () async {
      gps
        ..bacaan = StreamController<Position>.broadcast().stream
        ..bacaanGps = StreamController<Position>.broadcast().stream;
      expect(await hp.cari(cukup: (_) => true), isNull);
      expect(await hp.cari(cukup: (_) => true), isNull);
      // GPS saja juga tidak terbaca, misalnya di dalam gedung, jadi bantuan Google dicoba lagi.
      expect(await hp.cari(cukup: (_) => true), isNull);
      expect(gps.hanyaGps, [false, true, false]);
    },
  );

  test('pengaturan yang dibuka sesuai halangannya', () async {
    await hp.bukaPengaturan(HalanganLokasi.mati);
    await hp.bukaPengaturan(HalanganLokasi.perkiraan);
    expect((gps.pengaturanLokasi, gps.pengaturanApp), (1, 1));
  });

  test('galat dari HP tidak menghentikan app', () async {
    GeolocatorPlatform.instance = _GpsRusak();
    expect(await hp.halangan(minta: true), HalanganLokasi.mati);
  });
}

class _GpsRusak extends _GpsPalsu {
  @override
  Future<bool> isLocationServiceEnabled() =>
      throw PlatformException(code: 'rusak');
}
