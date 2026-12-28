import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/absensi_guru_repository.dart';
import '../../data/services/pembuka_berkas.dart';
import '../../domain/models/absensi.dart';
import '../../domain/models/absensi_guru.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../absensi/ringkasan_bulan.dart';
import '../core/baris.dart';
import '../core/buka_pdf.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import '../core/tombol_hubungi.dart';
import '../sesi/sesi_view_model.dart';
import 'foto_absensi.dart';
import 'guru_view_model.dart';

const tidakAdaDiTanggalItu = 'Akun ini tidak punya absensi di tanggal itu.';

/// Absen satu orang di satu tanggal: foto, jam, dan yang bisa dilakukan Kepala Sekolah.
class DetailAbsensiScreen extends ConsumerWidget {
  const DetailAbsensiScreen(this.id, this.tanggal, {super.key});

  final int id;
  final DateTime tanggal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = absensiHarianProvider(tanggal);
    final diriSendiri = ref.watch(idStafProvider) == id;
    // Kalau gagal dimuat, tombolnya saja yang tidak ada.
    final nomor = diriSendiri ? null : ref.watch(nomorGuruProvider).value?[id];
    return Halaman(
      judul: 'Detail Absensi',
      bisaKembali: true,
      isi: IsiDariBackend(
        nilai: ref.watch(provider),
        muatUlang: () => ref.refresh(provider.future),
        lainnya: (harian) {
          final peserta = harian.cari(id);
          if (peserta == null) return const [KotakKosong(tidakAdaDiTanggalItu)];
          final HariAbsensi(:masuk, :pulang) = peserta.hari;
          final tindakan = harian.tindakan(peserta, diriSendiri: diriSendiri);
          return [
            _Kepala(peserta, noHp: nomor),
            for (final a in peserta.aksesAktif) ...[
              const SizedBox(height: 12),
              _AksesAktif(a, peserta.nama, key: ValueKey(a.id)),
            ],
            for (final a in [?masuk, ?pulang])
              ..._satuAbsen(context, a, peserta.nama),
            if (tindakan.isNotEmpty) ...[
              const SizedBox(height: 24),
              Grup.menyatu([
                for (final t in tindakan)
                  BarisTautan(
                    judul: t.judul,
                    keterangan: t.keterangan,
                    tindakan: true,
                    saatDiketuk: () =>
                        context.go(Rute.absensiSeorang(id, tanggal, t)),
                  ),
              ]),
            ],
            const SizedBox(height: 24),
            _Bulanan(id, tanggal),
          ];
        },
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala(this.peserta, {required this.noHp});

  final PesertaAbsensi peserta;
  final String? noHp;

  @override
  Widget build(BuildContext context) => KartuUtama(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KepalaNama(
          peserta.nama,
          keterangan: formatHariTanggal(peserta.hari.tanggal),
        ),
        const SizedBox(height: 12),
        // Tanpa container, statusnya dibacakan sebelum namanya.
        Semantics(
          container: true,
          child: LencanaStatus.absensi(peserta.status),
        ),
        if (noHp case final noHp?) ...[
          const SizedBox(height: 16),
          TombolHubungi(peserta.nama, noHp),
        ],
      ],
    ),
  );
}

/// Kebiasaannya bulan itu, supaya Kepala Sekolah tidak menilai dari satu hari saja.
class _Bulanan extends ConsumerWidget {
  const _Bulanan(this.id, this.tanggal);

  final int id;
  final DateTime tanggal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bulan = DateTime(tanggal.year, tanggal.month);
    final provider = riwayatSeorangProvider((id: id, bulan: bulan));
    final riwayat = ref.watch(provider);
    final lainnya = [
      for (final h in riwayat.value ?? const <HariAbsensi>[])
        if (h.tanggal != tanggal) h,
    ].take(5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RingkasanBulan(
          bulan,
          riwayat: riwayat,
          muatUlang: () => ref.invalidate(provider),
        ),
        if (lainnya.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Hari lainnya', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Grup.menyatu([
            for (final h in lainnya)
              BarisTautan(
                judul: formatHariTanggal(h.tanggal),
                keterangan: h.jam ?? h.masuk?.keterangan,
                lencana: LencanaStatus.absensi(h.masuk?.status),
                saatDiketuk: () =>
                    context.go(Rute.absensiSeorang(id, h.tanggal)),
              ),
          ]),
        ],
      ],
    );
  }
}

class _AksesAktif extends ConsumerWidget {
  const _AksesAktif(this.akses, this.nama, {super.key});

  final AksesSusulan akses;
  final String nama;

