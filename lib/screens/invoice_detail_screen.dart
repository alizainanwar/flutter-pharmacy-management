import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../models/invoice.dart';
import '../theme/app_theme.dart';
import '../utils/web_print.dart';
import '../widgets/app_button.dart';
import '../widgets/form_card.dart';
import '../widgets/status_pill.dart';
import 'thermal_receipt_screen.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// The invoice for one store-to-shop transfer: number, date, the
/// shop that got the stock, every line (product, quantity, price
/// at transfer time, line total), the subtotal → discount (Rs)
/// → total breakdown, and the payment status (Paid / Pending).
/// The admin can mark a pending invoice Paid here; the thermal
/// receipt view gives the same invoice in a narrow 80mm-style
/// slip for small printers. Print opens the browser print
/// dialog (web).
class InvoiceDetailScreen extends StatelessWidget {
  final Invoice invoice;

  const InvoiceDetailScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    final inventory = Get.find<InventoryController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      // Read the live invoice from the controller (its payment
      // status changes after Mark Paid); fall back to the
      // invoice passed in when it is not in the list yet.
      final current = transfer.invoices.firstWhereOrNull(
            (i) => i.id == invoice.id,
          ) ??
          invoice;
      final shop = shops.shops
          .where((s) => s.id == current.shopId)
          .toList();
      final shopName = shop.isEmpty ? 'Shop' : shop.first.name;
      final shopDetails = shop.isEmpty
          ? ''
          : [
              if (shop.first.address.isNotEmpty) shop.first.address,
              if (shop.first.phone.isNotEmpty) shop.first.phone,
            ].join(' • ');
      final isAdmin = auth.isAdmin;
      return Scaffold(
        appBar: AppBar(
          title: Text(
            current.invoiceNumber,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FormCard(
            title: current.invoiceNumber,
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
                          _dateLabel(current.createdAt),
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        StatusPill(paid: !current.isPendingPayment),
                      ],
                    ),
                  ],
                ),
                if (current.soldBy.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Sent by ${current.soldBy}',
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ],
                const Divider(height: 28),
                FutureBuilder<List<InvoiceItem>>(
                  future: transfer.loadItems(current.id),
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
                        _moneyRow(
                          'Subtotal',
                          'Rs ${current.subtotal.toStringAsFixed(0)}',
                        ),
                        if (current.discountRs > 0) ...[
                          const SizedBox(height: 6),
                          _moneyRow(
                            'Discount',
                            '− Rs ${current.discountRs.toStringAsFixed(0)}',
                          ),
                        ],
                        const SizedBox(height: 6),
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
                              'Rs ${current.total.toStringAsFixed(0)}',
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
                const SizedBox(height: 20),
                if (current.isPendingPayment && isAdmin)
                  AppButton(
                    label: 'Mark Paid',
                    icon: Icons.check_circle,
                    onPressed: () async {
                      final ok = await transfer.markPaid(current.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Invoice marked Paid.'
                                : transfer.errorMessage.value ??
                                    'Could not mark the invoice paid.',
                          ),
                        ),
                      );
                    },
                  ),
                if (current.isPendingPayment && isAdmin)
                  const SizedBox(height: 12),
                AppButton(
                  label: 'Thermal receipt',
                  icon: Icons.receipt,
                  secondary: true,
                  onPressed: () => Get.to(
                    () => ThermalReceiptScreen(invoice: current),
                  ),
                ),
                if (kIsWeb) ...[
                  const SizedBox(height: 12),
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
    });
  }

  Widget _moneyRow(String label, String amount) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.muted, fontSize: 15),
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            color: AppTheme.ink,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
