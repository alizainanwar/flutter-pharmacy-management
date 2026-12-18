import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../models/invoice.dart';
import '../theme/app_theme.dart';
import '../utils/web_print.dart';
import '../widgets/app_button.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// The same invoice as a narrow thermal-printer slip
/// (80mm-style, ~300px wide, like a utility-store receipt):
/// shop, invoice number, date, each line, subtotal →
/// discount → total, and the payment status. On web the
/// Print button opens the browser print dialog, where the
/// slip can be printed on a thermal printer or saved as PDF.
class ThermalReceiptScreen extends StatelessWidget {
  final Invoice invoice;

  const ThermalReceiptScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    final inventory = Get.find<InventoryController>();
    final shop = shops.shops
        .where((s) => s.id == invoice.shopId)
        .toList();
    final shopName = shop.isEmpty ? 'Shop' : shop.first.name;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thermal Receipt'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            width: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [AppTheme.softShadow],
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pharmacy Manager',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shopName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const _DashedLine(),
                const SizedBox(height: 8),
                _receiptRow('Invoice', invoice.invoiceNumber),
                _receiptRow('Date', _dateLabel(invoice.createdAt)),
                if (invoice.soldBy.isNotEmpty)
                  _receiptRow('Sent by', invoice.soldBy),
                const SizedBox(height: 8),
                const _DashedLine(),
                const SizedBox(height: 8),
                FutureBuilder<List<InvoiceItem>>(
                  future: transfer.loadItems(invoice.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return const Text(
                        'No line items on this invoice.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: AppTheme.muted,
                        ),
                      );
                    }
                    final names = {
                      for (final p in inventory.products.toList())
                        p.id: p.name,
                    };
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in items) ...[
                          Text(
                            names[item.productId] ?? 'Medicine',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.ink,
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity} x Rs ${item.price.toStringAsFixed(0)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 13,
                                    color: AppTheme.muted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Rs ${(item.price * item.quantity).toStringAsFixed(0)}',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                const _DashedLine(),
                const SizedBox(height: 8),
                _receiptRow(
                  'Subtotal',
                  'Rs ${invoice.subtotal.toStringAsFixed(0)}',
                ),
                if (invoice.discountRs > 0)
                  _receiptRow(
                    'Discount',
                    '− Rs ${invoice.discountRs.toStringAsFixed(0)}',
                  ),
                _receiptRow(
                  'Total',
                  'Rs ${invoice.total.toStringAsFixed(0)}',
                  bold: true,
                ),
                const SizedBox(height: 8),
                const _DashedLine(),
                const SizedBox(height: 8),
                Text(
                  invoice.isPendingPayment
                      ? 'PAYMENT: PENDING'
                      : 'PAYMENT: PAID',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Thank you!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppTheme.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: kIsWeb
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton(
                label: 'Print / Save as PDF',
                icon: Icons.print,
                onPressed: printInvoicePage,
              ),
            )
          : null,
    );
  }

  Widget _receiptRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
                color: AppTheme.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
                  color: AppTheme.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A dashed divider, like the tear lines on a printed slip.
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return const Text(
      '- - - - - - - - - - - - - - - - - - - - - - - - - - - -',
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: 12,
        color: AppTheme.muted,
      ),
    );
  }
}
