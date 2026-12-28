import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../domain/models/absensi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/pilihan_radio.dart';
import '../core/form/tombol_kirim.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import 'absen_view_model.dart';
import 'absensi_view_model.dart';
import 'kotak_lokasi.dart';

final _formProvider = NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(
  FormViewModel.new,
);

/// Satu alur absen: lokasi dicari sambil mengambil foto, lalu dikirim.
class AbsenScreen extends ConsumerStatefulWidget {
  const AbsenScreen(this.mode, {this.idSusulan, this.terputus, super.key});

  final ModeAbsen mode;
  final int? idSusulan;

  /// Isian dan foto dari sebelum app dimatikan Android.
  final AbsenTerputus? terputus;

  @override
  ConsumerState<AbsenScreen> createState() => _AbsenScreenState();
}

class _AbsenScreenState extends ConsumerState<AbsenScreen> {
  final _form = GlobalKey<FormState>();
  final _tombolKirim = GlobalKey();
  late final _keterangan = TextEditingController(
    text: widget.terputus?.isian.keterangan,
  );
  late StatusAbsensi? _berhalangan = widget.terputus?.isian.berhalangan;
  late final AppLifecycleListener _siklus;

  ModeAbsen get _mode => widget.mode;

  /// Surat dokter atau surat izin boleh menggantikan swafoto.
  bool get _bolehGaleri => _mode.butuhKeterangan;

  IsianAbsen get _isian => IsianAbsen(
    _mode,
    idSusulan: widget.idSusulan,
    berhalangan: _berhalangan,
    keterangan: _keterangan.text,
  );

