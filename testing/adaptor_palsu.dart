import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Menggantikan jaringan di test. Lempar [DioException] dari [balas] untuk meniru koneksi putus.
class AdaptorPalsu implements HttpClientAdapter {
  AdaptorPalsu(this.balas);

  ResponseBody Function(RequestOptions) balas;
  final List<RequestOptions> permintaan = [];

  /// Selama belum selesai, kiriman selain GET belum dibalas.
  Future<void>? tahan;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    permintaan.add(options);
    if (options.onSendProgress != null) await requestStream?.drain<void>();
    if (options.method != 'GET') await tahan;
    return balas(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody balasanJson(
  Object isi, {
  int status = 200,
  Map<String, List<String>> header = const {},
}) {
  return ResponseBody.fromString(
    jsonEncode(isi),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
      ...header,
    },
  );
}

Never koneksiPutus(RequestOptions permintaan) =>
    throw DioException.connectionError(
      requestOptions: permintaan,
      reason: 'putus',
    );

/// Backend tiruan: isi `data` dipilih menurut path. Path yang tidak ada di [data] dibalas 404.
ResponseBody Function(RequestOptions) backend(Map<String, Object?> data) =>
    (permintaan) => data.containsKey(permintaan.path)
    ? balasanJson({
        'success': true,
        'message': 'Berhasil',
        'data': data[permintaan.path],
        'meta': data[permintaan.path] is List ? {'last_page': 1} : null,
      })
    : balasanJson({
        'success': false,
        'message': 'Data tidak ditemukan.',
        'code': 'NOT_FOUND',
        'errors': null,
      }, status: 404);
