import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Obx(() {
        if (inventory.isLoading.value && inventory.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (inventory.products.isEmpty) {
          return const Center(
            child: Padding(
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
                    'Products added in Supabase will show up here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: inventory.loadProducts,
          child: ListView.builder(
            itemCount: inventory.products.length,
            itemBuilder: (context, index) {
              return ProductTile(product: inventory.products[index]);
            },
          ),
        );
      }),
    );
  }
}
