import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_password.dart';
import '../core/form/kolom_teks.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tombol_kirim.dart';
import '../core/kerangka_lembar.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'tombol_google.dart';

final masukFormProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

class MasukScreen extends ConsumerStatefulWidget {
  const MasukScreen({super.key});

  @override
  ConsumerState<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends ConsumerState<MasukScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _password = TextEditingController();

  /// Cara yang terakhir dicoba, supaya pesan dan tombolnya cocok.
  bool _lewatGoogle = false;

  /// Sebab sesi berakhir tidak perlu lagi sesudah pengguna mencoba masuk.
  bool _sudahMencoba = false;

  @override
  void dispose() {
    _nama.dispose();
    _password.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!periksaForm(_form)) return;
    final nama = _denganEmail
        ? _nama.text.trim()
        : AturanIsian.rapikanNis(_nama.text);
    setState(() {
      _lewatGoogle = false;
      _sudahMencoba = true;
    });
    final form = ref.read(masukFormProvider.notifier);
    form.kirim(() async {
      await ref
          .read(sesiProvider.notifier)
          .masuk(
            nama: nama,
            password: _password.text,
            saatDiterima: form.tandaiBerhasil,
          );
      TextInput.finishAutofillContext();
    });
  }

  void _kirimGoogle() {
    setState(() {
      _lewatGoogle = true;
      _sudahMencoba = true;
    });
    ref
        .read(masukFormProvider.notifier)
        .kirim(ref.read(sesiProvider.notifier).masukGoogle);
  }

  bool get _denganEmail => _nama.text.contains('@');

  String? _pesan(KeadaanForm keadaan) {
    final galat = keadaan.galat;
    if (galat == null) return null;
    if (_lewatGoogle) return keadaan.pesanIsian('credential') ?? galat.pesan;
    if (galat.kode != KodeGalat.isianSalah) return galat.pesan;
    return _denganEmail
        ? 'Email atau password salah. Jika Anda guru, masuk dengan Google.'
        : 'NIS anak atau password salah. Jika lupa password, minta Kepala Sekolah mengembalikannya ke password awal.';
  }

  @override
  Widget build(BuildContext context) {
    final sesi = ref.watch(sesiProvider).value;
    final keadaan = ref.watch(masukFormProvider);
    final hapusGalat = ref.read(masukFormProvider.notifier).hapusGalat;

    return KerangkaLembar(
      denganMerek: true,
      judul: 'Masuk ke akun Anda',
      keterangan: 'NIS anak dan password awal ada di kartu akun dari sekolah.',
      isi: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PesanGalat(
                sesi is BelumMasuk && !_sudahMencoba ? sesi.pesan : null,
              ),
              KolomTeks(
                style: hurufKode,
                controller: _nama,
                autocorrect: false,
                // Jangan digabung dengan keyboard email: jenis isiannya jadi keliru di Android dan ketikan hilang.
                enableSuggestions: false,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                onChanged: (_) => hapusGalat(),
                validator: AturanIsian.wajib('NIS anak atau email'),
                decoration: const InputDecoration(
                  labelText: 'NIS anak atau email',
                ),
              ),
              const SizedBox(height: 16),
              KolomPassword(
                label: 'Password',
                pengendali: _password,
                autofill: AutofillHints.password,
                validator: (nilai) =>
                    (nilai ?? '').isEmpty ? 'Password wajib diisi.' : null,
                saatBerubah: hapusGalat,
                saatSelesai: _kirim,
              ),
              const SizedBox(height: 20),
              PesanGalat(_pesan(keadaan)),
              TombolKirim(
                label: 'Masuk',
                labelMengirim: 'Memeriksa...',
                keadaan: _lewatGoogle ? const KeadaanForm() : keadaan,
                saatDitekan: _kirim,
              ),
              // Yang sedang mengetik tidak memakai Google, dan ruang di atas keyboard sempit.
              if (MediaQuery.viewInsetsOf(context).bottom == 0) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'atau',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Warna.teksRedup),
                  ),
                ),
                TombolGoogle(
                  memeriksa: keadaan.mengirim && _lewatGoogle,
                  saatDitekan: _kirimGoogle,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
