import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pushHpProvider = Provider<PushHp>((ref) => PushHp());

enum IzinPush {
  nyala,
  belumDitanya,
  mati,

  /// Firebase tidak bisa dipakai di HP ini, jadi tidak ada yang perlu ditawarkan.
  tidakTersedia,
}

/// Notifikasi HP yang diketuk wali. [url] adalah path halaman web.
typedef KetukanPush = ({String? id, String url});

/// Pembungkus Firebase Cloud Messaging. Kegagalannya tidak boleh mengganggu bagian app yang lain.
class PushHp {
  PushHp([this._siapkan = _siapkanFirebase]);

  final Future<FirebaseMessaging?> Function() _siapkan;
  static const _batasMenghapus = Duration(seconds: 10);

  late final Future<FirebaseMessaging?> _fcm = _siapkan();
  Future<void> _penghapusan = Future.value();
  bool _ketukanAwalDiambil = false;

  static Future<FirebaseMessaging?> _siapkanFirebase() async {
    try {
      await Firebase.initializeApp();
      return FirebaseMessaging.instance;
    } on Exception {
      return null;
    }
  }

  Future<T?> _coba<T>(Future<T> Function(FirebaseMessaging fcm) aksi) async {
    final fcm = await _fcm;
    if (fcm == null) return null;
    try {
      return await aksi(fcm);
    } on Exception {
      return null;
    }
  }

  Future<IzinPush> izin() async =>
      _izin(await _coba((fcm) => fcm.getNotificationSettings()));

  /// Menampilkan pertanyaan izin milik Android, kalau Android masih mengizinkannya.
  Future<IzinPush> mintaIzin() async =>
      _izin(await _coba((fcm) => fcm.requestPermission()));

  static IzinPush _izin(NotificationSettings? pengaturan) =>
      switch (pengaturan?.authorizationStatus) {
        null => IzinPush.tidakTersedia,
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => IzinPush.nyala,
        AuthorizationStatus.notDetermined => IzinPush.belumDitanya,
        AuthorizationStatus.denied ||
        AuthorizationStatus.deniedPermanently => IzinPush.mati,
      };

  /// Alamat HP ini di Firebase (Firebase Installation ID), tujuan kiriman backend. Datang setelah [daftar].
  Stream<String> get alamat => _aliran((fcm) => fcm.onRegistered);

  /// Tidak ada [alamat] yang datang kalau HP tidak bisa menghubungi Google, misalnya tanpa Layanan Google Play.
  Future<void> daftar() async {
    // Tanpa menunggu, pendaftaran wali yang langsung masuk lagi bisa ikut terhapus.
    await _penghapusan;
    await _coba((fcm) => fcm.register());
  }

  /// Push yang datang saat app sedang dibuka. Android tidak menampilkannya sendiri.
  Stream<void> get datangSaatTerbuka =>
      _aliran((_) => FirebaseMessaging.onMessage);

  /// Termasuk ketukan yang membuka app dari keadaan tertutup.
  Stream<KetukanPush> get ketukan =>
      _aliran((fcm) async* {
        // Paketnya bisa memberikan ketukan yang sama lagi, padahal yang masuk sudah akun lain.
        if (!_ketukanAwalDiambil) {
          _ketukanAwalDiambil = true;
          final awal = await _coba((fcm) => fcm.getInitialMessage());
          if (awal != null) yield awal;
        }
        yield* FirebaseMessaging.onMessageOpenedApp;
      }).map(
        (pesan) => (
          id: pesan.data['id'] as String?,
          url: pesan.data['url'] as String? ?? '',
        ),
      );

  Stream<T> _aliran<T>(
    Stream<T> Function(FirebaseMessaging fcm) sumber,
  ) async* {
    final fcm = await _fcm;
    if (fcm != null) yield* sumber(fcm);
  }

  /// HP ini berhenti menerima push, juga saat backend tidak terjangkau.
  Future<void> lupakan() =>
      _penghapusan = _coba((fcm) => fcm.unregister().timeout(_batasMenghapus));
}
