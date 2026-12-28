import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../config/konfigurasi.dart';
import 'galat_api.dart';

final akunGoogleProvider = Provider<AkunGoogle>((_) => AkunGoogle());

class AkunGoogle {
  AkunGoogle([this._minta = _mintaGoogle]);

  final Future<String?> Function() _minta;
  static Future<void>? _siap;

  static Future<String?> _mintaGoogle() async {
    await (_siap ??= GoogleSignIn.instance.initialize(
      serverClientId: idKlienGoogle,
    ));
    return (await GoogleSignIn.instance.authenticate()).authentication.idToken;
  }

  /// ID token akun yang dipilih guru di layar Google, untuk diperiksa backend.
  Future<String> pilih() async {
    try {
      return await _minta() ?? (throw _tidakBisa);
    } on GoogleSignInException catch (galat) {
      throw switch (galat.code) {
        // Android juga menyebutnya batal kalau app ini belum terdaftar di Google, lihat docs/google.md.
        GoogleSignInExceptionCode.canceled => _belumMemilih,
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError => _belumSiap,
        _ => _tidakBisa,
      };
    }
  }

  static const _belumMemilih = GalatApi(
    KodeGalat.aturanBisnis,
    'Anda belum masuk. Tekan Masuk dengan Google lagi, lalu pilih akun Anda.',
  );
  static const _belumSiap = GalatApi(
    KodeGalat.aturanBisnis,
    'Masuk dengan Google belum dapat digunakan di aplikasi ini. Beri tahu Kepala Sekolah.',
  );
  static const _tidakBisa = GalatApi(
    KodeGalat.aturanBisnis,
    'Akun Google tidak dapat dibuka di HP ini. Pastikan akun Anda sudah terdaftar di Pengaturan HP dan internet menyala, lalu coba lagi.',
  );
}
