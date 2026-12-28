import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/data_anak.dart';
import '../services/klien_api.dart';

final anakRepositoryProvider = Provider<AnakRepository>(
  (ref) => AnakRepository(ref.watch(klienApiProvider)),
);

class AnakRepository {
  const AnakRepository(this._klien);

  final KlienApi _klien;

  Future<DataAnak> detail(int id) => _klien.get(
    '/murid/$id',
    (data) => DataAnak.fromJson(data as Map<String, dynamic>),
  );

  /// Mengisi yang masih kosong di formulir anak, dari `FormulirAnak.kiriman`. Mengembalikan datanya yang terbaru.
  Future<DataAnak> lengkapi(int id, Map<String, dynamic> isi) => _klien.patch(
    '/wali/anak/$id',
    (data) => DataAnak.fromJson(data as Map<String, dynamic>),
    isi: isi,
  );

  /// Menautkan kakak atau adik yang sudah bersekolah di sini. Mengembalikan id-nya.
  Future<int> tambah({
    required String nis,
    required DateTime tanggalLahir,
    required HubunganAnak hubungan,
  }) => _klien.post(
    '/wali/tambah-anak',
    (data) => (data as Map<String, dynamic>)['id'] as int,
    isi: {
      'nis': nis,
      'tanggal_lahir': tanggalLahir.toIso8601String().substring(0, 10),
      'hubungan': hubungan.name,
    },
  );
}
