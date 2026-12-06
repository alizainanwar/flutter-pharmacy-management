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
/// With [compact] the card is smaller all over — tighter padding,
/// smaller icon square and number — for the compact Overview row
/// that sits just below the Welcome Back hero card.
/// A compact card is ALWAYS exactly [compactHeight] tall and its
/// title, value and subtitle each sit in a fixed-height slot, so
/// every card in the row is the same size no matter how its text
/// wraps: long titles ellipsize inside the title slot instead of
/// making the card taller.
class StatCard extends StatelessWidget {
  /// Fixed height of every compact card.
  static const double compactHeight = 100;

  final String title;
  final String value;
  final IconData icon;
  final Color? accent;
  final String? subtitle;
  final VoidCallback? onTap;
  final int index;
  final bool compact;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accent,
    this.subtitle,
    this.onTap,
    this.index = 0,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? const Color(0xFF22C55E);
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.pastel(color),
        borderRadius: BorderRadius.circular(
          compact ? 16 : AppTheme.cardRadius,
        ),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Stack(
        children: [
          // Decorative circles inside the card, like the faint
          // arcs in the Teacher reference: a large outline circle
          // and a small filled one, both partially off the
          // bottom-right edge, too subtle to cover any text.
          Positioned(
            right: compact ? -35 : -45,
            bottom: compact ? -45 : -55,
            child: Container(
              width: compact ? 90 : 130,
              height: compact ? 90 : 130,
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
            right: compact ? 12 : 18,
            bottom: compact ? -48 : -62,
            child: Container(
              width: compact ? 52 : 74,
              height: compact ? 52 : 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 10 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed 32 px slot: the icon square is 32 tall and
                // the title gets at most 2 lines (~31 px), so a
                // one-line title and a two-line title take the
                // same space in every card.
                SizedBox(
                  height: compact ? 32 : null,
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(
                            compact ? 10 : 14,
                          ),
                          boxShadow: [AppTheme.glowShadow(color)],
                        ),
                        padding: EdgeInsets.all(compact ? 7 : 10),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: compact ? 18 : 24,
                        ),
                      ),
                      SizedBox(width: compact ? 8 : 10),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: compact ? 13 : 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 8 : 12),
                // Fixed 24 px slot for the value line, so the
                // value sits at the same height in every card.
                SizedBox(
                  height: compact ? 24 : null,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: compact ? 20 : 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                // The subtitle slot is always rendered in compact
                // mode (empty when there is no subtitle) so the
                // card height never depends on the subtitle.
                if (subtitle != null || compact) ...[
                  const SizedBox(height: 2),
                  SizedBox(
                    height: compact ? 14 : null,
                    child: Text(
                      subtitle ?? '',
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontSize: compact ? 11 : 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    // Compact cards are a fixed height, so every card in the
    // Overview row is exactly the same size: 10 + 32 + 8 + 24
    // + 2 + 14 + 10 = 100 px of padding + title + value +
    // subtitle, never more, never less.
    final sizedCard = compact
        ? SizedBox(height: compactHeight, child: card)
        : card;
    final tappable = onTap == null
        ? sizedCard
        : Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              onTap: onTap,
              child: sizedCard,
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
