import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../domain/models/absensi_guru.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/pilihan_radio.dart';
import '../core/form/tombol_kirim.dart';
import '../core/gerak.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/pratinjau_foto.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'detail_absensi_screen.dart';
import 'guru_view_model.dart';

/// Form satu tindakan Kepala Sekolah untuk absensi seseorang.
class TindakanScreen extends ConsumerWidget {
  const TindakanScreen(this.tindakan, this.id, this.tanggal, {super.key});

  final TindakanAbsen tindakan;
  final int id;
  final DateTime tanggal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = absensiHarianProvider(tanggal);
    final diriSendiri = ref.watch(idStafProvider) == id;
    return PopScope(
      canPop: !ref.watch(tindakanProvider).mengirim,
      child: Halaman(
        judul: tindakan.judul,
        bisaKembali: true,
        isi: IsiDariBackend(
          nilai: ref.watch(provider),
          muatUlang: () => ref.refresh(provider.future),
          lainnya: (harian) => switch (harian.cari(id)) {
            final peserta? => [
              KartuUtama(
                child: _Form(tindakan, peserta, diriSendiri: diriSendiri),
              ),
            ],
            null => const [KotakKosong(tidakAdaDiTanggalItu)],
          },
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.tindakan, this.peserta, {required this.diriSendiri});

  final TindakanAbsen tindakan;
  final PesertaAbsensi peserta;
  final bool diriSendiri;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  final _catatan = TextEditingController();

  /// Dari saat formnya dibuka. Pilihannya tidak boleh berganti di tengah mengisi saat daftarnya dimuat ulang.
  late final _peserta = widget.peserta;
  late final _jenisSusulan = _peserta.jenisSusulan;

  StatusAbsensi? _status;
  late JenisAbsen? _jenis = _jenisSusulan.length == 1
      ? _jenisSusulan.single
      : null;

  TindakanAbsen get _tindakan => widget.tindakan;

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!periksaForm(_form)) return;
    final papan = ScaffoldMessenger.of(context);
    final form = ref.read(tindakanProvider.notifier);
    await form.jalankan(
      _tindakan,
      _peserta,
      (
        status: _status,
        jenis: switch (_tindakan) {
          TindakanAbsen.catatPulang => JenisAbsen.pulang,
          TindakanAbsen.susulan => _jenis!,
          _ => JenisAbsen.masuk,
        },
        catatan: _catatan.text.trim(),
      ),
      saatDiterima: (pesan) async {
        await form.tandaiBerhasil();
        papan.showSnackBar(SnackBar(content: Text(pesan)));
        if (mounted) {
          context.go(Rute.absensiSeorang(_peserta.id, _peserta.hari.tanggal));
        }
      },
    );
  }

  String get _penjelasan {
    final hari = formatHariTanggal(_peserta.hari.tanggal);
    return switch (_tindakan) {
      TindakanAbsen.koreksi =>
        '$hari. Status saat ini ${widget.peserta.status?.label}.',
      TindakanAbsen.catatMasuk ||
      TindakanAbsen.catatPulang => '$hari. Absen ini tercatat tanpa jam.',
      TindakanAbsen.susulan =>
        '$hari. Dengan akses ini, guru mengirim sendiri absen${_jenisSusulan.length == 1 ? ' ${_jenisSusulan.single.name}' : ''} dengan swafoto. Lokasi dan jam tidak diperiksa. Akses ini berlaku sekali, sampai pukul 23.59 hari ini.',
    };
  }

  List<StatusAbsensi> get _pilihanStatus => switch (_tindakan) {
    TindakanAbsen.koreksi => [
      for (final s in StatusAbsensi.values)
        if (s != StatusAbsensi.lain && s != _peserta.status) s,
    ],
    TindakanAbsen.catatMasuk => const [
      StatusAbsensi.hadir,
      StatusAbsensi.terlambat,
      StatusAbsensi.izin,
      StatusAbsensi.sakit,
    ],
    TindakanAbsen.catatPulang || TindakanAbsen.susulan => const [],
  };

