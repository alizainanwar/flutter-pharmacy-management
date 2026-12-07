import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/movement_tile.dart';
import 'add_stock_screen.dart';
import 'edit_product_screen.dart';
import 'edit_stock_screen.dart';

/// Product details, stock on hand and its full stock history,
/// in the Teacher-app style: a white card with an icon header
/// and divider-separated detail rows, then the history list.
/// The pencil in the AppBar opens the edit screen.
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      // Read the observables first, then pass plain values down.
      final allProducts = inventory.products.toList();
      final allMovements = inventory.movements.toList();
      final isStaff = auth.isStaff;
      final current =
          allProducts.firstWhereOrNull((p) => p.id == product.id) ?? product;
      final history = allMovements
          .where((m) => m.productId == product.id)
          .toList();
      final lastIn = history.firstWhereOrNull((m) => m.type == 'in');
      final supplier = current.supplier.isNotEmpty
          ? current.supplier
          : (lastIn?.supplier ?? '—');

      return Scaffold(
        appBar: AppBar(
          title: Text(
            current.name,
            overflow: TextOverflow.ellipsis,
          ),
          // Staff only view — no edit pencil for them.
          actions: isStaff
              ? null
              : [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit product',
                    onPressed: () =>
                        Get.to(() => EditProductScreen(product: current)),
                  ),
                ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  boxShadow: [AppTheme.softShadow],
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: const Icon(
                            Icons.medication,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                current.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                current.category.isEmpty
                                    ? current.unit
                                    : '${current.category} • ${current.unit}',
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppTheme.border),
                    const SizedBox(height: 6),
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
            // No open sell any more — the owner only transfers
            // stock to shops. Staff see no Add Stock button.
            if (!isStaff)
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
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Stock History',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: history.isEmpty
                  ? const Center(
                      child: Text(
                        'No movements yet.',
                        style: TextStyle(color: AppTheme.muted),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final movement = history[index];
                        // Only stock-in rows can be edited, and
                        // never by staff. Transfer/out rows feed
                        // invoices and sales totals, so their
                        // quantities must stay as recorded.
                        return MovementTile(
                          movement: movement,
                          onEdit: isStaff || movement.type != 'in'
                              ? null
                              : () => Get.to(
                                  () =>
                                      EditStockScreen(movement: movement),
                                ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.muted)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: highlight ? AppTheme.danger : AppTheme.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
