import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/galat_api.dart';

class KeadaanForm {
  const KeadaanForm({
    this.mengirim = false,
    this.berhasil = false,
    this.galat,
    this.bolehLagiPada,
  });

  final bool mengirim;

  /// Sudah diterima backend dan halamannya sebentar lagi tertutup. [mengirim] masih true.
  final bool berhasil;
  final GalatApi? galat;

  /// Diisi setelah 429, dari header `Retry-After`.
  final DateTime? bolehLagiPada;

  /// Ditampilkan di atas tombol kirim. Isian yang salah bisa berada di luar layar.
  String? get pesanUmum => (galat?.isian.isEmpty ?? true)
      ? galat?.pesan
      : 'Ada isian yang belum benar. Periksa isian yang ditandai di atas.';

  String? pesanIsian(String nama) => galat?.isian[nama];
}

/// Dipakai semua form: satu pengiriman sekaligus, galat dari backend disimpan untuk ditampilkan.
class FormViewModel extends Notifier<KeadaanForm> {
  static const lamaCentang = Duration(milliseconds: 400);

  @override
  KeadaanForm build() => const KeadaanForm();

  Future<void> kirim(Future<void> Function() aksi) async {
    if (state.mengirim) return;
    state = const KeadaanForm(mengirim: true);
    try {
      await aksi();
      if (ref.mounted) state = const KeadaanForm();
    } on GalatApi catch (galat) {
      if (!ref.mounted) return;
      final tunggu = galat.tungguDetik;
      state = KeadaanForm(
        galat: galat,
        bolehLagiPada: tunggu == null
            ? null
            : DateTime.now().add(Duration(seconds: tunggu)),
      );
    } catch (_) {
      // Bug atau balasan yang tidak sesuai kontrak: form harus bisa dikirim lagi, galatnya tetap dilaporkan.
      if (ref.mounted) state = const KeadaanForm(galat: GalatApi.server());
      rethrow;
    }
  }

  /// Dipanggil di dalam aksi [kirim], sesudah backend menerima dan sebelum halamannya ditutup, supaya centangnya terlihat.
  Future<void> tandaiBerhasil() async {
    if (!ref.mounted) return;
    state = const KeadaanForm(mengirim: true, berhasil: true);
    if (!SemanticsBinding.instance.disableAnimations) {
      await Future<void>.delayed(lamaCentang);
    }
  }

  void hapusGalat() {
    if (state.galat != null && state.bolehLagiPada == null) {
      state = const KeadaanForm();
    }
  }
}
