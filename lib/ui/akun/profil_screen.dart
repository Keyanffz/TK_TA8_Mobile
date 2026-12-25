import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/halaman.dart';
import '../core/kartu.dart';
import '../ganti_password/form_password.dart';
import '../sesi/sesi_view_model.dart';
import 'form_profil.dart';

void _tersimpan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  context.pop();
}

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider).value;
    if (sesi is! SudahMasuk) return const SizedBox.shrink();
    return Halaman(
      judul: 'Profil Saya',
      bisaKembali: true,
      isi: GulirHalaman(
        utama: KartuUtama(
          child: FormProfil(
            sesi.pengguna,
            labelSimpan: 'Simpan Profil',
            saatTersimpan: () => _tersimpan(context, 'Profil sudah disimpan.'),
          ),
        ),
      ),
    );
  }
}

class PasswordScreen extends StatelessWidget {
  const PasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => Halaman(
    judul: 'Ganti Password',
    bisaKembali: true,
    isi: GulirHalaman(
      utama: KartuUtama(
        child: FormPassword(
          awal: false,
          saatTersimpan: () => _tersimpan(context, 'Password sudah diganti.'),
        ),
      ),
    ),
  );
}
