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
import '../widgets/form_card.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// The invoice for one store-to-shop transfer: number, date, the
/// shop that got the stock, every line (product, quantity, price
/// at transfer time, line total), and the total. Print opens the
/// browser print dialog (web).
class InvoiceDetailScreen extends StatelessWidget {
  final Invoice invoice;

  const InvoiceDetailScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    final inventory = Get.find<InventoryController>();
    final shop = shops.shops
        .where((s) => s.id == invoice.shopId)
        .toList();
    final shopName = shop.isEmpty ? 'Shop' : shop.first.name;
    final shopDetails = shop.isEmpty
        ? ''
        : [
            if (shop.first.address.isNotEmpty) shop.first.address,
            if (shop.first.phone.isNotEmpty) shop.first.phone,
          ].join(' • ');
    return Scaffold(
      appBar: AppBar(
        title: Text(
          invoice.invoiceNumber,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: invoice.invoiceNumber,
          icon: Icons.receipt_long,
          accent: AppTheme.cardTeal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shop',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          shopName,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (shopDetails.isNotEmpty)
                          Text(
                            shopDetails,
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Date',
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _dateLabel(invoice.createdAt),
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (invoice.soldBy.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Sent by ${invoice.soldBy}',
                  style: const TextStyle(color: AppTheme.muted),
                ),
              ],
              const Divider(height: 28),
              FutureBuilder<List<InvoiceItem>>(
                future: transfer.loadItems(invoice.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const Text(
                      'No line items on this invoice.',
                      style: TextStyle(color: AppTheme.muted),
                    );
                  }
                  final names = {
                    for (final p in inventory.products.toList())
                      p.id: p.name,
                  };
                  return Column(
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  names[item.productId] ?? 'Medicine',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.ink,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${item.quantity} x Rs ${item.price.toStringAsFixed(0)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Rs ${(item.price * item.quantity).toStringAsFixed(0)}',
                                    maxLines: 1,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: AppTheme.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(
                                color: AppTheme.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            'Rs ${invoice.total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppTheme.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              if (kIsWeb) ...[
                const SizedBox(height: 20),
                AppButton(
                  label: 'Print invoice',
                  icon: Icons.print,
                  secondary: true,
                  onPressed: printInvoicePage,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
