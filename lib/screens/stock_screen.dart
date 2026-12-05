import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_tile.dart';
import 'product_detail_screen.dart';

/// Stock overview: every product ordered by stock on hand,
/// lowest first, so shortages are on top.
class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      final items = inventory.products.toList()
        ..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
      if (items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No stock yet',
            subtitle: 'Add a product first.',
            accent: AppTheme.cardTeal,
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final product = items[index];
          return ProductTile(
            product: product,
            onTap: () {
              inventory.loadMovements();
              Get.to(() => ProductDetailScreen(product: product));
            },
          );
        },
      );
    });
  }
}