  @override
  void initState() {
    super.initState();
    _siklus = AppLifecycleListener(
      onResume: () => ref.read(absenProvider.notifier).periksaLokasiLagi(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _mulai());
  }

  @override
  void dispose() {
    _siklus.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _mulai() async {
    final aksi = ref.read(absenProvider.notifier);
    final foto = widget.terputus?.foto;
    if (foto != null) aksi.pakaiFoto(foto);
    final siap = !_mode.butuhLokasi || await aksi.cariLokasi();
    // Tanpa isian lain, satu-satunya langkah berikutnya adalah swafoto.
    if (siap && mounted && foto == null && !_mode.butuhKeterangan) {
      await aksi.ambilFoto(_isian);
    }
  }

  void _ambilFoto({bool galeri = false}) {
    ref.read(_formProvider.notifier).hapusGalat();
    ref.read(absenProvider.notifier).ambilFoto(_isian, galeri: galeri);
  }

  Future<void> _kirim() async {
    if (!periksaForm(_form)) return;
    final papan = ScaffoldMessenger.of(context);
    await ref.read(_formProvider.notifier).kirim(() async {
      final pesan = await ref.read(absenProvider.notifier).kirim(_isian);
      papan.showSnackBar(SnackBar(content: Text(pesan)));
      if (mounted) context.go(Rute.beranda);
    });
    if (!mounted) return;
    final galat = ref.read(_formProvider).galat;
    if (galat == null) return;
    // Pesan galatnya bisa mendorong tombol kirim ke luar layar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_tombolKirim.currentContext case final tombol?) {
        Scrollable.ensureVisible(
          tombol,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
    // Bisa jadi sudah tercatat, atau jamnya baru tutup. Lihat _periksa.
    if (galat.kode == KodeGalat.aturanBisnis) {
      ref.invalidate(absensiHariIniProvider);
    }
  }

  /// Menutup alur yang tidak bisa dikirim lagi. Kartu di beranda menjelaskan keadaannya.
  void _periksa(AsyncValue<AbsensiHariIni> status) {
    final hariIni = status.value;
    final form = ref.read(_formProvider);
    if (hariIni == null ||
        status.isLoading ||
        form.mengirim ||
        hariIni.masihBisa(_mode, widget.idSusulan)) {
      return;
    }
    if (form.galat case final galat?) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(galat.pesan)));
    }
    context.go(Rute.beranda);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(absensiHariIniProvider, (_, status) => _periksa(status));
    final huruf = Theme.of(context).textTheme;
    final (:lokasi, :foto, :galatFoto) = ref.watch(absenProvider);
    final form = ref.watch(_formProvider);
    final hapusGalat = ref.read(_formProvider.notifier).hapusGalat;
    final susulan = ref
        .watch(absensiHariIniProvider)
        .value
        ?.susulan
        .where((a) => a.id == widget.idSusulan)
        .firstOrNull;
    final galat = form.galat;
    return PopScope(
      canPop: !form.mengirim,
      child: Halaman(
        judul: _mode.judul,
        bisaKembali: true,
        isi: GulirHalaman(
          utama: KartuUtama(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (susulan != null) ...[
                    Text(
                      'Absen ${susulan.jenis.name} untuk ${formatHari(susulan.tanggal)}, ${formatTanggal(susulan.tanggal)}. Cukup swafoto, tanpa lokasi.',
                      style: huruf.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_mode == ModeAbsen.berhalangan) ...[
                    PilihanRadio(
                      label: 'Alasan tidak masuk',
                      pilihan: {
                        for (final s in [
                          StatusAbsensi.sakit,
                          StatusAbsensi.izin,
                        ])
                          s: s.label,
                      },
                      pesanKosong: 'Pilih sakit atau izin.',
                      awal: _berhalangan,
                      saatBerubah: (s) {
                        _berhalangan = s;
                        hapusGalat();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_mode.butuhKeterangan) ...[
                    TextFormField(
                      controller: _keterangan,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => hapusGalat(),
                      validator: AturanIsian.wajib(
                        _mode == ModeAbsen.pulangAwal ? 'Alasan' : 'Keterangan',
                        maksimal: 500,
                      ),
                      decoration: InputDecoration(
                        labelText: _mode == ModeAbsen.pulangAwal
                            ? 'Alasan pulang lebih awal'
                            : 'Keterangan',
                        helperText: _mode == ModeAbsen.pulangAwal
                            ? 'Misalnya menjemput anak yang sakit.'
                            : 'Misalnya demam sejak semalam.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (lokasi != null) ...[
                    KotakLokasi(
                      lokasi,
                      sudahDitolak: galat?.kode == KodeGalat.aturanBisnis,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (foto != null) _Pratinjau(foto),
                  if (_bolehGaleri && foto == null) ...[
                    Text(
                      'Lampirkan swafoto, atau foto surat kalau ada.',
                      style: huruf.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                  ],
                  PesanGalat(galatFoto),
                  if (foto == null)
                    FilledButton(
                      onPressed: _ambilFoto,
                      child: Text(
                        _bolehGaleri ? 'Ambil Foto' : 'Ambil Swafoto',
                      ),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      if (foto != null)
                        TextButton(
                          onPressed: form.mengirim ? null : _ambilFoto,
                          child: const Text('Ambil Ulang'),
                        ),
                      if (_bolehGaleri)
                        TextButton(
                          onPressed: form.mengirim
                              ? null
                              : () => _ambilFoto(galeri: true),
                          child: const Text('Pilih dari Galeri'),
                        ),
                    ],
                  ),
                  if (foto != null) ...[
                    const SizedBox(height: 12),
                    PesanGalat(galat?.isian.values.firstOrNull ?? galat?.pesan),
                    // Selama lokasinya terhalang, tombolnya ada di kotak lokasi.
                    if (lokasi is! LokasiTerhalang)
                      TombolKirim(
                        key: _tombolKirim,
                        label: _mode == ModeAbsen.berhalangan
                            ? 'Kirim Keterangan'
                            : 'Kirim Absen',
                        labelMengirim: form.mengirim
                            ? 'Mengirim...'
                            : 'Mencari lokasi...',
                        mengirim: form.mengirim || lokasi is LokasiDicari,
                        bolehLagiPada: form.bolehLagiPada,
                        saatDitekan: _kirim,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pratinjau extends StatelessWidget {
  const _Pratinjau(this.foto);

  static const _tinggi = 200.0;

  final File foto;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _tinggi,
    child: Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          foto,
          semanticLabel: 'Foto yang akan dikirim',
          cacheHeight: (_tinggi * MediaQuery.devicePixelRatioOf(context))
              .round(),
          errorBuilder: (_, _, _) => Text(
            'Foto ini tidak bisa ditampilkan. Ambil ulang fotonya.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Warna.bahaya),
          ),
        ),
      ),
    ),
  );
}
