import 'package:flutter/material.dart';

import '../models/stock_movement.dart';
import '../theme/app_theme.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// One row of a product's stock history: stock-in, sale or transfer.
class MovementTile extends StatelessWidget {
  final StockMovement movement;

  const MovementTile({super.key, required this.movement});

  @override
  Widget build(BuildContext context) {
    final isIn = movement.type == 'in';
    final isTransfer = movement.type == 'transfer';
    final label = isIn
        ? 'Stock in'
        : isTransfer
        ? 'Transfer'
        : 'Sale';
    final icon = isIn
        ? Icons.add_circle_outline
        : isTransfer
        ? Icons.swap_horiz
        : Icons.remove_circle_outline;
    final color = isIn ? AppTheme.cardGreen : AppTheme.cardOrange;

    final details = <String>[
      'Rs ${movement.price.toStringAsFixed(0)} each',
      if (movement.supplier.isNotEmpty) 'Supplier: ${movement.supplier}',
      if (movement.soldBy.isNotEmpty) 'Sold by ${movement.soldBy}',
      if (movement.note.isNotEmpty) movement.note,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          '$label • Qty ${movement.quantity}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(details.join('\n')),
        trailing: Text(
          _dateLabel(movement.createdAt),
          style: const TextStyle(color: AppTheme.muted),
        ),
      ),
    );
  }
}
