import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_panel.dart';
import '../widgets/summary_card.dart';

/// Today's sales: every stock-out movement recorded today,
/// with the product name, quantity, price and seller.
class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      final products = inventory.products.toList();
      final names = {for (final p in products) p.id: p.name};
      final today = inventory.todaysMovementsList
          .where((m) => m.type == 'out')
          .toList();
      final total = inventory.todaysSalesAmount;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SummaryCard(
            label: "Today's total sales",
            amount: 'Rs ${total.toStringAsFixed(0)}',
            icon: Icons.point_of_sale,
            accent: AppTheme.cardBlue,
          ),
          const SizedBox(height: 16),
          SectionPanel(
            title: "Today's Sales",
            icon: Icons.point_of_sale,
            headerColor: AppTheme.cardBlue,
            emptyText: 'No sales recorded today yet.',
            children: today
                .map(
                  (m) => PanelRow(
                    label:
                        '${names[m.productId] ?? 'Medicine'} • ${m.quantity} pcs'
                        '${m.soldBy.isNotEmpty ? ' • ${m.soldBy}' : ''}',
                    amount:
                        'Rs ${(m.price * m.quantity).toStringAsFixed(0)}',
                    icon: Icons.remove_circle_outline,
                  ),
                )
                .toList(),
          ),
        ],
      );
    });
  }
}
