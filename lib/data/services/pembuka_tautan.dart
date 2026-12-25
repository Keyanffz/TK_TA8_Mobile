import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final pembukaTautanProvider = Provider<PembukaTautan>(
  (ref) => const PembukaTautan(),
);

class PembukaTautan {
  const PembukaTautan();

  static const _skema = {'https', 'http', 'mailto', 'tel'};

  /// Alamat yang boleh dibuka, atau null. Skema lain bisa menjalankan aplikasi lain di HP.
  static Uri? periksa(String alamat) {
    final uri = Uri.tryParse(alamat.trim());
    return uri != null && _skema.contains(uri.scheme) ? uri : null;
  }

  /// False kalau tidak ada aplikasi yang bisa membukanya.
  Future<bool> buka(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
