import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/konfigurasi.dart';
import 'tema/warna.dart';

/// Blok hijau berisi judul, dan lembar krem berisi isi halaman di bawahnya.
///
/// Semua isi menempel ke atas, jadi letaknya tidak berubah saat keyboard muncul atau hilang.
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

  /// Logo dan nama sekolah di atas judul, dengan tinggi blok yang sama di setiap halaman yang memakainya.
  final bool denganMerek;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Warna.hijau,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Blok(this),
                  Expanded(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Warna.latar,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: isi,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blok extends StatelessWidget {
  const _Blok(this.kerangka);

  final KerangkaLembar kerangka;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final KerangkaLembar(:langkah, :keterangan, :denganMerek) = kerangka;

    return ConstrainedBox(
      constraints: BoxConstraints(
        // sizeOf tidak ikut mengecil saat keyboard muncul.
        minHeight: denganMerek ? MediaQuery.sizeOf(context).height * 0.3 : 0,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (denganMerek)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/gambar/logo-tk.png',
                        width: 48,
                        height: 48,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          namaSekolah,
                          style: huruf.titleLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (langkah != null)
                    Text(
                      langkah,
                      style: huruf.labelLarge?.copyWith(color: Colors.white),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      kerangka.judul,
                      style: huruf.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (keterangan != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        keterangan,
                        style: huruf.bodyLarge?.copyWith(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
