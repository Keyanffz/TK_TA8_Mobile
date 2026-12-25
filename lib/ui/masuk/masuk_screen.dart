import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_password.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/kerangka_lembar.dart';
import '../sesi/sesi_view_model.dart';

final masukFormProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

class MasukScreen extends ConsumerStatefulWidget {
  const MasukScreen({super.key});

  @override
  ConsumerState<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends ConsumerState<MasukScreen> {
  final _form = GlobalKey<FormState>();
  final _nis = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _nis.dispose();
    _password.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final nis = AturanIsian.rapikanNis(_nis.text);
    ref.read(masukFormProvider.notifier).kirim(() async {
      await ref
          .read(sesiProvider.notifier)
          .masuk(nis: nis, password: _password.text);
      TextInput.finishAutofillContext();
    });
  }

  static String? _pesan(GalatApi? galat) => switch (galat?.kode) {
    null => null,
    KodeGalat.isianSalah => 'NIS anak atau password salah. Periksa kembali NIS di kartu akun dari sekolah.',
    _ => galat!.pesan,
  };

  @override
  Widget build(BuildContext context) {
    final sesi = ref.watch(sesiProvider).value;
    final keadaan = ref.watch(masukFormProvider);
    final hapusGalat = ref.read(masukFormProvider.notifier).hapusGalat;

    return KerangkaLembar(
      denganLogo: true,
      judul: 'Masuk sebagai Wali Murid',
      keterangan: 'Siapkan kartu akun dari sekolah. NIS anak dan password awal tertulis di sana.',
      isi: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (keadaan.galat == null)
                PesanGalat(sesi is BelumMasuk ? sesi.pesan : null),
              TextFormField(
                controller: _nis,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                onChanged: (_) => hapusGalat(),
                validator: AturanIsian.wajib('NIS anak'),
                decoration: const InputDecoration(labelText: 'NIS anak'),
              ),
              const SizedBox(height: 16),
              KolomPassword(
                label: 'Password',
                pengendali: _password,
                autofill: AutofillHints.password,
                keterangan: 'Lupa password? Minta Kepala Sekolah mengembalikannya ke password awal.',
                validator: (nilai) =>
                    (nilai ?? '').isEmpty ? 'Password wajib diisi.' : null,
                saatBerubah: hapusGalat,
                saatSelesai: _kirim,
              ),
              const SizedBox(height: 24),
              PesanGalat(_pesan(keadaan.galat)),
              TombolKirim(
                label: 'Masuk',
                labelMengirim: 'Memeriksa...',
                mengirim: keadaan.mengirim,
                bolehLagiPada: keadaan.bolehLagiPada,
                saatDitekan: _kirim,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
