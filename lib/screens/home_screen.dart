import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_panel.dart';
import '../widgets/stat_card.dart';

/// Dashboard content shown inside the app shell:
/// colorful stat cards fed by the real inventory data, plus
/// Today's Sell / Today's Purchase / Low Stock panels.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final inventory = Get.find<InventoryController>();
    final nav = Get.find<NavController>();

    return Obx(() {
      // Read the observables first, then pass plain values down.
      final products = inventory.products.toList();
      final total = inventory.totalProducts;
      final lowCount = inventory.lowStockCount;
      final lowProducts = inventory.lowStockProducts;
      final todayMoves = inventory.todaysMovementsList;
      final todaySales = inventory.todaysSalesAmount;
      final monthSales = inventory.monthSalesAmount;
      final stockValue = inventory.stockValue;
      final name = auth.displayName.value;
      final role = auth.displayRole;
      final greeting = name == null || name.isEmpty
          ? 'Logged in as $role'
          : 'Hello, $name • $role';
      final names = {for (final p in products) p.id: p.name};
      final todayOut =
          todayMoves.where((m) => m.type == 'out').toList();
      final todayIn = todayMoves.where((m) => m.type == 'in').toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              // Phones get one full-width card per row so nothing is
              // cramped or cut off; tablets get 2, desktop gets 3.
              final width = constraints.maxWidth;
              final cols = width >= 900 ? 3 : width >= 560 ? 2 : 1;
              final aspect = cols == 1
                  ? 3.4
                  : cols == 2
                  ? 1.7
                  : 1.9;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: aspect,
                children: [
                  StatCard(
                    title: 'Medicines',
                    value: '$total',
                    icon: Icons.medication,
                    accent: AppTheme.cardGreen,
                    subtitle: 'Total products',
                    onTap: () => nav.select(1),
                    index: 0,
                  ),
                  StatCard(
                    title: "Today's Sales",
                    value: 'Rs ${todaySales.toStringAsFixed(0)}',
                    icon: Icons.point_of_sale,
                    accent: AppTheme.cardBlue,
                    subtitle: '${todayOut.length} sales today',
                    index: 1,
                  ),
                  StatCard(
                    title: 'Sales Of Month',
                    value: 'Rs ${monthSales.toStringAsFixed(0)}',
                    icon: Icons.bar_chart,
                    accent: AppTheme.cardLightGreen,
                    subtitle: 'This month',
                    index: 2,
                  ),
                  StatCard(
                    title: 'Stock Shortage',
                    value: '$lowCount',
                    icon: Icons.warning_amber_rounded,
                    accent: AppTheme.cardOrange,
                    subtitle: 'Low stock items',
                    onTap: () => nav.select(2),
                    index: 3,
                  ),
                  StatCard(
                    title: 'Stock Value',
                    value: 'Rs ${stockValue.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet,
                    accent: AppTheme.cardPurple,
                    subtitle: 'At cost price',
                    index: 4,
                  ),
                  StatCard(
                    title: "Today's Movements",
                    value: '${todayMoves.length}',
                    icon: Icons.swap_horiz,
                    accent: AppTheme.cardTeal,
                    subtitle: 'Stock in + out today',
                    index: 5,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              final sellPanel = SectionPanel(
                title: "Today's Sell",
                icon: Icons.point_of_sale,
                headerColor: AppTheme.cardBlue,
                emptyText: 'No sales today yet.',
                children: todayOut
                    .map(
                      (m) => PanelRow(
                        label: names[m.productId] ?? 'Medicine',
                        amount:
                            '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                        icon: Icons.remove_circle_outline,
                      ),
                    )
                    .toList(),
              );
              final buyPanel = SectionPanel(
                title: "Today's Purchase",
                icon: Icons.shopping_cart,
                headerColor: AppTheme.cardGreen,
                emptyText: 'No stock arrived today yet.',
                children: todayIn
                    .map(
                      (m) => PanelRow(
                        label: names[m.productId] ?? 'Medicine',
                        amount:
                            '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                        icon: Icons.add_circle_outline,
                      ),
                    )
                    .toList(),
              );
              if (!wide) {
                return Column(
                  children: [
                    sellPanel,
                    const SizedBox(height: 16),
                    buyPanel,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: sellPanel),
                  const SizedBox(width: 16),
                  Expanded(child: buyPanel),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SectionPanel(
            title: 'Low Stock Medicines',
            icon: Icons.warning_amber_rounded,
            headerColor: AppTheme.amber,
            emptyText: 'All medicines are stocked above their threshold.',
            children: lowProducts
                .map(
                  (p) => PanelRow(
                    label: p.name,
                    amount: '${p.stockQuantity} / ${p.minStock} ${p.unit}',
                    icon: Icons.medication,
                  ),
                )
                .toList(),
          ),
        ],
      );
    });
  }
}
