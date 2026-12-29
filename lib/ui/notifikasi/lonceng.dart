import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/rute.dart';
import '../core/tema/ukuran.dart';
import '../core/tema/warna.dart';
import 'notifikasi_view_model.dart';

/// Tombol notifikasi di pojok kanan atas, dengan jumlah yang belum dibaca.
class Lonceng extends ConsumerWidget {
  const Lonceng({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jumlah = ref.watch(jumlahBelumDibacaProvider).value ?? 0;
    return IconButton.filled(
      onPressed: () => context.go(Rute.notifikasi),
      tooltip: 'Notifikasi',
      style: IconButton.styleFrom(
        backgroundColor: Warna.kartu,
        foregroundColor: Warna.hijauTua,
        // Area sentuhnya tetap 48 dari bawaan `IconButton`.
        fixedSize: const Size.square(Ukuran.tombolBar),
      ),
      icon: LencanaJumlah(
        jumlah,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// Angka merah di sudut ikon. Tidak tampil kalau nol.
class LencanaJumlah extends StatelessWidget {
  const LencanaJumlah(this.jumlah, {required this.child, super.key});

  final int jumlah;
  final Widget child;

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: jumlah > 0,
    backgroundColor: Warna.bahaya,
    textColor: Colors.white,
    label: Text(
      jumlah > 99 ? '99+' : '$jumlah',
      semanticsLabel: '$jumlah notifikasi belum dibaca',
    ),
    child: child,
  );
}
