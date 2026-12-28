import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/kelas.dart';
import '../../utils/format.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/gerak.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/lencana_status.dart';
import '../core/pemilih_bulan.dart';
import '../core/tema/warna.dart';
import 'kelas_view_model.dart';
import 'tinggalkan_isian.dart';

const kelasTanpaMurid =
    'Belum ada murid di kelas ini. Kepala Sekolah yang menempatkan murid ke kelas.';

/// Absensi satu kelas di satu tanggal. Semua murid bawaannya hadir, guru hanya mengubah yang tidak masuk.
class IsianAbsensi extends ConsumerStatefulWidget {
  const IsianAbsensi(this.idKelas, {super.key});

  final int idKelas;

  @override
  ConsumerState<IsianAbsensi> createState() => _IsianAbsensiState();
}

class _IsianAbsensiState extends ConsumerState<IsianAbsensi> {
  /// Null untuk hari ini, supaya app yang dibiarkan terbuka semalaman ikut berganti hari.
  DateTime? _tanggal;

  /// Murid yang pilihannya sedang terbuka.
  int? _terbuka;

  Future<void> _pilihTanggal(DateTime tanggal) async {
    if (!await tinggalkanIsian(context, ref) || !mounted) return;
    setState(() {
      _tanggal = tanggal == hariIniDiSekolah() ? null : tanggal;
      _terbuka = null;
    });
  }

  Future<void> _simpan(LembarAbsensi lembar) async {
    setState(() => _terbuka = null);
    final form = ref.read(simpanAbsensiProvider.notifier);
    await form.kirim(
      () => ref
          .read(absensiKelasProvider(lembar).notifier)
          .simpan(saatDiterima: form.tandaiBerhasil),
    );
  }

  void _ubah(LembarAbsensi lembar, int idMurid, CatatanMurid isian) {
    ref.read(simpanAbsensiProvider.notifier).hapusGalat();
    ref.read(absensiKelasProvider(lembar).notifier).ubah(idMurid, isian);
  }

