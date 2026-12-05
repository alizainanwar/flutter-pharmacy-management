import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_tile.dart';
import 'edit_product_screen.dart';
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
          padding: EdgeInsets.all(16),
          child: EmptyState(
            icon: Icons.medication_outlined,
            title: 'No products yet',
            subtitle: 'Tap Add New to add your first product.',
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
              onEdit: () => Get.to(() => EditProductScreen(product: product)),
            );
          },
        ),
      );
    });
  }
}
