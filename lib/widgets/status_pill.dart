import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small pill showing an invoice's payment status: green
/// "Paid" when the shop's money has arrived, amber "Pending"
/// while it is still owed. Flat solid colors, no gradients.
class StatusPill extends StatelessWidget {
  final bool paid;

  const StatusPill({super.key, required this.paid});

  @override
  Widget build(BuildContext context) {
    final color = paid ? AppTheme.cardGreen : AppTheme.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.pastel(color),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paid ? Icons.check_circle : Icons.schedule,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            paid ? 'Paid' : 'Pending',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
