import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_password.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';
import '../sesi/tombol_keluar.dart';

final gantiPasswordFormProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

/// Wajib untuk wali yang masih memakai password awal. Backend menolak endpoint lain sampai ini selesai.
class GantiPasswordScreen extends ConsumerStatefulWidget {
  const GantiPasswordScreen({super.key});

  @override
  ConsumerState<GantiPasswordScreen> createState() =>
      _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends ConsumerState<GantiPasswordScreen> {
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
    ref.read(gantiPasswordFormProvider.notifier).kirim(() async {
      await ref
          .read(sesiProvider.notifier)
          .gantiPassword(
            lama: _lama.text,
            baru: _baru.text,
            ulangi: _ulangi.text,
          );
      TextInput.finishAutofillContext();
    });
  }

  String? _periksaBaru(String? nilai) {
    final galat = AturanIsian.passwordBaru(nilai);
    if (galat != null) return galat;
    return nilai == _lama.text
        ? 'Password baru harus berbeda dari password awal.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final keadaan = ref.watch(gantiPasswordFormProvider);
    final hapusGalat = ref.read(gantiPasswordFormProvider.notifier).hapusGalat;
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();

    return KerangkaLembar(
      langkah: sesi.pengguna.profilLengkap ? null : 'Langkah 1 dari 2',
      judul: 'Ganti password awal',
      keterangan: 'Password awal di kartu akun juga diketahui sekolah. Buat password baru yang hanya Anda ketahui.',
      isi: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KolomPassword(
                label: 'Password awal',
                pengendali: _lama,
                autofill: AutofillHints.password,
                keterangan: 'Kode 8 karakter di kartu akun, huruf kecil semua.',
                validator: (nilai) =>
                    (nilai ?? '').isEmpty ? 'Password awal wajib diisi.' : null,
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
                mengirim: keadaan.mengirim,
                bolehLagiPada: keadaan.bolehLagiPada,
                saatDitekan: _kirim,
              ),
              const SizedBox(height: 16),
              Text(
                'Masuk dengan NIS ${sesi.pengguna.username}. Bukan akun Anda?',
                style: huruf.bodyMedium,
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: TombolKeluar(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
