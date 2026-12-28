import 'dart:convert';

import 'package:dio/dio.dart';

enum KodeGalat {
  jaringan(null),
  sesiHabis('UNAUTHENTICATED'),
  dilarang('FORBIDDEN'),
  akunNonaktif('ACCOUNT_INACTIVE'),
  passwordWajibDiganti('PASSWORD_WAJIB_DIGANTI'),
  tidakDitemukan('NOT_FOUND'),
  isianSalah('VALIDATION_ERROR'),
  aturanBisnis('BUSINESS_RULE'),
  terlaluSering('TOO_MANY_REQUESTS'),
  server('SERVER_ERROR');

  const KodeGalat(this.kodeApi);

  final String? kodeApi;
}

class GalatApi implements Exception {
  const GalatApi(
    this.kode,
    this.pesan, {
    this.isian = const {},
    this.tungguDetik,
  });

  factory GalatApi.dariDio(DioException galat) {
    final respons = galat.response;
    if (respons == null) return const GalatApi.jaringan();

    final isi = _bacaIsi(respons.data);
    if (isi is! Map<String, dynamic>) return const GalatApi.server();

    final kode = KodeGalat.values.firstWhere(
      (k) => k.kodeApi != null && k.kodeApi == isi['code'],
      orElse: () => KodeGalat.server,
    );
    final pesan = isi['message'];
    final errors = isi['errors'];

    return GalatApi(
      kode,
      pesan is String && pesan.isNotEmpty ? pesan : _pesanServer,
      isian: errors is Map<String, dynamic>
          ? errors.map(
              (nama, daftar) => MapEntry(nama, '${(daftar as List).first}'),
            )
          : const {},
      tungguDetik: int.tryParse(respons.headers.value('retry-after') ?? ''),
    );
  }

  const GalatApi.jaringan()
    : this(
        KodeGalat.jaringan,
        'Tidak dapat terhubung ke server sekolah. Periksa koneksi internet HP, lalu coba lagi.',
      );

  const GalatApi.server() : this(KodeGalat.server, _pesanServer);

  /// Galat saat mengunduh file tiba sebagai byte, bukan JSON yang sudah dibaca.
  static dynamic _bacaIsi(dynamic isi) {
    if (isi is! List<int>) return isi;
    try {
      return jsonDecode(utf8.decode(isi));
    } on FormatException {
      return null;
    }
  }

  static const _pesanServer =
      'Server sekolah sedang bermasalah. Coba lagi dalam beberapa menit.';

  final KodeGalat kode;
  final String pesan;

  /// Pesan pertama tiap isian, dengan nama field dari API sebagai kunci.
  final Map<String, String> isian;

  /// Isi header `Retry-After`, hanya ada di balasan 429.
  final int? tungguDetik;

  bool get menolakSesi =>
      kode == KodeGalat.sesiHabis ||
      kode == KodeGalat.akunNonaktif ||
      kode == KodeGalat.passwordWajibDiganti;

  @override
  String toString() => 'GalatApi(${kode.name}): $pesan';
}

/// Bawaan Riverpod mengulang semua galat sampai 10 kali, dan selama itu layar tetap "memuat".
/// Di sini hanya galat jaringan, sekali, supaya pesannya cepat terlihat.
Duration? jedaCobaUlang(int percobaan, Object galat) {
  if (galat is! GalatApi || galat.kode != KodeGalat.jaringan) return null;
  return percobaan == 0 ? const Duration(seconds: 1) : null;
}
