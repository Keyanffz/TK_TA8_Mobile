import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Blok hijau berisi judul, dan lembar krem berisi isi halaman di bawahnya.
///
/// Biasanya lembar yang mengisi sisa layar, supaya form berada di tengah dan tidak tertutup keyboard.
/// Dengan [blokPenuh] sebaliknya: hijau mengisi layar dan lembar setinggi isinya.
class KerangkaLembar extends StatelessWidget {
  const KerangkaLembar({
    required this.judul,
    required this.isi,
    this.keterangan,
    this.langkah,
    this.denganLogo = false,
    this.blokPenuh = false,
    super.key,
  });

  final String judul;
  final Widget isi;
  final String? keterangan;
  final String? langkah;
  final bool denganLogo;
  final bool blokPenuh;

  @override
  Widget build(BuildContext context) {
    final blok = _Blok(this);
    final lembar = _Lembar(isi);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Warna.hijau,
        body: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: blokPenuh
                    ? [Expanded(child: blok), lembar]
                    : [blok, Expanded(child: lembar)],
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
    final KerangkaLembar(:langkah, :keterangan, :blokPenuh) = kerangka;
    final ukuranLogo = blokPenuh ? 112.0 : 72.0;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (kerangka.denganLogo) ...[
              Image.asset(
                'assets/gambar/logo-tk.png',
                width: ukuranLogo,
                height: ukuranLogo,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 16),
            ],
            if (langkah != null)
              Text(
                langkah,
                style: huruf.titleLarge?.copyWith(color: Warna.bintang),
              ),
            Semantics(
              header: true,
              child: Text(
                kerangka.judul,
                style: (blokPenuh ? huruf.headlineLarge : huruf.headlineMedium)
                    ?.copyWith(color: Colors.white),
              ),
            ),
            if (keterangan != null) ...[
              const SizedBox(height: 8),
              Text(
                keterangan,
                style: huruf.bodyLarge?.copyWith(color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Lembar extends StatelessWidget {
  const _Lembar(this.isi);

  final Widget isi;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Warna.latar,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.all(24), child: isi),
      ),
    );
  }
}
