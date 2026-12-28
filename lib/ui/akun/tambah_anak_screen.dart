import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/data_anak.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_ketuk.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/pilihan_radio.dart';
import '../core/form/tombol_kirim.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/tema.dart';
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
  DateTime? _tanggalLahir;
  HubunganAnak? _hubungan;

  @override
  void dispose() {
    _nis.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final papan = ScaffoldMessenger.of(context);
    final form = ref.read(_formProvider.notifier);
    form.kirim(() async {
      final sesi = ref.read(sesiProvider.notifier);
      await sesi.tambahAnak(
        nis: _nis.text.replaceAll(RegExp(r'\s'), '').toUpperCase(),
        tanggalLahir: _tanggalLahir!,
        hubungan: _hubungan!,
      );
      await form.tandaiBerhasil();
      final sekarang = ref.read(sesiProvider).value;
      if (sekarang is WaliMasuk) {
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
    final kini = DateTime.now();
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
                  'Untuk kakak atau adik yang sudah bersekolah di sini. Setelah ditambahkan, semua anak dapat dilihat dari akun ini.',
                  style: huruf.bodyLarge,
                ),
                const SizedBox(height: 16),
                KolomTeks(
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
                KolomTanggal(
                  label: 'Tanggal lahir anak',
                  nilai: _tanggalLahir,
                  bukaDi: DateTime(kini.year - 5, kini.month),
                  palingAwal: DateTime(kini.year - 12),
                  palingAkhir: kini,
                  validator: AturanIsian.wajib('Tanggal lahir anak'),
                  galat: keadaan.pesanIsian('tanggal_lahir'),
                  saatDipilih: (tanggal) {
                    hapusGalat();
                    setState(() => _tanggalLahir = tanggal);
                  },
                ),
                const SizedBox(height: 16),
                PilihanRadio(
                  label: 'Anda sebagai',
                  pilihan: {for (final h in HubunganAnak.values) h: h.label},
                  pesanKosong: 'Pilih hubungan Anda dengan anak.',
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
                  keadaan: keadaan,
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
