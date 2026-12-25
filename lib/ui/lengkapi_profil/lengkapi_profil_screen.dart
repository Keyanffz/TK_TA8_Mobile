import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';

final lengkapiProfilFormProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

class LengkapiProfilScreen extends ConsumerWidget {
  const LengkapiProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();
    return KerangkaLembar(
      langkah: 'Langkah terakhir',
      judul: 'Lengkapi profil Anda',
      keterangan: 'Data ini dipakai guru dan sekolah untuk menghubungi Anda.',
      isi: _FormProfil(sesi.pengguna),
    );
  }
}

class _FormProfil extends ConsumerStatefulWidget {
  const _FormProfil(this.pengguna);

  final Pengguna pengguna;

  @override
  ConsumerState<_FormProfil> createState() => _FormProfilState();
}

class _FormProfilState extends ConsumerState<_FormProfil> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengguna.nama);
  late final _noHp = TextEditingController(text: widget.pengguna.noHp);
  final _alamat = TextEditingController();
  final _pekerjaan = TextEditingController();
  final _nik = TextEditingController();

  @override
  void dispose() {
    for (final isian in [_nama, _noHp, _alamat, _pekerjaan, _nik]) {
      isian.dispose();
    }
    super.dispose();
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final nik = _nik.text.trim();
    ref
        .read(lengkapiProfilFormProvider.notifier)
        .kirim(
          () => ref
              .read(sesiProvider.notifier)
              .simpanProfil(
                nama: _nama.text.trim(),
                noHp: _noHp.text.trim(),
                alamat: _alamat.text.trim(),
                pekerjaan: _pekerjaan.text.trim(),
                nik: nik.isEmpty ? null : nik,
              ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = ref.watch(lengkapiProfilFormProvider);
    final hapusGalat = ref.read(lengkapiProfilFormProvider.notifier).hapusGalat;

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Nama', maksimal: 255),
            forceErrorText: keadaan.pesanIsian('nama'),
            decoration: const InputDecoration(
              labelText: 'Nama Anda',
              helperText: 'Nama dari sekolah bisa masih sementara. Tulis nama lengkap Anda, misalnya Budi Santoso.',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _noHp,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumberLocal],
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.nomorHp,
            forceErrorText: keadaan.pesanIsian('no_hp'),
            decoration: const InputDecoration(
              labelText: 'Nomor HP',
              hintText: '08xxxxxxxxxx',
              helperText: 'Pakai nomor yang aktif di WhatsApp.',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _alamat,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            autofillHints: const [AutofillHints.fullStreetAddress],
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Alamat', maksimal: 500),
            forceErrorText: keadaan.pesanIsian('alamat'),
            decoration: const InputDecoration(labelText: 'Alamat rumah'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _pekerjaan,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Pekerjaan', maksimal: 100),
            forceErrorText: keadaan.pesanIsian('pekerjaan'),
            decoration: const InputDecoration(labelText: 'Pekerjaan'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nik,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _kirim(),
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.nikOpsional,
            forceErrorText: keadaan.pesanIsian('nik'),
            decoration: const InputDecoration(
              labelText: 'NIK (opsional)',
              helperText: '16 angka sesuai KTP. Boleh dikosongkan.',
            ),
          ),
          const SizedBox(height: 20),
          PesanGalat(keadaan.pesanUmum),
          TombolKirim(
            label: 'Simpan dan Lanjutkan',
            labelMengirim: 'Menyimpan...',
            mengirim: keadaan.mengirim,
            bolehLagiPada: keadaan.bolehLagiPada,
            saatDitekan: _kirim,
          ),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: TombolKeluar()),
        ],
      ),
    );
  }
}
