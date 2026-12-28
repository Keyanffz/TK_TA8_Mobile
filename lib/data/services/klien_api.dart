import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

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

class HalamanData<T> {
  const HalamanData({
    required this.isi,
    required this.halaman,
    required this.masihAda,
  });

  final List<T> isi;
  final int halaman;
  final bool masihAda;
}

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

  /// Satu halaman dari daftar yang dipaginasi backend.
  Future<HalamanData<T>> daftar<T>(
    String path,
    T Function(Map<String, dynamic> json) baca, {
    required int halaman,
  }) async {
    final respons = await _minta(
      'GET',
      path,
      query: {'page': halaman, 'per_page': 20},
    );
    final badan = _badan(respons);
    final meta = badan['meta'] as Map<String, dynamic>;
    return HalamanData(
      isi: [
        for (final satu in badan['data'] as List)
          baca(satu as Map<String, dynamic>),
      ],
      halaman: halaman,
      masihAda: halaman < (meta['last_page'] as int),
    );
  }

  /// Untuk alamat bertanda tangan dari backend dan file di situs. Tokennya tidak ikut dikirim karena tidak dibutuhkan.
  Future<List<int>> unduhTautan(String url) async {
    final respons = await _minta(
      'GET',
      url,
      sebagai: ResponseType.bytes,
      denganToken: false,
    );
    return respons.data as List<int>;
  }

  /// Langsung ke file, untuk yang terlalu besar ditampung di memori. Tokennya tidak ikut dikirim.
  /// [FileSystemException] kalau filenya tidak bisa ditulis, misalnya penyimpanan HP penuh.
  Future<void> unduhKeFile(
    String url,
    String tujuan, {
    required void Function(int diterima) saatMaju,
  }) async {
    try {
      await _dio.download(
        url,
        tujuan,
        onReceiveProgress: (diterima, _) => saatMaju(diterima),
      );
    } on DioException catch (e) {
      if (e.error case final FileSystemException sebab) throw sebab;
      throw GalatApi.dariDio(e);
    }
  }

  /// Untuk file yang butuh token, misalnya kwitansi PDF.
  Future<List<int>> unduh(String path) async {
    final respons = await _minta('GET', path, sebagai: ResponseType.bytes);
    return respons.data as List<int>;
  }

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

  Future<T> patch<T>(
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? isi,
  }) => _kirim('PATCH', path, baca, isi: isi);

  /// Hasilnya hanya kalimat dari backend, misalnya "Akses absen susulan dicabut."
  Future<String> perintah(
    String metode,
    String path, {
    Map<String, dynamic>? isi,
  }) async => _badan(await _minta(metode, path, isi: isi))['message'] as String;

  /// Multipart dengan satu foto. Hasilnya kalimat dari backend, misalnya "Absen masuk tercatat pukul 07:02."
  Future<String> kirimFoto(
    String path,
    Uint8List foto, {
    String metode = 'POST',
    String bidang = 'foto',
    Map<String, dynamic> isi = const {},
  }) async {
    final respons = await _minta(
      metode,
      path,
      isi: FormData.fromMap({
        ...isi,
        bidang: MultipartFile.fromBytes(foto, filename: 'foto.jpg'),
      }),
      // Tanpa batas, kiriman di sinyal yang mati di tengah jalan menggantung bermenit-menit.
      batasKirim: const Duration(seconds: 45),
    );
    return _badan(respons)['message'] as String;
  }

  static const _potonganKirim = 32 * 1024;

  /// Multipart dengan beberapa foto sekaligus. [saatMaju] mendapat bagian yang sudah terkirim, dari 0 sampai 1.
  Future<T> kirimBanyakFoto<T>(
    String path,
    List<Uint8List> foto,
    T Function(dynamic data) baca, {
    Map<String, dynamic> isi = const {},
    required void Function(double terkirim) saatMaju,
  }) async {
    final form = FormData.fromMap(isi);
    for (final f in foto) {
      form.files.add(
        MapEntry(
          'foto[]',
          // Dipotong kecil supaya kemajuannya mengikuti yang benar-benar terkirim, bukan melompat per foto.
          MultipartFile.fromStream(
            () => Stream.fromIterable([
              for (var i = 0; i < f.length; i += _potonganKirim)
                Uint8List.sublistView(f, i, min(i + _potonganKirim, f.length)),
            ]),
            f.length,
            filename: 'foto.jpg',
          ),
        ),
      );
    }
    // Lamanya tergantung jumlah foto dan sinyalnya, jadi yang dibatasi lama berhentinya.
    final batal = CancelToken();
    Timer? macet;
    void maju(int terkirim, int total) {
      macet?.cancel();
      if (terkirim < total) {
        macet = Timer(const Duration(seconds: 30), batal.cancel);
      }
      saatMaju(total == 0 ? 1 : terkirim / total);
    }

    maju(0, 1);
    try {
      final respons = await _minta(
        'POST',
        path,
        isi: form,
        // Backend mengecilkan semua foto dulu sebelum membalas.
        batasBalasan: const Duration(seconds: 90),
        batal: batal,
        saatMaju: maju,
      );
      return baca(_badan(respons)['data']);
    } finally {
      macet?.cancel();
    }
  }

  /// [baca] menerima isi `data` dari balasan `{ success, message, data, meta }`.
  Future<T> _kirim<T>(
    String metode,
    String path,
    T Function(dynamic data) baca, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? isi,
  }) async {
    final respons = await _minta(metode, path, query: query, isi: isi);
    return baca(_badan(respons)['data']);
  }

  static Map<String, dynamic> _badan(Response<dynamic> respons) {
    final badan = respons.data;
    // Wi-Fi yang minta login dulu membalas 200 berisi halaman HTML.
    if (badan is! Map<String, dynamic>) throw const GalatApi.jaringan();
    return badan;
  }

  Future<Response<dynamic>> _minta(
    String metode,
    String path, {
    Map<String, dynamic>? query,
    Object? isi,
    ResponseType? sebagai,
    bool denganToken = true,
    Duration? batasKirim,
    Duration? batasBalasan,
    CancelToken? batal,
    void Function(int terkirim, int total)? saatMaju,
  }) async {
    final tokenDipakai = denganToken ? token : null;
    try {
      return await _dio.request<dynamic>(
        path,
        data: isi,
        queryParameters: query,
        cancelToken: batal,
        onSendProgress: saatMaju,
        options: Options(
          method: metode,
          responseType: sebagai,
          sendTimeout: batasKirim,
          receiveTimeout: batasBalasan,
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
  }
}
