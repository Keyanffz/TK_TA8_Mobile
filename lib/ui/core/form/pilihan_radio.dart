import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tema/warna.dart';

/// Satu pilihan wajib dari beberapa yang pendek, semuanya terlihat sekaligus.
class PilihanRadio<T extends Object> extends StatelessWidget {
  const PilihanRadio({
    required this.label,
    required this.pilihan,
    required this.pesanKosong,
    required this.saatBerubah,
    this.awal,
    this.galat,
    this.wajib = _selalu,
    super.key,
  });

  final String label;

  /// Nilai dan tulisannya, menurut urutan tampil.
  final Map<T, String> pilihan;
  final String pesanKosong;
  final ValueChanged<T> saatBerubah;
  final T? awal;
  final String? galat;

  /// Ditanyakan setiap kali formnya diperiksa. Selain itu selalu wajib.
  final bool Function() wajib;

  static bool _selalu() => true;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return FormField<T>(
      initialValue: awal,
      validator: (nilai) => nilai == null && wajib() ? pesanKosong : null,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      forceErrorText: galat,
      builder: (kolom) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: huruf.labelLarge),
          RadioGroup<T>(
            groupValue: kolom.value,
            onChanged: (nilai) {
              if (nilai == null) return;
              HapticFeedback.selectionClick();
              kolom.didChange(nilai);
              saatBerubah(nilai);
            },
            child: Column(
              children: [
                for (final MapEntry(key: nilai, value: tulisan)
                    in pilihan.entries)
                  RadioListTile(
                    value: nilai,
                    title: Text(tulisan, style: huruf.bodyLarge),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              ],
            ),
          ),
          if (kolom.errorText case final pesan?)
            Text(pesan, style: huruf.bodyMedium?.copyWith(color: Warna.bahaya)),
        ],
      ),
    );
  }
}
