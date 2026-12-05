import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/movement_tile.dart';
import 'add_stock_screen.dart';
import 'sell_screen.dart';

/// Product details, stock on hand and its full stock history.
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Obx(() {
        // Read the observables first, then pass plain values down.
        final allProducts = inventory.products.toList();
        final allMovements = inventory.movements.toList();
        final current =
            allProducts.firstWhereOrNull((p) => p.id == product.id) ??
            product;
        final history = allMovements
            .where((m) => m.productId == product.id)
            .toList();
        final lastIn = history.firstWhereOrNull((m) => m.type == 'in');
        final supplier = current.supplier.isNotEmpty
            ? current.supplier
            : (lastIn?.supplier ?? '—');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppTheme.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _row('Category', current.category),
                      _row('Unit', current.unit),
                      _row(
                        'Cost price',
                        'Rs ${current.costPrice.toStringAsFixed(0)}',
                      ),
                      _row(
                        'Sell price',
                        'Rs ${current.sellPrice.toStringAsFixed(0)}',
                      ),
                      _row(
                        'In stock',
                        '${current.stockQuantity} ${current.unit}',
                        highlight: current.isLowStock,
                      ),
                      _row(
                        'Low-stock threshold',
                        '${current.minStock} ${current.unit}',
                      ),
                      _row('Supplier', supplier),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Add Stock',
                      icon: Icons.add_circle_outline,
                      onPressed: () =>
                          Get.to(() => AddStockScreen(product: current)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Sell',
                      icon: Icons.point_of_sale,
                      secondary: true,
                      onPressed: () =>
                          Get.to(() => SellScreen(product: current)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Stock History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: history.isEmpty
                  ? const Center(
                      child: Text(
                        'No movements yet.',
                        style: TextStyle(color: AppTheme.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        return MovementTile(movement: history[index]);
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.muted)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: highlight ? AppTheme.danger : AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
