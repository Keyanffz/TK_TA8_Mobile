import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/beranda/beranda_screen.dart';
import '../ui/ganti_password/ganti_password_screen.dart';
import '../ui/lengkapi_profil/lengkapi_profil_screen.dart';
import '../ui/masuk/masuk_screen.dart';
import '../ui/pembuka/pembuka_screen.dart';
import '../ui/sesi/sesi_view_model.dart';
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
      GoRoute(path: Rute.pembuka, builder: (_, _) => const PembukaScreen()),
      GoRoute(path: Rute.masuk, builder: (_, _) => const MasukScreen()),
      GoRoute(
        path: Rute.gantiPassword,
        builder: (_, _) => const GantiPasswordScreen(),
      ),
      GoRoute(
        path: Rute.lengkapiProfil,
        builder: (_, _) => const LengkapiProfilScreen(),
      ),
      GoRoute(path: Rute.beranda, builder: (_, _) => const BerandaScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    perubahan.dispose();
  });
  return router;
});
