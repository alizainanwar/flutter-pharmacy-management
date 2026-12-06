import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The frosted dark glass card the owner's auth screens sit in:
/// dark teal at 0.72 opacity over a blur, large radius, a thin
/// white border and a soft mint glow. Fades + rises gently when
/// the screen opens.
class AuthGlassCard extends StatelessWidget {
  final Widget child;
  final double padding;

  const AuthGlassCard({
    super.key,
    required this.child,
    this.padding = 30,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: child,
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: AppTheme.authCard.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.17),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.authGreen.withValues(alpha: 0.12),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
