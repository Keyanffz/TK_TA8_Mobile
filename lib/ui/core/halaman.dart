import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import 'bilah_status.dart';
import 'gerak.dart';
import 'kartu.dart';
import 'tampilan_galat.dart';
import 'tema/ukuran.dart';
import 'tema/warna.dart';

/// Kerangka halaman di dalam menu: bar hijau yang diam, isi bergulir di bawahnya.
class Halaman extends StatelessWidget {
  const Halaman({
    required this.judul,
    required this.isi,
    this.aksi,
    this.bawah,
    this.bisaKembali = false,
    super.key,
  });

  final String judul;
  final Widget isi;

  /// Di pojok kanan atas, setinggi [Ukuran.tombolBar] ditambah [Ukuran.tepiSentuh] di sekelilingnya.
  final Widget? aksi;

  /// Tetap di atas isi saat digulir, di bawah bar hijau supaya tinggi barnya tidak berubah.
  final Widget? bawah;
  final bool bisaKembali;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Warna.latarMenu,
    body: BilahStatus(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarHalaman(judul: judul, aksi: aksi, bisaKembali: bisaKembali),
          if (bawah != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: bawah,
            ),
          Expanded(child: isi),
        ],
      ),
    ),
  );
}

/// Bar hijau dengan tinggi dan letak judul yang sama di semua halaman. Tingginya hanya mengikuti ukuran huruf HP,
/// tidak pernah isinya, supaya judulnya tidak melompat saat pindah halaman.
class BarHalaman extends StatelessWidget {
  const BarHalaman({
    required this.judul,
    this.aksi,
    this.bisaKembali = false,
    super.key,
  });

  final String judul;
  final Widget? aksi;
  final bool bisaKembali;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Warna.hijau,
    child: SafeArea(
      bottom: false,
      child: MediaQuery.withClampedTextScaling(
        // Batas yang sama dengan judul `AppBar` bawaan Flutter.
        maxScaleFactor: 1.34,
        child: Builder(builder: _isi),
      ),
    ),
  );

  Widget _isi(BuildContext context) {
    final aksi = this.aksi;
    final judul = _Judul(this.judul);
    final gaya = Theme.of(context).textTheme.headlineSmall!;
    final satuBaris =
        MediaQuery.textScalerOf(context).scale(gaya.fontSize!) * gaya.height!;
    return SizedBox(
      height: max(Ukuran.tinggiBar, satuBaris * 2 + 16),
      child: Padding(
        padding: EdgeInsets.only(
          right: aksi == null ? 20 : 20 - Ukuran.tepiSentuh,
        ),
        child: Row(
          children: [
            // Logo mengisi tempat tombol kembali, supaya judulnya mulai di titik yang sama.
            Container(
              width: Ukuran.awalJudul,
              padding: EdgeInsets.only(left: bisaKembali ? 8 : 20),
              alignment: Alignment.centerLeft,
              child: bisaKembali
                  ? const BackButton(color: Colors.white)
                  : Image.asset(
                      'assets/gambar/logo-tk.png',
                      width: 40,
                      height: 40,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                    ),
            ),
            if (aksi == null)
              Expanded(child: judul)
            else ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: judul,
              ),
              const SizedBox(width: 12 - Ukuran.tepiSentuh),
              Expanded(
                child: Align(alignment: Alignment.centerRight, child: aksi),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dua baris 22. Yang lebih panjang, misalnya nama tagihan dari sekolah, jadi tiga baris 16 supaya tidak terpotong.
class _Judul extends StatelessWidget {
  const _Judul(this.judul);

  final String judul;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, batas) {
          final pengukur = TextPainter(
            text: TextSpan(text: judul, style: huruf.headlineSmall),
            maxLines: 2,
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: batas.maxWidth);
          final panjang = pengukur.didExceedMaxLines;
          pengukur.dispose();
          return Text(
            judul,
            maxLines: panjang ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style:
                (panjang
                        ? huruf.labelLarge?.copyWith(height: 1.2)
                        : huruf.headlineSmall)
                    ?.copyWith(color: Colors.white),
          );
        },
      ),
    );
  }
}

/// Isi halaman yang bergulir di bawah bar hijau: kartu [utama] dulu, lalu [lainnya].
class GulirHalaman extends StatelessWidget {
  const GulirHalaman({
    this.kepala,
    this.utama,
    this.lainnya = const [],
    this.jarakAtas = 20,
    super.key,
  });

  /// Di atas kartu utama dan ikut bergulir: sapaan, atau pemilih bulan dan tanggal kalau layarnya terlalu pendek untuk
  /// menahannya di atas.
  final Widget? kepala;
  final Widget? utama;
  final List<Widget> lainnya;
  final double jarakAtas;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.fromLTRB(20, jarakAtas, 20, 24),
    children: [
      ?kepala,
      if (utama != null) ...[
        utama!,
        const SizedBox(height: Ukuran.antarBagian),
      ],
      ...lainnya,
    ],
  );
}

/// [GulirHalaman] dari backend: memuat, galat, atau data yang bisa ditarik untuk dimuat ulang.
/// Data yang sudah tampil tidak diganti galat kalau pemuatan ulangnya gagal.
class IsiDariBackend<T> extends StatelessWidget {
  const IsiDariBackend({
    required this.nilai,
    required this.muatUlang,
    required this.lainnya,
    this.kepala,
    this.utama,
    this.jarakAtas = 20,
    super.key,
  });

  final AsyncValue<T> nilai;
  final Future<void> Function() muatUlang;

  /// Lihat [GulirHalaman.kepala]. Tetap ada selama memuat dan saat galat.
  final Widget? kepala;
  final Widget Function(T data)? utama;
  final double jarakAtas;
  final List<Widget> Function(T data) lainnya;

  @override
  Widget build(BuildContext context) =>
      // Jenis isinya hanya berganti sesudah pemuatan pertama, jadi muat ulang tidak menganimasikannya lagi.
      GantiHalus(tinggiTetap: true, child: _isi(context));

  Widget _isi(BuildContext context) {
    if (nilai.hasValue) {
      final data = nilai.requireValue;
      return RefreshIndicator(
        onRefresh: () => _tarik(context),
        child: GulirHalaman(
          kepala: kepala,
          utama: utama?.call(data),
          lainnya: lainnya(data),
          jarakAtas: jarakAtas,
        ),
      );
    }
    final pengganti = KartuUtama(
      child: switch (nilai) {
        AsyncError(:final error, isLoading: false) => TampilanGalat(
          galat: error,
          cobaLagi: () => muatUlang().ignore(),
        ),
        _ => const SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
          ),
        ),
      },
    );
    return GulirHalaman(kepala: kepala, utama: pengganti, jarakAtas: jarakAtas);
  }

  Future<void> _tarik(BuildContext context) async {
    final papan = ScaffoldMessenger.of(context);
    try {
      await muatUlang();
    } on GalatApi catch (galat) {
      papan.showSnackBar(SnackBar(content: Text(galat.pesan)));
    }
  }
}
