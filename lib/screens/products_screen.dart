import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/product_tile.dart';
import 'product_detail_screen.dart';

/// Products list content shown inside the app shell.
/// The "Add New" button lives in the shell's top bar.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Obx(() {
      // Read the observables first, then pass plain values down.
      final isLoading = inventory.isLoading.value;
      final items = inventory.products.toList();
      if (isLoading && items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.medication_outlined,
                size: 64,
                color: AppTheme.muted,
              ),
              SizedBox(height: 12),
              Text(
                'No products yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Tap Add New to add your first product.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.muted),
              ),
            ],
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: inventory.refreshAll,
        child: ListView.builder(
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
        ),
      );
    });
  }
}
