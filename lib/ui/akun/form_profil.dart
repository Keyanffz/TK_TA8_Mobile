import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/tema/tema.dart';
import '../sesi/sesi_view_model.dart';

final _formProvider = NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(
  FormViewModel.new,
);

/// Dipakai saat melengkapi profil pertama kali dan saat mengubahnya dari Akun.
class FormProfil extends ConsumerStatefulWidget {
  const FormProfil(
    this.pengguna, {
    required this.labelSimpan,
    this.saatTersimpan,
    super.key,
  });

  final Pengguna pengguna;
  final String labelSimpan;
  final VoidCallback? saatTersimpan;

  @override
  ConsumerState<FormProfil> createState() => _FormProfilState();
}

class _FormProfilState extends ConsumerState<FormProfil> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengguna.nama);
  late final _noHp = TextEditingController(text: widget.pengguna.noHp);
  late final _alamat = TextEditingController(text: widget.pengguna.alamat);
  late final _pekerjaan = TextEditingController(
    text: widget.pengguna.pekerjaan,
  );
  late final _nik = TextEditingController(text: widget.pengguna.nik);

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
    final form = ref.read(_formProvider.notifier);
    form.kirim(() async {
      await ref
          .read(sesiProvider.notifier)
          .simpanProfil(
            nama: _nama.text.trim(),
            noHp: _noHp.text.trim(),
            alamat: _alamat.text.trim(),
            pekerjaan: _pekerjaan.text.trim(),
            nik: nik.isEmpty ? null : nik,
            saatDiterima: form.tandaiBerhasil,
          );
      if (mounted) widget.saatTersimpan?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = ref.watch(_formProvider);
    final hapusGalat = ref.read(_formProvider.notifier).hapusGalat;

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KolomTeks(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Nama', maksimal: 255),
            forceErrorText: keadaan.pesanIsian('nama'),
            decoration: InputDecoration(
              labelText: 'Nama Anda',
              helperText: widget.pengguna.profilLengkap ? null : 'Nama dari sekolah mungkin masih sementara. Tulis nama lengkap Anda, misalnya Budi Santoso.',
            ),
          ),
          const SizedBox(height: 16),
          KolomTeks(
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
              helperText: 'Gunakan nomor yang aktif di WhatsApp.',
            ),
          ),
          const SizedBox(height: 16),
          KolomTeks(
            controller: _alamat,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            autofillHints: const [AutofillHints.fullStreetAddress],
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Alamat', maksimal: 500),
            forceErrorText: keadaan.pesanIsian('alamat'),
            decoration: const InputDecoration(
              labelText: 'Alamat rumah',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          KolomTeks(
            controller: _pekerjaan,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => hapusGalat(),
            validator: AturanIsian.wajib('Pekerjaan', maksimal: 100),
            forceErrorText: keadaan.pesanIsian('pekerjaan'),
            decoration: const InputDecoration(labelText: 'Pekerjaan'),
          ),
          const SizedBox(height: 16),
          KolomTeks(
            controller: _nik,
            style: hurufKode,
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
              helperText: '16 angka sesuai KTP.',
            ),
          ),
          const SizedBox(height: 20),
          PesanGalat(keadaan.pesanUmum),
          TombolKirim(
            label: widget.labelSimpan,
            labelMengirim: 'Menyimpan...',
            keadaan: keadaan,
            saatDitekan: _kirim,
          ),
        ],
      ),
    );
  }
}
