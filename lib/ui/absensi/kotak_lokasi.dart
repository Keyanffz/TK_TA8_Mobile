import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/gerak.dart';
import '../core/kartu.dart';
import '../core/tema/tema.dart';
import '../core/tema/warna.dart';
import 'absen_view_model.dart';
import 'absensi_view_model.dart';

/// Jarak ke sekolah sebelum dikirim, atau yang harus dibereskan supaya lokasinya terbaca.
/// Peringatannya tidak menahan kiriman, karena yang memutuskan backend.
class KotakLokasi extends ConsumerWidget {
  const KotakLokasi(this.lokasi, {required this.sudahDitolak, super.key});

  final KeadaanLokasi lokasi;

  /// Backend sudah menyebut jarak atau ketepatannya, jadi tidak diulang di sini.
  final bool sudahDitolak;

  static const _aman = Icon(Icons.location_on_outlined, color: Warna.hijauTua);
  static const _masalah = Icon(
    Icons.location_off_outlined,
    color: Warna.bahaya,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aksi = ref.read(absenProvider.notifier);
    final aturan = ref.watch(absensiHariIniProvider).value;

    Widget tombol(String label, VoidCallback saatDitekan) => TextButton(
      onPressed: saatDitekan,
      style: tombolTeksRata,
      child: Text(label),
    );

    final isi = switch (lokasi) {
      LokasiDicari() => const KotakCatatan(
        'Mencari lokasi Anda untuk memastikan Anda berada di sekolah.',
        ikon: SizedBox.square(
          dimension: 24,
          child: Padding(
            padding: EdgeInsets.all(3),
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      ),
      LokasiTerhalang(:final sebab) => KotakCatatan(
        sebab.pesan,
        ikon: _masalah,
        tombol: tombol(sebab.tombol, () => aksi.atasi(sebab)),
      ),
      LokasiTerbaca(:final posisi)
          when sudahDitolak &&
              aturan != null &&
              (aturan.kurangTepat(posisi) || aturan.diLuarArea(posisi)) =>
        KotakCatatan(
          'Jika Anda sudah berada di sekolah, cari lokasi Anda lagi.',
          ikon: _masalah,
          tombol: tombol('Cari Lagi', aksi.cariLokasi),
        ),
      LokasiTerbaca(:final posisi)
          when aturan != null && aturan.kurangTepat(posisi) =>
        KotakCatatan(
          'Lokasi yang terbaca dapat meleset ${posisi.akurasi.ceil()} m. Pindahlah ke tempat terbuka, lalu cari lagi.',
          ikon: _masalah,
          tombol: tombol('Cari Lagi', aksi.cariLokasi),
        ),
      LokasiTerbaca(:final posisi)
          when aturan != null && aturan.diLuarArea(posisi) =>
        KotakCatatan(
          'Anda terbaca ${aturan.jarak(posisi)} m dari sekolah. Absen diterima dalam jarak paling jauh ${aturan.radius} m.',
          ikon: _masalah,
          tombol: tombol('Cari Lagi', aksi.cariLokasi),
        ),
      LokasiTerbaca(:final posisi) => KotakCatatan(switch (aturan?.jarak(
        posisi,
      )) {
        final jarak? => 'Lokasi terbaca, $jarak m dari sekolah.',
        null => 'Lokasi terbaca.',
      }, ikon: _aman),
    };
    return Semantics(
      liveRegion: true,
      child: GantiHalus(
        child: KeyedSubtree(key: ValueKey(isi.teks), child: isi),
      ),
    );
  }
}
