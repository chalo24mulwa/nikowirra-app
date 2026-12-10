import 'package:flutter/material.dart';

/// A password input with the same show/hide eye-icon toggle as the
/// website's auth forms (the "Show password" button next to every
/// password field on wirra.co.ke).
class WirraPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final String? Function(String?)? validator;
  final bool enabled;

  const WirraPasswordField({
    super.key,
    required this.controller,
    this.labelText = 'Password',
    this.textInputAction,
    this.onFieldSubmitted,
    this.validator,
    this.enabled = true,
  });

  @override
  State<WirraPasswordField> createState() => _WirraPasswordFieldState();
}

class _WirraPasswordFieldState extends State<WirraPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _obscured,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.labelText,
        suffixIcon: IconButton(
          icon: Icon(_obscured ? Icons.visibility_off : Icons.visibility),
          tooltip: _obscured ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
    );
  }
}
