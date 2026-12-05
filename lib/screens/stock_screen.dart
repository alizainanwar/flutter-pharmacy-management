import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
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
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No stock yet. Add a product first.',
              style: TextStyle(color: AppTheme.muted),
            ),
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
