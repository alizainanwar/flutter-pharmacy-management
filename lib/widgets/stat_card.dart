import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A calm pastel stat card, matching the Quick Access cards:
/// white card with a very light tint of its accent color, a
/// decorative translucent circle inside the background (like
/// the faint arcs in the Teacher reference), a colored icon
/// inside a colored rounded square with a soft glow, a bold
/// dark number, and grey label text. The accent color is
/// present but never loud — no full solid bright background.
/// Fades in and rises slightly on first load; cards are staggered
/// by [index] so they arrive one after another.
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? accent;
  final String? subtitle;
  final VoidCallback? onTap;
  final int index;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accent,
    this.subtitle,
    this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? const Color(0xFF22C55E);
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.pastel(color),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Stack(
        children: [
          // Decorative circles inside the card, like the faint
          // arcs in the Teacher reference: a large outline circle
          // and a small filled one, both partially off the
          // bottom-right edge, too subtle to cover any text.
          Positioned(
            right: -45,
            bottom: -55,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withValues(alpha: 0.14),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: -62,
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [AppTheme.glowShadow(color)],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final tappable = onTap == null
        ? card
        : Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              onTap: onTap,
              child: card,
            ),
          );
    // Gentle staggered entrance: fade in + rise 14px.
    // The animation builder reads only its own tween value, never
    // any observable, so it is safe inside an Obx.
    final delay = (index * 70).clamp(0, 350) / 650;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        );
      },
      child: tappable,
    );
  }
}
