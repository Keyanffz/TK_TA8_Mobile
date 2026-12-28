import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda.dart';
import '../../domain/models/pengguna.dart';
import '../../domain/models/tagihan.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../akun/lengkapi_data_anak_screen.dart';
import '../core/baris.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/ukuran.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import '../staf/beranda_guru_screen.dart';
import '../staf/beranda_kepala_sekolah_screen.dart';
import '../tagihan/ringkasan_tagihan.dart';
import '../tagihan/tagihan_view_model.dart';
import 'bagian_kabar.dart';
import 'beranda_view_model.dart';
import 'pemilih_anak.dart';
import 'sapaan.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is StafMasuk) {
      return sesi.staf.kepalaSekolah
          ? BerandaKepalaSekolahScreen(sesi.staf)
          : BerandaGuruScreen(sesi.staf);
    }
    if (sesi is! WaliMasuk) return const SizedBox.shrink();
    final anak = sesi.anakAktif;
    final sapaan = Sapaan(sesi.pengguna.nama);

    return Halaman(
      judul: 'Beranda',
      aksi: PemilihAnak(sesi),
      isi: anak == null
          ? GulirHalaman(kepala: sapaan, utama: const BelumAdaAnak())
          : IsiDariBackend(
              kepala: sapaan,
              nilai: ref.watch(berandaProvider(anak.id)),
              muatUlang: () {
                ref.invalidate(anakMenunggakProvider);
                return ref.refresh(berandaProvider(anak.id).future);
              },
              utama: (beranda) => beranda.tagihan.isEmpty
                  ? TagihanBeres(
                      judul: 'Semua tagihan ${anak.namaPanggilan} sudah lunas',
                      keterangan: 'Tagihan baru akan muncul di sini.',
                    )
                  : RingkasanTagihan(
                      tagihan: beranda.tagihan,
                      sisa: beranda.totalBelumBayar,
                      tombol: _tombol(context, beranda.tagihan),
                    ),
              lainnya: (beranda) => _lainnya(context, ref, beranda, anak),
            ),
    );
  }

  Widget _tombol(BuildContext context, List<Tagihan> tagihan) =>
      tagihan.length == 1
      ? FilledButton(
          onPressed: () => context.go(Rute.detailTagihan(tagihan.first.id)),
          child: const Text('Lihat Rincian'),
        )
      : FilledButton(
          onPressed: () => context.go(Rute.tagihan),
          child: const Text('Lihat Tagihan'),
        );

  List<Widget> _lainnya(
    BuildContext context,
    WidgetRef ref,
    Beranda beranda,
    Anak anak,
  ) {
    final info = beranda.info;
    return [
      const BarisBelumDibaca(),
      if (info != null) ...[
        _Info(info),
        const SizedBox(height: Ukuran.antarBagian),
      ],
      if (!beranda.dataAnakLengkap && anak.status == StatusMurid.aktif) ...[
        Grup([
          BarisTautan(
            judul: 'Lengkapi Data ${anak.namaPanggilan}',
            saatDiketuk: () => bukaFormulir(context, ref, anak.id),
          ),
        ]),
        const SizedBox(height: Ukuran.antarBagian),
      ],
      ...bagianKabar(
        context,
        kegiatan: beranda.kegiatan,
        pengumuman: beranda.pengumuman,
        agenda: beranda.agenda,
      ),
    ];
  }
}

class _Info extends StatelessWidget {
  const _Info(this.info);

  final InfoSekolah info;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final sampai = info.berlakuSampai;
    final (warna, latar, ikon) = switch (info.nada) {
      NadaInfo.info => (
        Warna.hijauTua,
        Warna.hijauLembut,
        Icons.campaign_outlined,
      ),
      NadaInfo.penting => (
        Warna.menunggu,
        Warna.menungguLembut,
        Icons.campaign_outlined,
      ),
      NadaInfo.peringatan => (
        Warna.bahaya,
        Warna.bahayaLembut,
        Icons.warning_amber_rounded,
      ),
    };
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(Ukuran.sudut),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Ukuran.isi),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bulatan(warna: Colors.white, latar: warna, child: Icon(ikon)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.nada.label,
                      style: huruf.bodyLarge?.copyWith(
                        color: warna,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(info.judul, style: huruf.titleLarge),
                    const SizedBox(height: 4),
                    Text(info.isi, style: huruf.bodyLarge),
                    if (sampai != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Berlaku sampai ${formatTanggal(sampai)}',
                        style: huruf.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
