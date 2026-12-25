import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/data_anak.dart';
import '../../utils/format.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';

final _formProvider = NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(
  FormViewModel.new,
);

/// Kakak atau adik yang sudah bersekolah di sini. Anak baru didaftarkan lewat PPDB di web.
class TambahAnakScreen extends ConsumerStatefulWidget {
  const TambahAnakScreen({super.key});

  @override
  ConsumerState<TambahAnakScreen> createState() => _TambahAnakScreenState();
}

class _TambahAnakScreenState extends ConsumerState<TambahAnakScreen> {
  final _form = GlobalKey<FormState>();
  final _nis = TextEditingController();
  final _lahir = TextEditingController();
  DateTime? _tanggalLahir;
  HubunganAnak? _hubungan;

  @override
  void dispose() {
    _nis.dispose();
    _lahir.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final kini = DateTime.now();
    final pilihan = await showDatePicker(
      context: context,
      helpText: 'Tanggal lahir anak',
      initialDatePickerMode: DatePickerMode.year,
      firstDate: DateTime(kini.year - 12),
      initialDate: _tanggalLahir ?? DateTime(kini.year - 5, kini.month),
      lastDate: kini,
    );
    if (pilihan == null || !mounted) return;
    ref.read(_formProvider.notifier).hapusGalat();
    setState(() => _tanggalLahir = pilihan);
    _lahir.text = formatTanggal(pilihan);
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final papan = ScaffoldMessenger.of(context);
    ref.read(_formProvider.notifier).kirim(() async {
      final sesi = ref.read(sesiProvider.notifier);
      await sesi.tambahAnak(
        nis: _nis.text.replaceAll(RegExp(r'\s'), '').toUpperCase(),
        tanggalLahir: _tanggalLahir!,
        hubungan: _hubungan!,
      );
      final sekarang = ref.read(sesiProvider).value;
      if (sekarang is SudahMasuk) {
        papan.showSnackBar(
          SnackBar(
            content: Text(
              '${sekarang.anakAktif?.namaPanggilan} sudah ditambahkan ke akun Anda.',
            ),
          ),
        );
      }
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final keadaan = ref.watch(_formProvider);
    final hapusGalat = ref.read(_formProvider.notifier).hapusGalat;
    return Halaman(
      judul: 'Tambah Anak',
      bisaKembali: true,
      isi: GulirHalaman(
        utama: KartuUtama(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Untuk kakak atau adik yang sudah bersekolah di sini. Setelah ditambahkan, semua anak bisa dilihat dari akun ini.',
                  style: huruf.bodyLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nis,
                  style: hurufKode,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => hapusGalat(),
                  validator: AturanIsian.wajib('NIS anak', maksimal: 20),
                  forceErrorText: keadaan.pesanIsian('nis'),
                  decoration: const InputDecoration(
                    labelText: 'NIS anak',
                    helperText: 'Tertulis di kartu akun anak dari sekolah.',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lahir,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  validator: AturanIsian.wajib('Tanggal lahir anak'),
                  forceErrorText: keadaan.pesanIsian('tanggal_lahir'),
                  decoration: const InputDecoration(
                    labelText: 'Tanggal lahir anak',
                    suffixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                _PilihHubungan(
                  galat: keadaan.pesanIsian('hubungan'),
                  saatBerubah: (h) {
                    _hubungan = h;
                    hapusGalat();
                  },
                ),
                const SizedBox(height: 20),
                PesanGalat(keadaan.pesanUmum),
                TombolKirim(
                  label: 'Tambah Anak',
                  labelMengirim: 'Memeriksa data...',
                  mengirim: keadaan.mengirim,
                  bolehLagiPada: keadaan.bolehLagiPada,
                  saatDitekan: _kirim,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PilihHubungan extends StatelessWidget {
  const _PilihHubungan({required this.saatBerubah, required this.galat});

  final ValueChanged<HubunganAnak> saatBerubah;
  final String? galat;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return FormField<HubunganAnak>(
      validator: (nilai) =>
          nilai == null ? 'Pilih hubungan Anda dengan anak.' : null,
      forceErrorText: galat,
      builder: (kolom) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Anda sebagai', style: huruf.labelLarge),
          RadioGroup<HubunganAnak>(
            groupValue: kolom.value,
            onChanged: (nilai) {
              if (nilai == null) return;
              kolom.didChange(nilai);
              saatBerubah(nilai);
            },
            child: Column(
              children: [
                for (final h in HubunganAnak.values)
                  RadioListTile(
                    value: h,
                    title: Text(h.label, style: huruf.bodyLarge),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              ],
            ),
          ),
          if (kolom.errorText case final pesan?)
            Text(pesan, style: huruf.bodyMedium?.copyWith(color: Warna.bahaya)),
        ],
      ),
    );
  }
}
