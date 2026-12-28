import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../domain/models/absensi.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/pilihan_radio.dart';
import '../core/form/tombol_kirim.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/pratinjau_foto.dart';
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
    final form = ref.read(_formProvider.notifier);
    await form.kirim(() async {
      final pesan = await ref.read(absenProvider.notifier).kirim(_isian);
      await form.tandaiBerhasil();
      papan.showSnackBar(SnackBar(content: Text(pesan)));
      if (mounted) context.go(Rute.beranda);
    });
    if (!mounted) return;
    // Bisa jadi sudah tercatat, atau jamnya baru tutup. Lihat _periksa.
    if (ref.read(_formProvider).galat?.kode == KodeGalat.aturanBisnis) {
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
    // Penolakan karena jarak tidak berlaku lagi untuk lokasi yang baru dicari.
    ref.listen(absenProvider.select((a) => a.lokasi), (_, lokasi) {
      if (lokasi is LokasiDicari) ref.read(_formProvider.notifier).hapusGalat();
    });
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
    // Absen yang hanya butuh swafoto: fotonya yang mengisi layar, supaya wajahnya bisa diperiksa sebelum dikirim.
    final tinggiFoto = _mode.butuhKeterangan
        ? 200.0
        : max(200.0, MediaQuery.sizeOf(context).height * 0.42);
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
                      'Absen ${susulan.jenis.name} untuk ${formatHari(susulan.tanggal)}, ${formatTanggal(susulan.tanggal)}. Absen ini hanya memerlukan swafoto, tanpa lokasi.',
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
                    KolomTeks(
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
                  if (foto != null) PratinjauFoto(foto, tinggi: tinggiFoto),
                  PesanGalat(galatFoto),
                  if (foto == null)
                    BingkaiFoto(
                      tinggi: tinggiFoto,
                      isi: [
                        if (_bolehGaleri) ...[
                          Text(
                            'Swafoto, atau foto surat jika ada.',
                            textAlign: TextAlign.center,
                            style: huruf.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                        ],
                        FilledButton(
                          onPressed: _ambilFoto,
                          child: Text(
                            _bolehGaleri ? 'Ambil Foto' : 'Ambil Swafoto',
                          ),
                        ),
                        if (_bolehGaleri)
                          TextButton(
                            onPressed: () => _ambilFoto(galeri: true),
                            child: const Text('Pilih dari Galeri'),
                          ),
                      ],
                    ),
                  if (foto != null) ...[
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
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
                    const SizedBox(height: 12),
                    PesanGalat(galat?.isian.values.firstOrNull ?? galat?.pesan),
                    // Selama lokasinya terhalang, tombolnya ada di kotak lokasi.
                    if (lokasi is! LokasiTerhalang)
                      TombolKirim(
                        label: lokasi is LokasiDicari
                            ? 'Mencari lokasi...'
                            : _mode == ModeAbsen.berhalangan
                            ? 'Kirim Keterangan'
                            : 'Kirim Absen',
                        labelMengirim: 'Mengirim...',
                        keadaan: form,
                        saatDitekan: lokasi is LokasiDicari ? null : _kirim,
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
