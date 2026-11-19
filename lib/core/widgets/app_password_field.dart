import 'package:material_ui/material_ui.dart';

import 'app_text_field.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.label = 'Senha',
    this.validator,
    this.errorText,
    this.onChanged,
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;

  /// Erro vindo da API; tem prioridade sobre o [validator].
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      hintText: '••••••••',
      obscureText: _obscured,
      enabled: widget.enabled,
      validator: widget.validator,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffix: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: TextButton(
          onPressed: () => setState(() => _obscured = !_obscured),
          child: Text(_obscured ? 'Mostrar' : 'Ocultar'),
        ),
      ),
    );
  }
}
