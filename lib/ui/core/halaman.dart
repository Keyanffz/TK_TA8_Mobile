import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import 'gerak.dart';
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
    this.bawah,
    this.bisaKembali = false,
    super.key,
  });

  final String judul;
  final Widget isi;

  /// Baris kecil di atas judul.
  final String? sapaan;

  /// Di pojok kanan atas, atau di bawah judul kalau hurufnya besar dan tidak muat di sampingnya.
  final Widget? aksi;

  /// Pilihan bagian di bawah judul, masih di blok hijau.
  final Widget? bawah;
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
                      ? Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [kepala, aksi],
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
            if (bawah != null)
              ColoredBox(
                color: Warna.hijau,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Material(
                    type: MaterialType.transparency,
                    child: bawah,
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

/// Isi halaman yang bergulir di bawah blok hijau: kartu [utama] dulu, lalu [lainnya].
class GulirHalaman extends StatelessWidget {
  const GulirHalaman({
    this.kepala,
    this.utama,
    this.lainnya = const [],
    this.jarakAtas = 20,
    super.key,
  });

  /// Pemilih bulan atau tanggal yang ikut bergulir, untuk layar yang terlalu pendek untuk menahannya di atas.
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
      if (utama != null) ...[utama!, const SizedBox(height: 24)],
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
