import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/beranda.dart';
import '../../domain/models/beranda_guru.dart';
import '../../domain/models/beranda_kepala_sekolah.dart';
import '../services/klien_api.dart';

final berandaRepositoryProvider = Provider<BerandaRepository>(
  (ref) => BerandaRepository(ref.watch(klienApiProvider)),
);

class BerandaRepository {
  const BerandaRepository(this._klien);

  final KlienApi _klien;

  Future<Beranda> ambil(int idAnak) => _klien.get(
    '/dashboard',
    (data) => Beranda.fromJson(data as Map<String, dynamic>),
    query: {'murid_id': idAnak},
  );

  Future<BerandaGuru> guru() => _klien.get(
    '/dashboard',
    (data) => BerandaGuru.fromJson(data as Map<String, dynamic>),
  );

  Future<BerandaKepalaSekolah> kepalaSekolah() => _klien.get(
    '/dashboard',
    (data) => BerandaKepalaSekolah.fromJson(data as Map<String, dynamic>),
  );
}