  /// Backend menghapus absen pulang kalau statusnya jadi tidak datang. Dari data terbaru, karena gurunya bisa saja absen
  /// pulang selama form ini terbuka.
  String? get _akibat {
    final pulang = widget.peserta.hari.pulang;
    if (pulang == null || (_status?.datang ?? true)) return null;
    final jam = switch (pulang.waktu) {
      final waktu? => ' pukul ${formatJam(waktu)}',
      null => '',
    };
    return 'Absen pulang$jam di tanggal ini ikut dihapus${pulang.adaFoto ? ' beserta fotonya' : ''} dan tidak dapat dikembalikan.';
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final form = ref.watch(tindakanProvider);
    final hapusGalat = ref.read(tindakanProvider.notifier).hapusGalat;
    final susulan = _tindakan == TindakanAbsen.susulan;
    final akibat = _akibat;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_peserta.nama, style: huruf.titleLarge),
          const SizedBox(height: 4),
          Text(_penjelasan, style: huruf.bodyLarge),
          const SizedBox(height: 16),
          if (_pilihanStatus.isNotEmpty) ...[
            PilihanRadio(
              label: _tindakan == TindakanAbsen.koreksi
                  ? 'Status baru'
                  : 'Status',
              pilihan: {for (final s in _pilihanStatus) s: s.label},
              pesanKosong: 'Pilih status.',
              galat: form.pesanIsian('status'),
              saatBerubah: (s) {
                setState(() => _status = s);
                hapusGalat();
              },
            ),
            const SizedBox(height: 16),
          ],
          if (susulan && _jenisSusulan.length > 1) ...[
            PilihanRadio(
              label: 'Untuk absen',
              pilihan: const {
                JenisAbsen.masuk: 'Masuk',
                JenisAbsen.pulang: 'Pulang',
              },
              pesanKosong: 'Pilih absen masuk atau pulang.',
              galat: form.pesanIsian('jenis'),
              saatBerubah: (j) {
                _jenis = j;
                hapusGalat();
              },
            ),
            const SizedBox(height: 16),
          ],
          KolomTeks(
            controller: _catatan,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            // Bisa memuat keterangan sakit seseorang.
            enableIMEPersonalizedLearning: false,
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Catatan', maksimal: 500),
            forceErrorText: form.pesanIsian('catatan'),
            decoration: InputDecoration(
              labelText: 'Catatan',
              helperText: [
                switch (_tindakan) {
                  TindakanAbsen.koreksi => 'Misalnya GPS HP bermasalah.',
                  TindakanAbsen.catatMasuk =>
                    'Misalnya lupa absen atau HP tertinggal.',
                  TindakanAbsen.catatPulang =>
                    'Misalnya lupa absen atau HP mati.',
                  TindakanAbsen.susulan => 'Misalnya Wi-Fi sekolah mati.',
                },
                if (!widget.diriSendiri) 'Guru juga dapat membaca catatan ini.',
              ].join(' '),
              alignLabelWithHint: true,
            ),
          ),
          if (!susulan) ...[
            const SizedBox(height: 8),
            _IsianLampiran(
              diganti:
                  _tindakan == TindakanAbsen.koreksi &&
                  _peserta.hari.masuk?.lampiran != null,
              mati: form.mengirim,
              galat: form.pesanIsian('lampiran'),
            ),
          ],
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: GantiHalus(
              child: akibat == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: KotakCatatan(
                        akibat,
                        ikon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Warna.bahaya,
                        ),
                      ),
                    ),
            ),
          ),
          PesanGalat(form.pesanUmum),
          TombolKirim(
            label: switch (_tindakan) {
              TindakanAbsen.koreksi => 'Simpan Koreksi',
              TindakanAbsen.catatMasuk => 'Simpan Absen Masuk',
              TindakanAbsen.catatPulang => 'Simpan Absen Pulang',
              TindakanAbsen.susulan => 'Beri Akses',
            },
            labelMengirim: susulan ? 'Mengirim...' : 'Menyimpan...',
            keadaan: form,
            saatDitekan: _kirim,
          ),
        ],
      ),
    );
  }
}

/// Foto surat, tidak wajib.
class _IsianLampiran extends ConsumerWidget {
  const _IsianLampiran({
    required this.diganti,
    required this.mati,
    required this.galat,
  });

  /// Lampiran yang sudah ada akan tertimpa.
  final bool diganti;
  final bool mati;
  final String? galat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aksi = ref.read(lampiranProvider.notifier);
    final (:foto, galat: galatFoto) = ref.watch(lampiranProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (foto != null) ...[const SizedBox(height: 8), PratinjauFoto(foto)],
        Wrap(
          spacing: 20,
          children: [
            TextButton.icon(
              onPressed: mati ? null : aksi.pilih,
              style: tombolTeksRata,
              icon: const Icon(Icons.attach_file_rounded, size: 20),
              label: Text(
                foto != null
                    ? 'Ganti Foto'
                    : diganti
                    ? 'Ganti Lampiran'
                    : 'Lampirkan Foto Surat',
              ),
            ),
            if (foto != null)
              TextButton(
                onPressed: mati ? null : aksi.lepas,
                style: tombolTeksRata,
                child: const Text('Hapus Foto'),
              ),
          ],
        ),
        PesanGalat(galatFoto ?? galat),
      ],
    );
  }
}
