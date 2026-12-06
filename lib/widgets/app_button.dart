import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool secondary;
  final IconData? icon;

  /// Fill the button with this gradient instead of the solid
  /// primary color (e.g. the auth screens' mint → cyan). The
  /// label turns [foregroundColor] on a gradient button.
  final List<Color>? gradientColors;

  /// Text/icon color override. Defaults to white (or primary on a
  /// secondary button).
  final Color? foregroundColor;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.secondary = false,
    this.icon,
    this.gradientColors,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isGradient =
        gradientColors != null && gradientColors!.length >= 2;
    final foreground =
        foregroundColor ??
        (secondary ? AppTheme.primary : Colors.white);

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isGradient
            ? Colors.transparent
            : (secondary ? Colors.white : AppTheme.primary),
        foregroundColor: foreground,
        side: secondary
            ? const BorderSide(color: AppTheme.primary)
            : null,
        elevation: isGradient ? 0 : (secondary ? 0 : 4),
        shadowColor: isGradient
            ? Colors.transparent
            : AppTheme.primary.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        // Tight side padding so the label still fits when the
        // button is narrow (e.g. three side-by-side on a phone).
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: isLoading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          : icon == null
          ? Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );

    if (!isGradient) {
      return SizedBox(width: double.infinity, height: 50, child: button);
    }

    // Gradient buttons paint the gradient on a container behind
    // the transparent button, with a soft glow in the first
    // gradient color.
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradientColors!),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          boxShadow: [
            BoxShadow(
              color: gradientColors!.first.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: button,
      ),
    );
  }
}
