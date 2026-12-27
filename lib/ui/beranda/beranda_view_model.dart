import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/beranda_repository.dart';
import '../../domain/models/beranda.dart';
import '../../domain/models/beranda_guru.dart';
import '../../domain/models/beranda_kepala_sekolah.dart';

final berandaProvider = FutureProvider.autoDispose.family<Beranda, int>(
  (ref, idAnak) => ref.watch(berandaRepositoryProvider).ambil(idAnak),
);

final berandaGuruProvider = FutureProvider.autoDispose<BerandaGuru>(
  (ref) => ref.watch(berandaRepositoryProvider).guru(),
);

final berandaKepalaSekolahProvider =
    FutureProvider.autoDispose<BerandaKepalaSekolah>(
      (ref) => ref.watch(berandaRepositoryProvider).kepalaSekolah(),
    );
