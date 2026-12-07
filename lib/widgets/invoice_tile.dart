import 'package:flutter/material.dart';

import '../models/invoice.dart';
import '../theme/app_theme.dart';
import 'status_pill.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// One invoice row: number, shop, date and total. Tapping opens
/// the invoice detail.
class InvoiceTile extends StatelessWidget {
  final Invoice invoice;
  final String shopName;
  final VoidCallback? onTap;

  const InvoiceTile({
    super.key,
    required this.invoice,
    required this.shopName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.pastel(AppTheme.cardTeal),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: [AppTheme.softShadow],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardTeal,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoice.invoiceNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$shopName • ${_dateLabel(invoice.createdAt)}'
                      '${invoice.soldBy.isNotEmpty ? ' • ${invoice.soldBy}' : ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rs ${invoice.total.toStringAsFixed(0)}',
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusPill(paid: !invoice.isPendingPayment),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