  @override
  Widget build(BuildContext context) {
    final hariIni = hariIniDiSekolah();
    final belum = ref.watch(belumDisimpanProvider);
    // Isian yang tertinggal dari kemarin tetap terbuka di tanggalnya sampai disimpan atau dibuang.
    final tertinggal = belum?.kelas == widget.idKelas ? belum?.tanggal : null;
    final lembar = (
      kelas: widget.idKelas,
      tanggal: _tanggal ?? tertinggal ?? hariIni,
    );
    final provider = absensiKelasProvider(lembar);
    final nilai = ref.watch(provider);
    final absensi = nilai.value;
    return LayoutBuilder(
      builder: (context, batas) {
        // Selama mengetik keterangan, tempatnya untuk murid yang sedang diisi.
        final mengetik = View.of(context).viewInsets.bottom > 0;
        final sempit = batas.maxHeight < 360;
        final pemilih = PemilihTanggal(
          lembar.tanggal,
          hariIni: hariIni,
          saatPilih: _pilihTanggal,
        );
        return Column(
          children: [
            if (!sempit) pemilih,
            Expanded(
              child: IsiDariBackend(
                nilai: nilai,
                muatUlang: () => ref.refresh(provider.future),
                kepala: sempit
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: pemilih,
                      )
                    : null,
                jarakAtas: sempit ? 0 : 12,
                lainnya: (absensi) => _isi(lembar, absensi),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: batas.maxHeight / 2),
              child: GantiHalus(
                child: !mengetik && (absensi?.perluDisimpan ?? false)
                    ? _BilahSimpan(absensi!, saatDitekan: () => _simpan(lembar))
                    : const SizedBox(width: double.infinity),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _isi(LembarAbsensi lembar, AbsensiKelas absensi) {
    final alasan = absensi.alasan;
    if (absensi.murid.isEmpty) {
      return const [
        KotakKosong.sehalaman(kelasTanpaMurid, ikon: Icons.groups_outlined),
      ];
    }
    return [
      if (alasan == null) _Status(absensi) else KotakKosong(alasan),
      const SizedBox(height: 16),
      // Tanpa catatan, daftar di tanggal yang terkunci hanya akan terbaca seolah semuanya hadir.
      if (alasan == null || absensi.tercatat)
        IgnorePointer(
          ignoring: ref.watch(simpanAbsensiProvider).mengirim,
          child: Grup.menyatu([
            for (final m in absensi.murid)
              _BarisMurid(
                m,
                key: ValueKey(m.id),
                terbuka: _terbuka == m.id,
                saatDiketuk: alasan == null && m.aktif
                    ? () => setState(
                        () => _terbuka = _terbuka == m.id ? null : m.id,
                      )
                    : null,
                saatUbah: (isian) => _ubah(lembar, m.id, isian),
                saatStatusDipilih: (status) {
                  HapticFeedback.selectionClick();
                  _ubah(lembar, m.id, (
                    status: status,
                    keterangan: m.isian.keterangan,
                  ));
                  // Yang hadir tidak perlu keterangan, jadi tidak ada lagi yang diisi.
                  if (status == StatusAbsensiMurid.hadir) {
                    setState(() => _terbuka = null);
                  }
                },
              ),
          ]),
        ),
    ];
  }
}

/// Sudah atau belum dicatat, dan apa yang perlu dilakukan.
class _Status extends StatelessWidget {
  const _Status(this.absensi);

  final AbsensiKelas absensi;

  @override
  Widget build(BuildContext context) {
    final AbsensiKelas(:tercatat, :belumDicatat, :berubah) = absensi;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LencanaStatus.tercatat(sudah: tercatat),
          const SizedBox(height: 4),
          Text(
            !tercatat
                ? 'Semua murid dianggap hadir. Ketuk nama yang tidak masuk, lalu simpan.'
                : belumDicatat > 0
                ? '$belumDicatat murid belum ikut dicatat. Simpan lagi supaya lengkap.'
                : berubah
                ? 'Ada perubahan yang belum disimpan.'
                : absensi.ringkasan,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

/// Selalu terlihat di bawah daftar, supaya kelas yang semuanya hadir tidak perlu digulir sampai akhir.
class _BilahSimpan extends ConsumerWidget {
  const _BilahSimpan(this.absensi, {required this.saatDitekan});

  final AbsensiKelas absensi;
  final VoidCallback saatDitekan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(simpanAbsensiProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Warna.garis)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PesanGalat(form.pesanUmum),
                    Text(
                      absensi.ringkasan,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TombolKirim(
              label: absensi.tercatat ? 'Simpan Perubahan' : 'Simpan Absensi',
              labelMengirim: 'Menyimpan...',
              keadaan: form,
              saatDitekan: saatDitekan,
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisMurid extends StatefulWidget {
  const _BarisMurid(
    this.murid, {
    required this.terbuka,
    required this.saatDiketuk,
    required this.saatStatusDipilih,
    required this.saatUbah,
    super.key,
  });

  final BarisAbsensi murid;
  final bool terbuka;

  /// Null kalau absensinya hanya bisa dilihat.
  final VoidCallback? saatDiketuk;
  final ValueChanged<StatusAbsensiMurid> saatStatusDipilih;
  final ValueChanged<CatatanMurid> saatUbah;

  @override
  State<_BarisMurid> createState() => _BarisMuridState();
}

class _BarisMuridState extends State<_BarisMurid> {
  @override
  void didUpdateWidget(_BarisMurid lama) {
    super.didUpdateWidget(lama);
    if (MediaQuery.disableAnimationsOf(context) &&
        (widget.terbuka != lama.terbuka ||
            widget.murid.isian.status != lama.murid.isian.status)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tampakkan());
    }
  }

  /// Pilihan di baris paling bawah terbuka di balik tombol simpan.
  void _tampakkan() {
    if (!mounted || !widget.terbuka) return;
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : lamaGerak,
    );
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final BarisAbsensi(:nama, :isian, :tersimpan, :aktif) = widget.murid;
    final hurufBesar = MediaQuery.textScalerOf(context).scale(10) > 13;
    final keterangan = !aktif
        ? 'Sudah tidak di kelas ini'
        : isian.status != StatusAbsensiMurid.hadir && !widget.terbuka
        ? isian.keterangan.trim()
        : '';
    final teks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nama, style: huruf.titleMedium),
        if (keterangan.isNotEmpty)
          Text(
            keterangan,
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          ),
      ],
    );
    // Hadir yang baru bawaan tidak berlencana, supaya beda dari hadir yang sudah tercatat.
    final status =
        isian.status == StatusAbsensiMurid.hadir &&
            tersimpan?.status != StatusAbsensiMurid.hadir
        ? Text(
            isian.status.label,
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          )
        : LencanaStatus.absensiMurid(isian.status);
    final kepala = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: hurufBesar
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [teks, const SizedBox(height: 4), status],
                    )
                  : Row(
                      children: [
                        Expanded(child: teks),
                        const SizedBox(width: 12),
                        status,
                      ],
                    ),
            ),
            if (widget.saatDiketuk != null) ...[
              const SizedBox(width: 4),
              Icon(
                widget.terbuka
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: Warna.hijauTua,
              ),
            ],
          ],
        ),
      ),
    );
    final pilihan = widget.terbuka
        ? _pilihan(isian, hurufBesar: hurufBesar)
        : const SizedBox(width: double.infinity);
    // AnimatedSize berdurasi nol membuat layoutnya galat.
    final tanpaAnimasi = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.saatDiketuk == null)
          MergeSemantics(child: kepala)
        else
          Semantics(
            container: true,
            button: true,
            expanded: widget.terbuka,
            child: InkWell(onTap: widget.saatDiketuk, child: kepala),
          ),
        if (tanpaAnimasi)
          pilihan
        else
          AnimatedSize(
            duration: lamaGerak,
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            onEnd: _tampakkan,
            child: pilihan,
          ),
      ],
    );
  }

  Widget _pilihan(CatatanMurid isian, {required bool hurufBesar}) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<StatusAbsensiMurid>(
          segments: [
            for (final s in StatusAbsensiMurid.values)
              ButtonSegment(value: s, label: Text(s.label)),
          ],
          selected: {isian.status},
          onSelectionChanged: (pilihan) =>
              widget.saatStatusDipilih(pilihan.single),
          showSelectedIcon: false,
          direction: hurufBesar ? Axis.vertical : Axis.horizontal,
        ),
        if (isian.status != StatusAbsensiMurid.hadir) ...[
          const SizedBox(height: 12),
          Semantics(
            container: true,
            child: KolomTeks(
              initialValue: isian.keterangan,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              // Keterangan sakit anak tidak boleh jadi saran di papan ketik HP.
              enableIMEPersonalizedLearning: false,
              inputFormatters: [LengthLimitingTextInputFormatter(255)],
              onChanged: (teks) =>
                  widget.saatUbah((status: isian.status, keterangan: teks)),
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                helperText: 'Boleh dikosongkan.',
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
