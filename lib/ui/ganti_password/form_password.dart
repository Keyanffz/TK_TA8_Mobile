import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_password.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../sesi/sesi_view_model.dart';

final _formProvider = NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(
  FormViewModel.new,
);

/// Dipakai saat mengganti password awal dan saat menggantinya lagi dari Akun.
class FormPassword extends ConsumerStatefulWidget {
  const FormPassword({required this.awal, this.saatTersimpan, super.key});

  /// True kalau wali masih memakai password dari kartu akun.
  final bool awal;
  final VoidCallback? saatTersimpan;

  String get namaLama => awal ? 'password awal' : 'password sekarang';

  @override
  ConsumerState<FormPassword> createState() => _FormPasswordState();
}

class _FormPasswordState extends ConsumerState<FormPassword> {
  final _form = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _ulangi = TextEditingController();

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _ulangi.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final form = ref.read(_formProvider.notifier);
    form.kirim(() async {
      await ref
          .read(sesiProvider.notifier)
          .gantiPassword(
            lama: _lama.text,
            baru: _baru.text,
            ulangi: _ulangi.text,
            saatDiterima: form.tandaiBerhasil,
          );
      TextInput.finishAutofillContext();
      if (mounted) widget.saatTersimpan?.call();
    });
  }

  String? _periksaBaru(String? nilai) {
    final galat = AturanIsian.passwordBaru(nilai);
    if (galat != null) return galat;
    return nilai == _lama.text
        ? 'Password baru harus berbeda dari ${widget.namaLama}.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = ref.watch(_formProvider);
    final hapusGalat = ref.read(_formProvider.notifier).hapusGalat;
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KolomPassword(
              label: 'Password ${widget.awal ? 'awal' : 'sekarang'}',
              pengendali: _lama,
              autofill: AutofillHints.password,
              keterangan: widget.awal
                  ? 'Kode 8 karakter di kartu akun, semuanya huruf kecil.'
                  : null,
              validator: (nilai) => (nilai ?? '').isEmpty
                  ? 'Password ${widget.awal ? 'awal' : 'sekarang'} wajib diisi.'
                  : null,
              galat: keadaan.pesanIsian('current_password'),
              saatBerubah: hapusGalat,
            ),
            const SizedBox(height: 16),
            KolomPassword(
              label: 'Password baru',
              pengendali: _baru,
              autofill: AutofillHints.newPassword,
              keterangan: 'Minimal 8 karakter, berisi huruf dan angka. Tidak boleh sama dengan tanggal lahir anak.',
              validator: _periksaBaru,
              galat: keadaan.pesanIsian('password'),
              saatBerubah: hapusGalat,
            ),
            const SizedBox(height: 16),
            KolomPassword(
              label: 'Ulangi password baru',
              pengendali: _ulangi,
              autofill: AutofillHints.newPassword,
              validator: (nilai) =>
                  nilai == _baru.text ? null : 'Password baru tidak sama.',
              saatBerubah: hapusGalat,
              saatSelesai: _kirim,
            ),
            const SizedBox(height: 20),
            PesanGalat(keadaan.pesanUmum),
            TombolKirim(
              label: 'Simpan Password Baru',
              labelMengirim: 'Menyimpan...',
              keadaan: keadaan,
              saatDitekan: _kirim,
            ),
          ],
        ),
      ),
    );
  }
}