  Future<void> _cabut(BuildContext context, WidgetRef ref) async {
    final papan = ScaffoldMessenger.of(context);
    final yakin = await showDialog<bool>(
      context: context,
      builder: (konteks) => AlertDialog(
        title: const Text('Cabut akses susulan?'),
        content: Text(
          '$nama tidak bisa lagi mengirim absen ${akses.jenis.name} susulan untuk ${formatHariTanggal(akses.tanggal)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(konteks, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(konteks, true),
            child: const Text('Cabut'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final pesan = await ref.read(cabutSusulanProvider.notifier).cabut(akses);
    papan.showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    final mencabut = ref.watch(cabutSusulanProvider).mengirim;
    return Grup([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Akses absen ${akses.jenis.name} susulan belum dipakai',
                    style: huruf.labelLarge,
                  ),
                  Text(
                    'Berlaku sampai pukul ${formatJam(akses.berlakuSampai)} hari ini. Catatan: ${akses.catatan}',
                    style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: mencabut ? null : () => _cabut(context, ref),
              style: tombolTeksRata,
              child: Text(
                mencabut ? 'Mencabut...' : 'Cabut Akses',
                semanticsLabel: mencabut
                    ? null
                    : 'Cabut akses absen ${akses.jenis.name} susulan',
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

/// Judul dan rincian satu absen. Kosong untuk tidak hadir dari scheduler, yang tidak punya rincian.
List<Widget> _satuAbsen(BuildContext context, Absensi a, String nama) {
  final pengoreksi = [
    ?a.pengoreksi,
    if (a.dikoreksiPada case final pada?)
      '${formatTanggal(pada)} pukul ${formatJam(pada)}',
  ].join(', ');
  final baris = [
    if (a.adaFoto)
      FotoAbsensi(
        swafotoProvider(a.id),
        label: 'Foto absen ${a.jenis.name} $nama',
      ),
    if (a.waktu case final waktu?)
      BarisRincian('Jam', formatJam(waktu))
    else if (a.status != StatusAbsensi.tidakHadir)
      const BarisRincian('Jam', 'Tanpa jam'),
    if (a.jarak case final jarak?)
      BarisRincian('Jarak', '$jarak m dari sekolah'),
    if (a.susulan) const BarisRincian('Cara', 'Absen susulan, tanpa lokasi'),
    if (a.keterangan case final keterangan?)
      BarisRincian(
        a.pulangAwal ? 'Alasan pulang lebih awal' : 'Keterangan',
        keterangan,
      ),
    if (pengoreksi.isNotEmpty)
      BarisRincian(
        a.jenis == JenisAbsen.masuk ? 'Dikoreksi oleh' : 'Dicatat oleh',
        pengoreksi,
      ),
    if (a.catatanKoreksi case final catatan?) BarisRincian('Catatan', catatan),
    if (a.lampiran case final lampiran?)
      _Lampiran(a.id, lampiran, key: ValueKey(a.dikoreksiPada)),
  ];
  if (baris.isEmpty) return const [];
  return [
    const SizedBox(height: 24),
    Text(
      a.jenis == JenisAbsen.masuk ? 'Absen masuk' : 'Absen pulang',
      style: Theme.of(context).textTheme.titleLarge,
    ),
    const SizedBox(height: 8),
    Grup.menyatu(baris),
  ];
}

class _Lampiran extends ConsumerStatefulWidget {
  const _Lampiran(this.idAbsensi, this.lampiran, {super.key});

  final int idAbsensi;
  final ({bool pdf, String url}) lampiran;

  @override
  ConsumerState<_Lampiran> createState() => _LampiranState();
}

class _LampiranState extends ConsumerState<_Lampiran> {
  /// Alamatnya berganti tiap absensinya dimuat ulang. Tanpa ini fotonya ikut diunduh lagi.
  late final _alamatFoto = widget.lampiran.url;
  late final PembukaBerkas _pembuka;

  String get _namaBerkas => 'lampiran-absensi-${widget.idAbsensi}.pdf';

  @override
  void initState() {
    super.initState();
    _pembuka = ref.read(pembukaBerkasProvider);
  }

  /// Bisa berupa surat dokter, jadi tidak ditinggal di HP sampai Kepala Sekolah keluar.
  @override
  void dispose() {
    if (widget.lampiran.pdf) _pembuka.hapus(_namaBerkas).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lampiran',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Warna.teksRedup),
        ),
        const SizedBox(height: 8),
        if (widget.lampiran.pdf)
          TombolBukaPdf(
            label: 'Buka PDF',
            labelPembacaLayar: 'Buka PDF lampiran koreksi',
            namaBerkas: _namaBerkas,
            ambil: () => ref
                .read(absensiGuruRepositoryProvider)
                .lampiran(widget.lampiran.url),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: FotoAbsensi(
              fotoLampiranProvider(_alamatFoto),
              label: 'Foto lampiran koreksi',
            ),
          ),
      ],
    ),
  );
}
