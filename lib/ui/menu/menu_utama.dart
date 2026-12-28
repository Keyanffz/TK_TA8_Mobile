import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/kamera_hp.dart';
import '../../data/services/push_hp.dart';
import '../../routing/rute.dart';
import '../absensi/absen_view_model.dart';
import '../absensi/absensi_view_model.dart';
import '../akun/lengkapi_data_anak_screen.dart';
import '../akun/lengkapi_data_anak_view_model.dart';
import '../akun/versi_view_model.dart';
import '../beranda/beranda_view_model.dart';
import '../core/titik_penanda.dart';
import '../guru/guru_view_model.dart';
import '../kelas/kelas_view_model.dart';
import '../kelas/tinggalkan_isian.dart';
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

  /// Tetap selama menu ini ada: menunya dibuang saat keluar, dan akun berikutnya mendapat yang baru.
  late final Sesi? _sesi = ref.read(sesiProvider).value;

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
          ..invalidate(versiTerbaruProvider)
          ..invalidate(absensiKelasProvider)
          ..invalidate(muridKelasProvider)
          ..invalidate(rekapKelasProvider)
          ..invalidate(absensiHarianProvider)
          ..invalidate(rekapGuruProvider);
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

  static const _cabangAkun = 3;

  /// Mengetuk tab yang sedang terbuka kembali ke halaman awalnya, jadi formulir data anak ikut tertutup.
  Future<void> _pilihTab(int cabang) async {
    final diulang = cabang == widget.cangkang.currentIndex;
    if (diulang &&
        cabang == _cabangAkun &&
        !await tinggalkanFormulir(context, ref)) {
      return;
    }
    widget.cangkang.goBranch(cabang, initialLocation: diulang);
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
    final formulirBelumDisimpan =
        ref.watch(formulirBelumDisimpanProvider) != null;
    final artiTitik = formulirBelumDisimpan
        ? 'Data anak belum disimpan'
        : ref.watch(adaUpdateProvider)
        ? 'Ada update'
        : null;
    final belumDisimpan = ref.watch(belumDisimpanProvider) != null;
    // Tab kedua berisi yang diurus tiap peran, dengan nomor cabangnya di router.
    final urusan = switch (_sesi) {
      WaliMasuk() => (cabang: 1, tujuan: _tagihan),
      StafMasuk(:final staf) when staf.kepalaSekolah => (
        cabang: 5,
        tujuan: _guru,
      ),
      StafMasuk() => (cabang: 4, tujuan: _kelas(belumDisimpan: belumDisimpan)),
      _ => null,
    };
    final cabang = [0, ?urusan?.cabang, 2, _cabangAkun];
    final menu = Scaffold(
      body: cangkang,
      bottomNavigationBar: NavigationBar(
        selectedIndex: cabang.indexOf(cangkang.currentIndex),
        onDestinationSelected: (i) => _pilihTab(cabang[i]),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          ?urusan?.tujuan,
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
    return PopScope(
      canPop: !belumDisimpan && !formulirBelumDisimpan,
      onPopInvokedWithResult: (sudah, _) async {
        if (sudah || !await tinggalkanIsian(context, ref) || !mounted) return;
        if (await tinggalkanFormulir(this.context, ref)) {
          await SystemNavigator.pop();
        }
      },
      child: menu,
    );
  }

  static const _tagihan = NavigationDestination(
    icon: Icon(Icons.receipt_long_outlined),
    selectedIcon: Icon(Icons.receipt_long),
    label: 'Tagihan',
  );

  static const _guru = NavigationDestination(
    icon: Icon(Icons.badge_outlined),
    selectedIcon: Icon(Icons.badge),
    label: 'Guru',
  );

  static NavigationDestination _kelas({required bool belumDisimpan}) {
    final arti = belumDisimpan ? 'Absensi belum disimpan' : null;
    return NavigationDestination(
      icon: TitikPenanda(arti, child: const Icon(Icons.groups_outlined)),
      selectedIcon: TitikPenanda(arti, child: const Icon(Icons.groups)),
      label: 'Kelas',
    );
  }
}
