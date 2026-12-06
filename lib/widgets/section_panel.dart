import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A Teacher-style panel with its OWN look, deliberately a
/// little different from the Quick Access / Overview cards
/// above it: the panel stays WHITE, but gets a thick colored
/// accent edge on the left (its accent color), a glowing
/// colored icon square, and a header with the purple accent
/// bar + bold black title. Rows are separated by thin
/// dividers; the key amount sits in a small colored pill.
/// All colors are FLAT solid — no gradients.
class SectionPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color headerColor;
  final List<Widget> children;
  final String? emptyText;

  const SectionPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.headerColor,
    required this.children,
    this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border(
          left: BorderSide(color: headerColor, width: 6),
        ),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: headerColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [AppTheme.glowShadow(headerColor)],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                emptyText ?? 'Nothing here yet.',
                style: const TextStyle(color: AppTheme.muted),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              child: Column(children: _separated(children)),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Thin dividers between panel rows, for cleaner separation.
List<Widget> _separated(List<Widget> items) {
  final out = <Widget>[];
  for (var i = 0; i < items.length; i++) {
    if (i > 0) out.add(const Divider(height: 1, color: AppTheme.border));
    out.add(items[i]);
  }
  return out;
}

/// One row inside a SectionPanel: a bold product name on the
/// left, the key amount on the right. When [amountColor] is
/// given (the panel's accent), the leading icon takes that
/// color and the amount sits in a small colored pill; otherwise
/// they stay muted/ink, as before.
class PanelRow extends StatelessWidget {
  final String label;
  final String amount;
  final IconData? icon;
  final Color? amountColor;

  const PanelRow({
    super.key,
    required this.label,
    required this.amount,
    this.icon,
    this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = amountColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: accent ?? AppTheme.muted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (accent != null)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.pastel(accent),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            )
          else
            Flexible(
              child: Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
