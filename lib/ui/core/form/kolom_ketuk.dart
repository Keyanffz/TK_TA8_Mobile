import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/format.dart';
import '../tema/warna.dart';

/// Isian yang nilainya dipilih, bukan diketik. Bentuknya sama dengan `TextFormField` di sebelahnya, tetapi berupa tombol,
/// supaya bisa dibuka dengan keyboard dan dikenali pembaca layar.
class _KolomKetuk extends StatefulWidget {
  const _KolomKetuk({
    required this.label,
    required this.awal,
    required this.ikon,
    required this.pilih,
    required this.validator,
    required this.galat,
  });

  final String label;
  final String? awal;
  final IconData ikon;

  /// Tulisan barunya, atau null kalau tidak jadi memilih.
  final Future<String?> Function() pilih;
  final FormFieldValidator<String>? validator;
  final String? galat;

  @override
  State<_KolomKetuk> createState() => _KolomKetukState();
}

class _KolomKetukState extends State<_KolomKetuk> {
  final _fokus = FocusNode();

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _buka(FormFieldState<String> kolom) async {
    // Tanpa ini papan ketik milik isian sebelumnya muncul lagi sesudah memilih.
    _fokus.requestFocus();
    final teks = await widget.pilih();
    if (teks != null && mounted) kolom.didChange(teks);
  }

  @override
  Widget build(BuildContext context) => FormField<String>(
    initialValue: widget.awal,
    validator: widget.validator,
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    forceErrorText: widget.galat,
    builder: (kolom) {
      final teks = kolom.value ?? '';
      return MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            focusNode: _fokus,
            onTap: () => _buka(kolom),
            onFocusChange: (_) => setState(() {}),
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              isEmpty: teks.isEmpty,
              isFocused: _fokus.hasFocus,
              decoration: InputDecoration(
                labelText: widget.label,
                errorText: kolom.errorText,
                suffixIcon: Icon(widget.ikon),
              ),
              // Teks kosong sedikit lebih tinggi dari teks berisi, jadi kolomnya bergeser begitu dipilih.
              child: ExcludeSemantics(
                excluding: teks.isEmpty,
                child: Text(
                  teks.isEmpty ? '\u00A0' : teks,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Satu tanggal. Untuk tanggal lahir, tahunnya dipilih dulu.
class KolomTanggal extends StatelessWidget {
  const KolomTanggal({
    required this.label,
    required this.bukaDi,
    required this.palingAwal,
    required this.palingAkhir,
    required this.saatDipilih,
    this.tahunDulu = true,
    this.nilai,
    this.validator,
    this.galat,
    super.key,
  });

  final String label;
  final bool tahunDulu;

  /// Tanggal yang terbuka selama belum ada yang dipilih.
  final DateTime bukaDi;
  final DateTime palingAwal;
  final DateTime palingAkhir;
  final ValueChanged<DateTime> saatDipilih;
  final DateTime? nilai;
  final FormFieldValidator<String>? validator;
  final String? galat;

  @override
  Widget build(BuildContext context) => _KolomKetuk(
    label: label,
    awal: switch (nilai) {
      final tanggal? => formatTanggal(tanggal),
      null => null,
    },
    ikon: Icons.calendar_month_outlined,
    validator: validator,
    galat: galat,
    pilih: () async {
      final pilihan = await showDatePicker(
        context: context,
        helpText: label,
        initialDatePickerMode: tahunDulu
            ? DatePickerMode.year
            : DatePickerMode.day,
        firstDate: palingAwal,
        initialDate: nilai ?? bukaDi,
        lastDate: palingAkhir,
      );
      if (pilihan == null) return null;
      saatDipilih(pilihan);
      return formatTanggal(pilihan);
    },
  );
}

/// Satu dari daftar yang terlalu panjang untuk `PilihanRadio`. Daftarnya terbuka dari bawah layar.
class KolomPilihan extends StatelessWidget {
  const KolomPilihan({
    required this.label,
    required this.pilihan,
    required this.saatDipilih,
    this.nilai,
    this.bisaDikosongkan = false,
    this.validator,
    this.galat,
    super.key,
  });

  final String label;

  /// Kode dan tulisannya, menurut urutan tampil.
  final Map<String, String> pilihan;

  /// Null kalau dikosongkan lagi.
  final ValueChanged<String?> saatDipilih;
  final String? nilai;
  final bool bisaDikosongkan;
  final FormFieldValidator<String>? validator;
  final String? galat;

  @override
  Widget build(BuildContext context) => _KolomKetuk(
    label: label,
    awal: pilihan[nilai],
    ikon: Icons.expand_more_rounded,
    validator: validator,
    galat: galat,
    pilih: () async {
      final hasil = await showModalBottomSheet<({String? kode})>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Warna.kartu,
        builder: _daftar,
      );
      if (hasil == null) return null;
      HapticFeedback.selectionClick();
      saatDipilih(hasil.kode);
      return pilihan[hasil.kode] ?? '';
    },
  );

  Widget _daftar(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              header: true,
              child: Text(label, style: huruf.titleLarge),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                for (final MapEntry(key: kode, value: tulisan)
                    in pilihan.entries)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(tulisan, style: huruf.bodyLarge),
                    selected: kode == nilai,
                    trailing: kode == nilai
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onTap: () => Navigator.pop(context, (kode: kode)),
                  ),
                if (bisaDikosongkan && nilai != null)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      'Kosongkan',
                      style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
                    ),
                    onTap: () => Navigator.pop(context, (kode: null)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
