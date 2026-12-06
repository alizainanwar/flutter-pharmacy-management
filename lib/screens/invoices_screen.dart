import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/invoice_tile.dart';
import 'invoice_detail_screen.dart';

/// All transfer invoices, newest first: number, shop, date and
/// total. Tapping one opens the invoice to view or print.
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    return Obx(() {
      final items = transfer.invoices.toList();
      final shopNames = {
        for (final s in shops.shops.toList()) s.id: s.name,
      };
      final loading = transfer.isLoading.value;
      if (loading && items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No invoices yet',
            subtitle:
                'Transfer stock to a shop and the invoice will show up here.',
            accent: AppTheme.cardTeal,
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final invoice = items[index];
          return InvoiceTile(
            invoice: invoice,
            shopName: shopNames[invoice.shopId] ?? 'Shop',
            onTap: () =>
                Get.to(() => InvoiceDetailScreen(invoice: invoice)),
          );
        },
      );
    });
  }
}
