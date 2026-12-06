import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The owner's auth logo mark: a mint-green → cyan gradient
/// rounded tile with a dark icon and a soft green glow — the same
/// tile on login, signup and the pending screen.
class AuthLogoTile extends StatelessWidget {
  final IconData icon;
  final double iconSize;

  const AuthLogoTile({
    super.key,
    required this.icon,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.authGreen, AppTheme.authCyan],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.authGreen.withValues(alpha: 0.3),
            blurRadius: 25,
          ),
        ],
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: AppTheme.authInkOnGradient,
      ),
    );
  }
}
