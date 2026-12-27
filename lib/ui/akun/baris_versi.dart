import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../core/baris.dart';
import 'versi_view_model.dart';

/// Menu ke halaman Versi Aplikasi, bertitik merah kalau ada update.
class BarisVersi extends ConsumerWidget {
  const BarisVersi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => BarisTautan(
    judul: 'Versi Aplikasi',
    penanda: ref.watch(adaUpdateProvider) ? 'Ada update' : null,
    saatDiketuk: () => context.go(Rute.versi),
  );
}
