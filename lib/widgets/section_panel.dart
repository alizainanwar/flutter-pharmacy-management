import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A white panel with a solid colored header bar (title + icon),
/// like the "Today's sell" / "Today's Purchase" panels in the
/// reference dashboards. Body is a simple list of rows.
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: headerColor,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                emptyText ?? 'Nothing here yet.',
                style: const TextStyle(color: AppTheme.muted),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Column(children: children),
            ),
        ],
      ),
    );
  }
}

/// One simple row inside a SectionPanel: a label on the left,
/// an amount on the right.
class PanelRow extends StatelessWidget {
  final String label;
  final String amount;
  final IconData? icon;

  const PanelRow({
    super.key,
    required this.label,
    required this.amount,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppTheme.muted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
