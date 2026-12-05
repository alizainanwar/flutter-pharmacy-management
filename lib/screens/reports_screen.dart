import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_panel.dart';

/// Simple reports: the key numbers from the real inventory data.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      final total = inventory.totalProducts;
      final low = inventory.lowStockCount;
      final todaySales = inventory.todaysSalesAmount;
      final monthSales = inventory.monthSalesAmount;
      final stockValue = inventory.stockValue;
      final todayMoves = inventory.todaysMovements;
      return Column(
        children: [
          SectionPanel(
            title: 'Stock Report',
            icon: Icons.bar_chart,
            headerColor: AppTheme.cardPurple,
            children: [
              PanelRow(
                label: 'Total medicines',
                amount: '$total',
                icon: Icons.medication,
              ),
              PanelRow(
                label: 'Low stock items',
                amount: '$low',
                icon: Icons.warning_amber_rounded,
              ),
              PanelRow(
                label: 'Stock value (cost)',
                amount: 'Rs ${stockValue.toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionPanel(
            title: 'Sales Report',
            icon: Icons.point_of_sale,
            headerColor: AppTheme.cardBlue,
            children: [
              PanelRow(
                label: "Today's sales",
                amount: 'Rs ${todaySales.toStringAsFixed(0)}',
                icon: Icons.attach_money,
              ),
              PanelRow(
                label: 'Sales this month',
                amount: 'Rs ${monthSales.toStringAsFixed(0)}',
                icon: Icons.bar_chart,
              ),
              PanelRow(
                label: "Today's movements",
                amount: '$todayMoves',
                icon: Icons.swap_horiz,
              ),
            ],
          ),
        ],
      );
    });
  }
}
