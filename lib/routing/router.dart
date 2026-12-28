import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/absensi.dart' show ModeAbsen;
import '../domain/models/absensi_guru.dart' show TindakanAbsen;
import '../domain/models/formulir_anak.dart' show BagianFormulir;
import '../ui/absensi/absen_screen.dart';
import '../ui/absensi/absen_view_model.dart';
import '../ui/absensi/riwayat_absensi_screen.dart';
import '../ui/akun/akun_screen.dart';
import '../ui/akun/data_anak_screen.dart';
import '../ui/akun/lengkapi_data_anak_screen.dart';
import '../ui/akun/profil_screen.dart';
import '../ui/akun/tambah_anak_screen.dart';
import '../ui/akun/versi_screen.dart';
import '../ui/beranda/beranda_screen.dart';
import '../ui/ganti_password/ganti_password_screen.dart';
import '../ui/guru/detail_absensi_screen.dart';
import '../ui/guru/guru_screen.dart';
import '../ui/guru/tindakan_screen.dart';
import '../ui/kabar/detail_kegiatan_screen.dart';
import '../ui/kabar/detail_pengumuman_screen.dart';
import '../ui/kabar/isian_kegiatan_screen.dart';
import '../ui/kabar/isian_kegiatan_view_model.dart';
import '../ui/kabar/kabar_screen.dart';
import '../ui/kelas/detail_murid_screen.dart';
import '../ui/kelas/kelas_screen.dart';
import '../ui/lengkapi_profil/lengkapi_profil_screen.dart';
import '../ui/masuk/masuk_screen.dart';
import '../ui/menu/menu_utama.dart';
import '../ui/notifikasi/notifikasi_screen.dart';
import '../ui/pembuka/pembuka_screen.dart';
import '../ui/sesi/sesi_view_model.dart';
import '../ui/tagihan/detail_tagihan_screen.dart';
import '../ui/tagihan/riwayat_pembayaran_screen.dart';
import '../ui/tagihan/tagihan_screen.dart';
import 'rute.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final perubahan = ValueNotifier(0);
  final utama = GlobalKey<NavigatorState>();
  ref.listen(sesiProvider, (_, _) => perubahan.value++);

  final router = GoRouter(
    navigatorKey: utama,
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
            routes: [
              _halaman(
                Rute.beranda,
                const BerandaScreen(),
                turunan: [
                  for (final mode in ModeAbsen.values)
                    GoRoute(
                      path: mode == ModeAbsen.susulan
                          ? 'absen/${mode.path}/:id'
                          : 'absen/${mode.path}',
                      builder: (_, keadaan) => AbsenScreen(
                        mode,
                        idSusulan: _id(keadaan),
                        terputus: keadaan.extra as AbsenTerputus?,
                      ),
                    ),
                ],
              ),
            ],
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
                  _detail('', Rute.tagihan, DetailTagihanScreen.new),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.kabar,
                builder: (_, keadaan) => KabarScreen(
                  bagian: BagianKabar.values
                      .asNameMap()[keadaan.uri.queryParameters['bagian']],
                ),
                routes: [
                  GoRoute(
                    path: 'notifikasi',
                    builder: (_, _) => const NotifikasiScreen(),
                  ),
                  // Formulirnya menutupi menu bawah, jadi keluarnya hanya lewat tombol kembali.
                  GoRoute(
                    path: 'kegiatan/tambah',
                    parentNavigatorKey: utama,
                    builder: (_, keadaan) => IsianKegiatanScreen(
                      terputus: keadaan.extra as DrafKegiatan?,
                    ),
                  ),
                  _detail(
                    'kegiatan',
                    Rute.semuaKegiatan,
                    DetailKegiatanScreen.new,
                    turunan: [
                      GoRoute(
                        path: 'ubah',
                        parentNavigatorKey: utama,
                        builder: (_, keadaan) => IsianKegiatanScreen(
                          id: _id(keadaan),
                          terputus: keadaan.extra as DrafKegiatan?,
                        ),
                      ),
                    ],
                  ),
                  _detail(
                    'pengumuman',
                    Rute.semuaPengumuman,
                    DetailPengumumanScreen.new,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.akun,
                builder: (_, _) => const AkunScreen(),
                routes: [
                  GoRoute(
                    path: 'profil',
                    builder: (_, _) => const ProfilScreen(),
                  ),
                  GoRoute(
                    path: 'password',
                    builder: (_, _) => const PasswordScreen(),
                  ),
                  GoRoute(
                    path: 'riwayat-absensi',
                    builder: (_, keadaan) => RiwayatAbsensiScreen(
                      bulan: _tanggal(
                        '${keadaan.uri.queryParameters['bulan']}-01',
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'versi',
                    builder: (_, _) => const VersiScreen(),
                  ),
                  GoRoute(
                    path: 'tambah-anak',
                    builder: (_, _) => const TambahAnakScreen(),
                  ),
                  _detail(
                    'anak',
                    Rute.akun,
                    DataAnakScreen.new,
                    turunan: [
                      GoRoute(
                        path: 'lengkapi',
                        builder: (_, keadaan) => LengkapiDataAnakScreen(
                          _id(keadaan)!,
                          hanya:
                              BagianFormulir.values.asNameMap()[keadaan
                                  .uri
                                  .queryParameters['bagian']],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.kelas,
                builder: (_, keadaan) => KelasScreen(
                  idKelas: int.tryParse(
                    keadaan.uri.queryParameters['id'] ?? '',
                  ),
                  bagian: BagianKelas.values
                      .asNameMap()[keadaan.uri.queryParameters['bagian']],
                ),
                routes: [_detail('murid', Rute.kelas, DetailMuridScreen.new)],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.guru,
                builder: (_, keadaan) => GuruScreen(
                  tanggal: _tanggal(keadaan.uri.queryParameters['tanggal']),
                  rekap: keadaan.uri.queryParameters['bagian'] == 'rekap',
                ),
                routes: [
                  GoRoute(
                    path: ':tanggal/:id',
                    redirect: (_, keadaan) =>
                        _id(keadaan) == null || _tanggalDiPath(keadaan) == null
                        ? Rute.guru
                        : null,
                    builder: (_, keadaan) => DetailAbsensiScreen(
                      _id(keadaan)!,
                      _tanggalDiPath(keadaan)!,
                    ),
                    routes: [
                      for (final tindakan in TindakanAbsen.values)
                        GoRoute(
                          path: tindakan.path,
                          builder: (_, keadaan) => TindakanScreen(
                            tindakan,
                            _id(keadaan)!,
                            _tanggalDiPath(keadaan)!,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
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

DateTime? _tanggal(String? iso) => DateTime.tryParse(iso ?? '');

DateTime? _tanggalDiPath(GoRouterState keadaan) =>
    _tanggal(keadaan.pathParameters['tanggal']);

/// Halaman satu benda. Alamat yang bukan angka dibawa ke [daftar].
GoRoute _detail(
  String awalan,
  String daftar,
  Widget Function(int id) layar, {
  List<RouteBase> turunan = const [],
}) => GoRoute(
  path: awalan.isEmpty ? ':id' : '$awalan/:id',
  redirect: (_, keadaan) => _id(keadaan) == null ? daftar : null,
  builder: (_, keadaan) => layar(_id(keadaan)!),
  routes: turunan,
);

/// Tanpa animasi pindah, supaya blok hijau dan logonya tampak diam di tempat.
GoRoute _halaman(
  String path,
  Widget layar, {
  List<RouteBase> turunan = const [],
}) => GoRoute(
  path: path,
  routes: turunan,
  pageBuilder: (_, keadaan) =>
      NoTransitionPage(key: keadaan.pageKey, child: layar),
);
