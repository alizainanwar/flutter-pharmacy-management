import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/supplier_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_panel.dart';
import '../widgets/summary_card.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// What was bought from one supplier: every stock-in from that
/// company, newest first, with the item, quantity, batch number,
/// date and total. Opened by tapping the supplier's row.
class SupplierDetailScreen extends StatelessWidget {
  final String supplierName;

  const SupplierDetailScreen({super.key, required this.supplierName});

  @override
  Widget build(BuildContext context) {
    final suppliers = Get.find<SupplierController>();
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          supplierName,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Obx(() {
        // Read every observable here first; the builders below
        // only get plain values (GetX gotcha).
        final products = inventory.products.toList();
        final names = {for (final p in products) p.id: p.name};
        final purchases = suppliers.purchasesFor(supplierName);
        var totalSpent = 0.0;
        var totalItems = 0;
        for (final m in purchases) {
          totalSpent += m.price * m.quantity;
          totalItems += m.quantity;
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SummaryCard(
                label: 'Total spent with $supplierName',
                amount: 'Rs ${totalSpent.toStringAsFixed(0)}',
                icon: Icons.business,
                accent: AppTheme.cardBlue,
              ),
              const SizedBox(height: 12),
              SummaryCard(
                label: 'Items bought',
                amount:
                    '$totalItems pcs • ${purchases.length} purchases',
                icon: Icons.inventory_2,
                accent: AppTheme.cardTeal,
              ),
              const SizedBox(height: 16),
              SectionPanel(
                title: 'Purchase history',
                icon: Icons.history,
                headerColor: AppTheme.cardBlue,
                emptyText: 'Nothing bought from this supplier yet.',
                children: purchases.map((m) {
                  final parts = <String>[
                    names[m.productId] ?? 'Medicine',
                    '${m.quantity} pcs',
                    _dateLabel(m.createdAt),
                  ];
                  if (m.batchNo.isNotEmpty) {
                    parts.add('Batch ${m.batchNo}');
                  }
                  return PanelRow(
                    label: parts.join(' • '),
                    amount: 'Rs ${(m.price * m.quantity).toStringAsFixed(0)}',
                    icon: Icons.add_circle_outline,
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }),
    );
  }
}
