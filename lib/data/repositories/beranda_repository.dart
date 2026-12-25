import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/beranda.dart';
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
}
