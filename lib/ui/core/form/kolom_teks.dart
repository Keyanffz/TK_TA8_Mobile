import 'package:material_ui/material_ui.dart';

/// Isian teks di semua form. Galatnya hilang begitu isiannya dibetulkan, bukan baru saat dikirim lagi.
class KolomTeks extends TextFormField {
  KolomTeks({
    super.key,
    super.controller,
    super.initialValue,
    super.style,
    super.keyboardType,
    super.textCapitalization,
    super.textInputAction,
    super.autofillHints,
    super.inputFormatters,
    super.obscureText,
    super.autocorrect,
    super.enableSuggestions,
    super.enableIMEPersonalizedLearning,
    super.minLines,
    super.maxLines,
    super.onChanged,
    super.onFieldSubmitted,
    super.validator,
    super.forceErrorText,
    super.decoration,
  }) : super(autovalidateMode: AutovalidateMode.onUserInteractionIfError);
}
