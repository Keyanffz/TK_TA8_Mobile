import 'package:material_ui/material_ui.dart';

import '../tema/tema.dart';
import 'kolom_teks.dart';

class KolomPassword extends StatefulWidget {
  const KolomPassword({
    required this.label,
    required this.pengendali,
    required this.validator,
    required this.autofill,
    this.keterangan,
    this.galat,
    this.saatBerubah,
    this.saatSelesai,
    super.key,
  });

  final String label;
  final TextEditingController pengendali;
  final FormFieldValidator<String> validator;
  final String autofill;
  final String? keterangan;
  final String? galat;
  final VoidCallback? saatBerubah;

  /// Diisi di kolom terakhir: tombol keyboard langsung mengirim form.
  final VoidCallback? saatSelesai;

  @override
  State<KolomPassword> createState() => _KolomPasswordState();
}

class _KolomPasswordState extends State<KolomPassword> {
  bool _tampil = false;

  @override
  Widget build(BuildContext context) {
    return KolomTeks(
      style: hurufKode,
      controller: widget.pengendali,
      obscureText: !_tampil,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [widget.autofill],
      textInputAction: widget.saatSelesai == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.saatSelesai?.call(),
      onChanged: (_) => widget.saatBerubah?.call(),
      validator: widget.validator,
      forceErrorText: widget.galat,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.keterangan,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _tampil = !_tampil),
          tooltip: _tampil ? 'Sembunyikan password' : 'Tampilkan password',
          icon: Icon(_tampil ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }
}
