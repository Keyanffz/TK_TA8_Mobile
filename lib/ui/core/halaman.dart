import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import 'kartu.dart';
import 'tampilan_galat.dart';
import 'tema/warna.dart';

/// Kerangka halaman di dalam menu: judul di blok hijau yang diam, isi bergulir di bawahnya.
class Halaman extends StatelessWidget {
  const Halaman({
    required this.judul,
    required this.isi,
    this.sapaan,
    this.aksi,
    this.bisaKembali = false,
    super.key,
  });

  final String judul;
  final Widget isi;

  /// Baris kecil di atas judul.
  final String? sapaan;

  /// Di pojok kanan atas, atau di bawah judul kalau huruf HP dibesarkan.
  final Widget? aksi;
  final bool bisaKembali;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final sapaan = this.sapaan;
    final aksi = this.aksi;
    final ringkas = bisaKembali || sapaan != null;
    final teksJudul = Semantics(
      header: true,
      child: Text(
        judul,
        style: (ringkas ? huruf.titleLarge : huruf.headlineMedium)?.copyWith(
          color: Colors.white,
        ),
      ),
    );
    final kepala = sapaan == null
        ? teksJudul
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sapaan,
                style: huruf.bodyLarge?.copyWith(
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              teksJudul,
            ],
          );
    final hurufBesar = MediaQuery.textScalerOf(context).scale(10) > 13;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Warna.latarMenu,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: Warna.hijau,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: bisaKembali
                      ? const EdgeInsets.fromLTRB(4, 4, 20, 4)
                      : const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: aksi != null && hurufBesar
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [kepala, const SizedBox(height: 8), aksi],
                        )
                      : ConstrainedBox(
                          // Setinggi tombol anak, supaya judul tiap tab sebaris.
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Row(
                            children: [
                              if (bisaKembali)
                                const BackButton(color: Colors.white),
                              Expanded(child: kepala),
                              if (aksi != null) ...[
                                const SizedBox(width: 12),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.sizeOf(context).width * 0.5,
                                  ),
                                  child: aksi,
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: isi,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Isi halaman yang bergulir. [utama] menumpang di tepi bawah blok hijau.
class GulirHalaman extends StatelessWidget {
  const GulirHalaman({this.utama, this.lainnya = const [], super.key});

  final Widget? utama;
  final List<Widget> lainnya;

  static const _tumpang = 56.0;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.only(bottom: 24),
    children: [
      if (utama != null)
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Naik 1 supaya tidak ada celah tipis di sambungan blok hijau.
            const Positioned(
              top: -1,
              left: 0,
              right: 0,
              height: _tumpang + 1,
              child: ColoredBox(color: Warna.hijau),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(width: double.infinity, child: utama),
            ),
          ],
        ),
      const SizedBox(height: 20),
      for (final isi in lainnya)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: isi,
        ),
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
    this.utama,
    super.key,
  });

  final AsyncValue<T> nilai;
  final Future<void> Function() muatUlang;
  final Widget Function(T data)? utama;
  final List<Widget> Function(T data) lainnya;

  @override
  Widget build(BuildContext context) {
    if (nilai.hasValue) {
      final data = nilai.requireValue;
      return RefreshIndicator(
        onRefresh: () => _tarik(context),
        child: GulirHalaman(utama: utama?.call(data), lainnya: lainnya(data)),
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
    return GulirHalaman(utama: pengganti);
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
