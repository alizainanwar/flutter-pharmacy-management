import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/date_filter_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/invoice_tile.dart';
import '../widgets/search_field.dart';
import 'invoice_detail_screen.dart';

/// All transfer invoices, newest first: number, shop, date and
/// total. Tapping one opens the invoice to view or print.
/// A search field filters by shop name or invoice number, and
/// the calendar chip filters to one day's invoices — so the
/// owner can see what went to whom on that day.
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    return Obx(() {
      // Read the observables first, then pass plain values down.
      final all = transfer.invoices.toList();
      final items = transfer.filteredInvoices;
      final shopNames = {
        for (final s in shops.shops.toList()) s.id: s.name,
      };
      final loading = transfer.isLoading.value;
      final query = transfer.invoiceSearchQuery.value.trim();
      final pickedDate = transfer.invoiceDate.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            hint: 'Search by shop or invoice no...',
            onChanged: (value) =>
                transfer.invoiceSearchQuery.value = value,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              DateFilterChip(
                selectedDate: pickedDate,
                selected: pickedDate != null,
                onDatePicked: (date) =>
                    transfer.invoiceDate.value = date,
                onClear: () => transfer.clearInvoiceDate(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (loading && all.isEmpty)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (all.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No invoices yet',
                subtitle:
                    'Transfer stock to a shop and the invoice will show up here.',
                accent: AppTheme.cardTeal,
              ),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.search_off_outlined,
                title: 'No invoices found',
                subtitle: pickedDate != null
                    ? 'No invoices on ${formatDayLabel(pickedDate)}'
                        '${query.isEmpty ? '' : ' matching "$query"'}.'
                    : 'No invoice matches "$query". Try another word.',
                accent: AppTheme.cardTeal,
              ),
            )
          else
            ListView.builder(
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
            ),
        ],
      );
    });
  }
}
