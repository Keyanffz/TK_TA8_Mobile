import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/konfigurasi.dart';
import 'tema/warna.dart';

/// Lembar krem setinggi isinya menempel di bawah layar, blok hijau mengisi sisanya.
/// Saat keyboard muncul, lembar naik tepat di atasnya dan blok hijau yang mengecil.
class KerangkaLembar extends StatelessWidget {
  const KerangkaLembar({
    required this.judul,
    required this.isi,
    this.keterangan,
    this.langkah,
    this.denganMerek = false,
    super.key,
  });

  final String judul;
  final Widget isi;
  final String? keterangan;
  final String? langkah;

  /// Logo dan nama sekolah di tengah blok hijau, di atas judul.
  final bool denganMerek;

  @override
  Widget build(BuildContext context) {
    // Dibaca di luar Scaffold, karena di dalamnya tinggi keyboard sudah dipotong.
    final tinggiTersisa =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final blok = SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: denganMerek
            ? _Merek(
                judul: judul,
                keterangan: keterangan,
                ukuranLogo: ((tinggiTersisa - 460) * 0.3).clamp(48, 120),
              )
            : _Judul(judul: judul, langkah: langkah, keterangan: keterangan),
      ),
    );
    final lembar = DecoratedBox(
      decoration: const BoxDecoration(
        color: Warna.latar,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.all(20), child: isi),
      ),
    );

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Warna.hijau,
        body: CustomScrollView(
          // Kalau layar tidak cukup, yang terpotong logonya, bukan isiannya.
          reverse: denganMerek,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: blok),
                  lembar,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Merek extends StatelessWidget {
  const _Merek({
    required this.judul,
    required this.keterangan,
    required this.ukuranLogo,
  });

  final String judul;
  final String? keterangan;
  final double ukuranLogo;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final keterangan = this.keterangan;
    final lebar = MediaQuery.sizeOf(context).width - 40;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/gambar/logo-tk.png',
          width: ukuranLogo,
          height: ukuranLogo,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 12),
        Text(
          namaSekolah,
          textAlign: TextAlign.center,
          style: huruf.headlineMedium?.copyWith(color: Colors.white),
        ),
        Semantics(
          header: true,
          child: Text(
            judul,
            textAlign: TextAlign.center,
            style: huruf.titleLarge?.copyWith(color: Colors.white),
          ),
        ),
        if (keterangan != null) ...[
          const SizedBox(height: 8),
          Padding(
            // Selebar 280 supaya dua barisnya seimbang, bukan satu kata sendirian di bawah. Bukan ConstrainedBox,
            // karena tinggi teksnya lalu dihitung dari lebar penuh dan halaman meluber di layar pendek.
            padding: EdgeInsets.symmetric(
              horizontal: math.max(0, (lebar - 280) / 2),
            ),
            child: Text(
              keterangan,
              textAlign: TextAlign.center,
              style: huruf.bodyLarge?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul({
    required this.judul,
    required this.langkah,
    required this.keterangan,
  });

  final String judul;
  final String? langkah;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final langkah = this.langkah;
    final keterangan = this.keterangan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (langkah != null)
          Text(langkah, style: huruf.labelLarge?.copyWith(color: Colors.white)),
        Semantics(
          header: true,
          child: Text(
            judul,
            style: huruf.headlineMedium?.copyWith(color: Colors.white),
          ),
        ),
        if (keterangan != null) ...[
          const SizedBox(height: 4),
          Text(
            keterangan,
            style: huruf.bodyLarge?.copyWith(color: Colors.white),
          ),
        ],
      ],
    );
  }
}
