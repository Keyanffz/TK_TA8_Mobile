import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../data/services/push_hp.dart';
import '../../domain/models/notifikasi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/daftar_bertahap.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/ukuran.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'notifikasi_view_model.dart';
import 'push_view_model.dart';
import 'tawaran_push.dart';

class NotifikasiScreen extends ConsumerWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aksi = ref.read(daftarNotifikasiProvider.notifier);
    return Halaman(
      judul: 'Notifikasi',
      bisaKembali: true,
      isi: IsiDariBackend(
        nilai: ref.watch(daftarNotifikasiProvider),
        muatUlang: () {
          ref.invalidate(jumlahBelumDibacaProvider);
          return ref.refresh(daftarNotifikasiProvider.future);
        },
        lainnya: (data) => [
          if (ref.watch(pushProvider).value == IzinPush.mati) ...const [
            Grup([KotakPushMati()]),
            SizedBox(height: Ukuran.antarKotak),
          ],
          if (data.isi.any((n) => !n.dibaca))
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _coba(context, aksi.bacaSemua),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(left: 12),
                ),
                child: const Text('Tandai Semua Dibaca'),
              ),
            ),
          if (data.isi.isEmpty)
            KotakKosong.sehalaman(
              'Belum ada notifikasi. ${switch (ref.watch(sesiProvider).value) {
                StafMasuk(:final staf) when staf.kepalaSekolah => 'Pendaftar PPDB, wali murid yang menautkan anaknya, dan rapor yang diajukan',
                StafMasuk() => 'Kabar absensi dan pengumuman',
                _ => 'Kabar tagihan, pembayaran, dan pengumuman',
              }} akan muncul di sini.',
              ikon: Icons.notifications_outlined,
            )
          else
            Grup([
              for (final n in data.isi)
                _Baris(n, saatDiketuk: () => _buka(context, aksi, n)),
            ]),
          if (data.masihAda) ...[
            const SizedBox(height: Ukuran.keIsi),
            TombolMuatLagi(aksi.muatLagi),
          ],
        ],
      ),
    );
  }

  /// Halamannya dibuka tanpa menunggu tanda bacanya tersimpan.
  void _buka(BuildContext context, NotifikasiViewModel aksi, Notifikasi n) {
    if (!n.dibaca) _coba(context, () => aksi.baca(n.id));
    final tujuan = ruteDariWeb(n.url);
    if (tujuan != null) context.go(tujuan);
  }

  Future<void> _coba(BuildContext context, Future<void> Function() aksi) async {
    final papan = ScaffoldMessenger.of(context);
    try {
      await aksi();
    } on GalatApi catch (galat) {
      papan.showSnackBar(SnackBar(content: Text(galat.pesan)));
    }
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.notifikasi, {required this.saatDiketuk});

  final Notifikasi notifikasi;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final n = notifikasi;
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: saatDiketuk,
        child: IsiKotak(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.judul,
                      style: n.dibaca
                          ? huruf.titleMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                            )
                          : huruf.titleMedium,
                    ),
                    Text(n.pesan, style: huruf.bodyLarge),
                    const SizedBox(height: 4),
                    Text(
                      formatWaktu(n.waktu, sekarangDiSekolah()),
                      style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                    ),
                  ],
                ),
              ),
              if (!n.dibaca)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 6),
                  child: Semantics(
                    label: 'Belum dibaca',
                    child: const SizedBox.square(
                      dimension: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Warna.hijau,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
