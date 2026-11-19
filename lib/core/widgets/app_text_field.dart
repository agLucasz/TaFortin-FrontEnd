import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';

/// Campo de texto com rótulo em caixa alta acima do input.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.suffix,
    this.obscureText = false,
    this.validator,
    this.errorText,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    this.enabled = true,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final Widget? suffix;
  final bool obscureText;
  final FormFieldValidator<String>? validator;

  /// Erro vindo da API; tem prioridade sobre o [validator].
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypography.label),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          obscuringCharacter: '•',
          style: AppTypography.input,
          validator: validator,
          forceErrorText: errorText,
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onFieldSubmitted: onFieldSubmitted,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(hintText: hintText, suffixIcon: suffix),
        ),
      ],
    );
  }
}
