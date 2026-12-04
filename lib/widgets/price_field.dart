import 'package:flutter/material.dart';

/// A labelled price input with an "Rs" prefix and a decimal keyboard.
class PriceField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;

  const PriceField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: 'Rs ',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
