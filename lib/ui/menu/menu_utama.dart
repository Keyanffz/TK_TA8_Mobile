import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../beranda/beranda_view_model.dart';
import '../tagihan/tagihan_view_model.dart';

/// Menu bawah. Tiap tab menyimpan halamannya sendiri.
class MenuUtama extends ConsumerStatefulWidget {
  const MenuUtama(this.cangkang, {super.key});

  final StatefulNavigationShell cangkang;

  @override
  ConsumerState<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends ConsumerState<MenuUtama> {
  late final AppLifecycleListener _siklus;

  @override
  void initState() {
    super.initState();
    // Sekolah bisa mencatat pembayaran selama app ditinggal.
    _siklus = AppLifecycleListener(
      onResume: () => ref
        ..invalidate(berandaProvider)
        ..invalidate(daftarTagihanProvider)
        ..invalidate(detailTagihanProvider)
        ..invalidate(riwayatPembayaranProvider),
    );
  }

  @override
  void dispose() {
    _siklus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cangkang = widget.cangkang;
    return Scaffold(
      body: cangkang,
      bottomNavigationBar: NavigationBar(
        selectedIndex: cangkang.currentIndex,
        onDestinationSelected: (i) =>
            cangkang.goBranch(i, initialLocation: i == cangkang.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Tagihan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
