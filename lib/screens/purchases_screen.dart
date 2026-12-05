import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_panel.dart';

/// Today's purchases: every stock-in movement recorded today,
/// with the product name, quantity, cost and supplier.
class PurchasesScreen extends StatelessWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      final products = inventory.products.toList();
      final names = {for (final p in products) p.id: p.name};
      final today = inventory.todaysMovementsList
          .where((m) => m.type == 'in')
          .toList();
      var total = 0.0;
      for (final m in today) {
        total += m.price * m.quantity;
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's total: Rs ${total.toStringAsFixed(0)}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 14),
          SectionPanel(
            title: "Today's Purchases",
            icon: Icons.shopping_cart,
            headerColor: AppTheme.cardGreen,
            emptyText: 'No stock arrived today yet.',
            children: today
                .map(
                  (m) => PanelRow(
                    label:
                        '${names[m.productId] ?? 'Medicine'} • ${m.quantity} pcs'
                        '${m.supplier.isNotEmpty ? ' • ${m.supplier}' : ''}',
                    amount:
                        'Rs ${(m.price * m.quantity).toStringAsFixed(0)}',
                    icon: Icons.add_circle_outline,
                  ),
                )
                .toList(),
          ),
        ],
      );
    });
  }
}
