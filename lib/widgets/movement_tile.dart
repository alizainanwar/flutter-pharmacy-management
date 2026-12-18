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
/// Teacher-style card: white with a very light tint, rounded
/// corners, and a colored icon in a colored rounded square.
/// When [onEdit] is given, a pencil shows under the date — the
/// detail screen passes it only for stock-in rows (and never
/// for staff), so old stock entries can be corrected.
class MovementTile extends StatelessWidget {
  final StockMovement movement;
  final VoidCallback? onEdit;

  const MovementTile({super.key, required this.movement, this.onEdit});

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
      if (movement.batchNo.isNotEmpty) 'Batch: ${movement.batchNo}',
      if (movement.packSize.isNotEmpty) 'Pack: ${movement.packSize}',
      if (movement.expiryDate != null)
        'Expiry: ${_dateLabel(movement.expiryDate)}',
      if (movement.note.isNotEmpty) movement.note,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.pastel(color),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label • Qty ${movement.quantity}',
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details.join('\n'),
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _dateLabel(movement.createdAt),
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 13,
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    tooltip: 'Edit stock entry',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
