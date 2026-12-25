import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/beranda_repository.dart';
import '../../domain/models/beranda.dart';

final berandaProvider = FutureProvider.autoDispose.family<Beranda, int>(
  (ref, idAnak) => ref.watch(berandaRepositoryProvider).ambil(idAnak),
);
