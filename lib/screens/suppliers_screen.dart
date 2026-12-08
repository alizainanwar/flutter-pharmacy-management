import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/supplier_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
import 'supplier_detail_screen.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// Companies the owner buys from, built from the stock-in
/// movements: every supplier with what was bought from it —
/// items, quantities, dates and totals. Tap a row to open its
/// full purchase history. A search field filters by name.
/// Read-only: suppliers are recorded on stock-in, never added
/// here.
class SuppliersScreen extends StatelessWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final suppliers = Get.find<SupplierController>();
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      // Read every observable here first; the builders below
      // only get plain values (GetX gotcha).
      final items = suppliers.filteredSuppliers;
      final hasSuppliers = suppliers.summaries.isNotEmpty;
      final loading = inventory.isLoading.value;
      final query = suppliers.searchQuery.value.trim();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            hint: 'Search suppliers...',
            onChanged: (value) => suppliers.searchQuery.value = value,
          ),
          const SizedBox(height: 16),
          if (loading && !hasSuppliers)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty && query.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.business_outlined,
                title: 'No suppliers yet',
                subtitle:
                    'Stock bought from a supplier will show here, with what was bought and what it cost.',
                accent: AppTheme.cardBlue,
              ),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.search_off_outlined,
                title: 'No suppliers found',
                subtitle: 'No supplier matches "$query". Try another word.',
                accent: AppTheme.cardBlue,
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final supplier = items[index];
                final last = supplier.lastPurchase;
                final details =
                    '${supplier.purchaseCount} purchases • '
                    '${supplier.totalQuantity} items'
                    '${last == null ? '' : ' • Last: ${_dateLabel(last)}'}';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.pastel(AppTheme.cardBlue),
                    borderRadius: BorderRadius.circular(
                      AppTheme.cardRadius,
                    ),
                    boxShadow: [AppTheme.softShadow],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(
                      AppTheme.cardRadius,
                    ),
                    onTap: () => Get.to(
                      () => SupplierDetailScreen(
                        supplierName: supplier.name,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.cardBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.business,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  supplier.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  details,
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
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Rs ${supplier.totalSpent.toStringAsFixed(0)}',
                                maxLines: 1,
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppTheme.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      );
    });
  }
}
