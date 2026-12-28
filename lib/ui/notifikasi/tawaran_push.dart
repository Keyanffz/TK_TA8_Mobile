import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/push_hp.dart';
import '../core/kartu.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'push_view_model.dart';

/// Penjelasan sebelum pertanyaan izin dari Android, yang hanya boleh muncul dua kali.
Future<void> tawarkanPush(BuildContext context, WidgetRef ref) async {
  final aksi = ref.read(pushProvider.notifier);
  final yangDikabarkan = switch (ref.read(sesiProvider).value) {
    StafMasuk(:final staf) when staf.kepalaSekolah =>
      'pendaftar PPDB baru atau wali murid yang menautkan anaknya',
    StafMasuk() =>
      'pengumuman sekolah, absensi yang dikoreksi, atau akses absen susulan',
    _ => 'tagihan baru, pembayaran yang dicatat, atau pengumuman sekolah',
  };
  final mau = await showDialog<bool>(
    context: context,
    builder: (konteks) => AlertDialog(
      title: const Text('Nyalakan notifikasi?'),
      content: Text(
        'Anda akan diberi tahu saat ada $yangDikabarkan, tanpa harus membuka aplikasi.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(konteks, false),
          child: const Text('Nanti'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(konteks, true),
          child: const Text('Nyalakan'),
        ),
      ],
    ),
  );
  await (mau == true ? aksi.nyalakan() : aksi.nanti());
}

/// Baris di atas daftar notifikasi, selama HP ini belum menerima pemberitahuan.
class KotakPushMati extends ConsumerWidget {
  const KotakPushMati({super.key});

  Future<void> _nyalakan(BuildContext context, WidgetRef ref) async {
    final papan = ScaffoldMessenger.of(context);
    final izin = await ref.read(pushProvider.notifier).nyalakan();
    if (izin == IzinPush.nyala) return;
    papan.showSnackBar(
      const SnackBar(
        content: Text(
          'Izinkan melalui Pengaturan HP, di bagian notifikasi untuk aplikasi ini.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final huruf = Theme.of(context).textTheme;
    return IsiKotak(
      diakhiriTombolTeks: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notifikasi di HP ini belum menyala', style: huruf.titleMedium),
          Text(
            'Kabar baru hanya terlihat saat Anda membuka aplikasi.',
            style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
          ),
          TextButton(
            onPressed: () => _nyalakan(context, ref),
            style: tombolTeksRata,
            child: const Text('Nyalakan'),
          ),
        ],
      ),
    );
  }
}
