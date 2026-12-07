import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_tile.dart';
import '../widgets/search_field.dart';
import 'edit_product_screen.dart';
import 'product_detail_screen.dart';

/// Products list content shown inside the app shell.
/// The "Add New" button lives in the shell's top bar.
/// A search field at the top filters the list live by name
/// or category as the owner types.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      // Read the observables first, then pass plain values down.
      final isLoading = inventory.isLoading.value;
      final isStaff = auth.isStaff;
      final items = inventory.filteredProducts;
      final hasProducts = inventory.products.isNotEmpty;
      final query = inventory.searchQuery.value.trim();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            hint: 'Search medicines...',
            onChanged: (value) => inventory.searchQuery.value = value,
          ),
          const SizedBox(height: 16),
          if (isLoading && !hasProducts)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty && query.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.medication_outlined,
                title: 'No products yet',
                subtitle: 'Tap Add New to add your first product.',
              ),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.search_off_outlined,
                title: 'No products found',
                subtitle: 'No medicine matches "$query". Try another word.',
              ),
            )
          else
            RefreshIndicator(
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
                    // Staff only view — no edit pencil for them.
                    onEdit: isStaff
                        ? null
                        : () => Get.to(
                            () => EditProductScreen(product: product),
                          ),
                  );
                },
              ),
            ),
        ],
      );
    });
  }
}
