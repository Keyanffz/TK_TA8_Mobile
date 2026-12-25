import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/konfigurasi.dart';
import 'galat_api.dart';

final klienApiProvider = Provider<KlienApi>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: alamatApi,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );
  final klien = KlienApi(dio);
  ref.onDispose(klien.tutup);
  return klien;
});

class KlienApi {
  KlienApi(this._dio);

  final Dio _dio;
  final _penolakanSesi = StreamController<GalatApi>.broadcast();

  String? token;

  /// Backend menolak token atau akun yang sedang dipakai, di endpoint mana pun.
  Stream<GalatApi> get penolakanSesi => _penolakanSesi.stream;

  void tutup() {
    _dio.close();
    _penolakanSesi.close();
  }

  Future<T> get<T>(
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? query,
  }) => _kirim('GET', path, baca, query: query);

  Future<T> post<T>(
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? isi,
  }) => _kirim('POST', path, baca, isi: isi);

  Future<T> put<T>(
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? isi,
  }) => _kirim('PUT', path, baca, isi: isi);

  /// [baca] menerima isi `data` dari balasan `{ success, message, data, meta }`.
  Future<T> _kirim<T>(
    String metode,
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? isi,
  }) async {
    final tokenDipakai = token;
    final Response<dynamic> respons;
    try {
      respons = await _dio.request<dynamic>(
        path,
        data: isi,
        queryParameters: query,
        options: Options(
          method: metode,
          headers: {
            if (tokenDipakai != null) 'Authorization': 'Bearer $tokenDipakai',
          },
        ),
      );
    } on DioException catch (e) {
      final galat = GalatApi.dariDio(e);
      // Penolakan dari token lama tidak boleh mengeluarkan sesi yang baru dibuat.
      if (galat.menolakSesi && tokenDipakai != null && tokenDipakai == token) {
        _penolakanSesi.add(galat);
      }
      throw galat;
    }

    // Wi-Fi yang minta login dulu membalas 200 berisi halaman HTML.
    final badan = respons.data;
    if (badan is! Map<String, dynamic>) throw const GalatApi.jaringan();
    return baca(badan['data']);
  }
}
