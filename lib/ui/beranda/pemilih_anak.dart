import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/pengguna.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';

/// Anak yang datanya sedang ditampilkan, dengan tombol ganti kalau wali punya lebih dari satu anak.
class PemilihAnak extends ConsumerWidget {
  const PemilihAnak(this.sesi, {super.key});

  final SudahMasuk sesi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktif = sesi.anakAktif;
    if (aktif == null) {
      return Text(
        'Belum ada anak yang tertaut ke akun ini. Hubungi Kepala Sekolah.',
        style: Theme.of(context).textTheme.bodyLarge,
      );
    }
    return Material(
      color: Warna.kartu,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Warna.garis),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BarisAnak(aktif),
          if (sesi.pengguna.anak.length > 1)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 8),
              child: TextButton(
                onPressed: () => _pilih(context, ref, aktif),
                child: const Text('Ganti anak'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pilih(BuildContext context, WidgetRef ref, Anak aktif) async {
    final id = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Warna.latar,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (konteks) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Tampilkan data anak',
                  style: Theme.of(konteks).textTheme.titleLarge,
                ),
              ),
              for (final anak in sesi.pengguna.anak)
                _BarisAnak(
                  anak,
                  terpilih: anak.id == aktif.id,
                  saatDiketuk: () => Navigator.pop(konteks, anak.id),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
    if (id != null) await ref.read(sesiProvider.notifier).pilihAnak(id);
  }
}

class _BarisAnak extends StatelessWidget {
  const _BarisAnak(this.anak, {this.terpilih = false, this.saatDiketuk});

  final Anak anak;
  final bool terpilih;
  final VoidCallback? saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Semantics(
      button: saatDiketuk != null,
      selected: terpilih,
      child: InkWell(
        onTap: saatDiketuk,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: Warna.hijauLembut,
                  child: Text(
                    anak.namaPanggilan.characters.first.toUpperCase(),
                    style: huruf.titleLarge?.copyWith(color: Warna.hijauTua),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(anak.namaPanggilan, style: huruf.titleLarge),
                    Text(anak.keterangan, style: huruf.bodyMedium),
                  ],
                ),
              ),
              if (terpilih) const Icon(Icons.check, color: Warna.hijauTua),
            ],
          ),
        ),
      ),
    );
  }
}
