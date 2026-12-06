import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A soft Teacher-style text field: light lavender fill, large
/// rounded corners, a soft border, and a purple border on focus.
/// With [dark] true it fits the owner's dark auth screens: a
/// translucent white fill, white text and a mint-green focus ring.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final bool dark;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.icon,
    this.onChanged,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(
        color: dark ? Colors.white : AppTheme.ink,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          color: dark
              ? Colors.white.withValues(alpha: 0.6)
              : AppTheme.muted,
        ),
        hintStyle: TextStyle(
          color: dark
              ? Colors.white.withValues(alpha: 0.4)
              : AppTheme.muted,
        ),
        prefixIcon: icon == null
            ? null
            : Icon(
                icon,
                color: dark
                    ? Colors.white.withValues(alpha: 0.7)
                    : AppTheme.muted,
              ),
        filled: true,
        fillColor: dark
            ? Colors.white.withValues(alpha: 0.06)
            : AppTheme.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(
            color: dark
                ? Colors.white.withValues(alpha: 0.15)
                : AppTheme.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(
            color: dark
                ? Colors.white.withValues(alpha: 0.15)
                : AppTheme.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(
            color: dark ? AppTheme.authGreen : AppTheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
