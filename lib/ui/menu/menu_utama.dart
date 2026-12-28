import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/kamera_hp.dart';
import '../../data/services/push_hp.dart';
import '../../routing/rute.dart';
import '../absensi/absen_view_model.dart';
import '../absensi/absensi_view_model.dart';
import '../akun/versi_view_model.dart';
import '../beranda/beranda_view_model.dart';
import '../core/titik_penanda.dart';
import '../notifikasi/lonceng.dart';
import '../notifikasi/notifikasi_view_model.dart';
import '../notifikasi/push_view_model.dart';
import '../notifikasi/tawaran_push.dart';
import '../sesi/sesi_view_model.dart';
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
  late final StreamSubscription<KetukanPush> _ketukan;

  @override
  void initState() {
    super.initState();
    // Sekolah bisa mencatat pembayaran selama app ditinggal.
    _siklus = AppLifecycleListener(
      onResume: () {
        ref
          ..invalidate(berandaProvider)
          ..invalidate(berandaGuruProvider)
          ..invalidate(berandaKepalaSekolahProvider)
          ..invalidate(absensiHariIniProvider)
          ..invalidate(riwayatAbsensiProvider)
          ..invalidate(jumlahBelumDibacaProvider)
          ..invalidate(daftarTagihanProvider)
          ..invalidate(detailTagihanProvider)
          ..invalidate(riwayatPembayaranProvider)
          ..invalidate(versiTerbaruProvider);
        ref.read(pushProvider.notifier).periksaLagi();
        _lanjutkanAbsen();
      },
    );
    _ketukan = ref.read(pushHpProvider).ketukan.listen(_bukaDariPush);
    ref.listenManual(pushProvider, (sebelum, sesudah) {
      if (sesudah.value != IzinPush.belumDitanya ||
          sebelum?.value == IzinPush.belumDitanya) {
        return;
      }
      tawarkanPush(context, ref);
    });
    if (ref.read(sesiProvider).value is StafMasuk) {
      ref.read(kameraHpProvider).bersihkanSisa().then((_) => _lanjutkanAbsen());
    }
  }

  /// Android bisa mematikan app selama kamera terbuka. Fotonya tidak hilang, jadi alurnya dibuka lagi.
  Future<void> _lanjutkanAbsen() async {
    if (!mounted || ref.read(sesiProvider).value is! StafMasuk) return;
    final terputus = await pulihkanAbsen(ref.read(kameraHpProvider));
    if (terputus == null || !mounted) return;
    final IsianAbsen(:mode, :idSusulan) = terputus.isian;
    context.go(Rute.absen(mode, idSusulan), extra: terputus);
  }

  void _bukaDariPush(KetukanPush ketukan) {
    final id = ketukan.id;
    if (id != null) ref.read(pushProvider.notifier).tandaiDibaca(id);
    context.go(ruteDariWeb(ketukan.url) ?? Rute.notifikasi);
  }

  @override
  void dispose() {
    _siklus.dispose();
    _ketukan.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cangkang = widget.cangkang;
    final belumDibaca = ref.watch(jumlahBelumDibacaProvider).value ?? 0;
    final staf = ref.watch(sesiProvider).value is StafMasuk;
    // Nomor cabang di router untuk tiap tujuan yang tampil.
    final cabang = staf ? const [0, 2, 3] : const [0, 1, 2, 3];
    final artiTitik = ref.watch(adaUpdateProvider) ? 'Ada update' : null;
    return Scaffold(
      body: cangkang,
      bottomNavigationBar: NavigationBar(
        selectedIndex: cabang.indexOf(cangkang.currentIndex),
        onDestinationSelected: (i) => cangkang.goBranch(
          cabang[i],
          initialLocation: cabang[i] == cangkang.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          if (!staf)
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Tagihan',
            ),
          NavigationDestination(
            icon: LencanaJumlah(
              belumDibaca,
              child: const Icon(Icons.campaign_outlined),
            ),
            selectedIcon: LencanaJumlah(
              belumDibaca,
              child: const Icon(Icons.campaign),
            ),
            label: 'Kabar',
          ),
          NavigationDestination(
            icon: TitikPenanda(
              artiTitik,
              child: const Icon(Icons.person_outline),
            ),
            selectedIcon: TitikPenanda(
              artiTitik,
              child: const Icon(Icons.person),
            ),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
