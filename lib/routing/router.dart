import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/akun/akun_screen.dart';
import '../ui/beranda/beranda_screen.dart';
import '../ui/ganti_password/ganti_password_screen.dart';
import '../ui/lengkapi_profil/lengkapi_profil_screen.dart';
import '../ui/masuk/masuk_screen.dart';
import '../ui/menu/menu_utama.dart';
import '../ui/pembuka/pembuka_screen.dart';
import '../ui/sesi/sesi_view_model.dart';
import '../ui/tagihan/detail_tagihan_screen.dart';
import '../ui/tagihan/riwayat_pembayaran_screen.dart';
import '../ui/tagihan/tagihan_screen.dart';
import 'rute.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final perubahan = ValueNotifier(0);
  ref.listen(sesiProvider, (_, _) => perubahan.value++);

  final router = GoRouter(
    initialLocation: Rute.pembuka,
    refreshListenable: perubahan,
    // Alamat yang tidak dikenal, misalnya dari aplikasi lain.
    onException: (_, _, router) => router.go(Rute.beranda),
    redirect: (_, keadaan) =>
        arahkan(ref.read(sesiProvider), keadaan.matchedLocation),
    routes: [
      _halaman(Rute.pembuka, const PembukaScreen()),
      _halaman(Rute.masuk, const MasukScreen()),
      _halaman(Rute.gantiPassword, const GantiPasswordScreen()),
      _halaman(Rute.lengkapiProfil, const LengkapiProfilScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, cangkang) => MenuUtama(cangkang),
        branches: [
          StatefulShellBranch(
            routes: [_halaman(Rute.beranda, const BerandaScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.tagihan,
                builder: (_, _) => const TagihanScreen(),
                routes: [
                  GoRoute(
                    path: 'riwayat',
                    builder: (_, _) => const RiwayatPembayaranScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    redirect: (_, keadaan) =>
                        _id(keadaan) == null ? Rute.tagihan : null,
                    builder: (_, keadaan) => DetailTagihanScreen(_id(keadaan)!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [_halaman(Rute.akun, const AkunScreen())],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    perubahan.dispose();
  });
  return router;
});

int? _id(GoRouterState keadaan) =>
    int.tryParse(keadaan.pathParameters['id'] ?? '');

/// Tanpa animasi pindah, supaya blok hijau dan logonya tampak diam di tempat.
GoRoute _halaman(String path, Widget layar) => GoRoute(
  path: path,
  pageBuilder: (_, keadaan) =>
      NoTransitionPage(key: keadaan.pageKey, child: layar),
);
