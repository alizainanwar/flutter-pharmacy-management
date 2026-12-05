import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A white Teacher-style panel: large rounded corners, soft
/// shadow, and a header with the icon in a colored rounded
/// square next to a bold black title. Body is a simple list
/// of rows separated by thin dividers.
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
                  decoration: BoxDecoration(
                    color: headerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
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
      padding: const EdgeInsets.symmetric(vertical: 9),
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
