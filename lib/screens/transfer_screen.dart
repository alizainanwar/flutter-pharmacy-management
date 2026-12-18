import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';
import '../widgets/shop_picker_field.dart';
import '../widgets/summary_card.dart';
import 'add_shop_screen.dart';
import 'invoice_detail_screen.dart';

/// Send stock from the central store to a shop. Pick the shop,
/// add one line per product (quantity + price — the price starts
/// at the sell price but can be changed), then create the transfer.
/// The invoice is generated from the transfer and opens right away.
class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key});

  Widget _lineCard(
    BuildContext context,
    TransferController transfer,
    TransferLineDraft line,
    String? pickedProductId,
    List products,
    bool canRemove,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppDropdown<String>(
                  value: pickedProductId,
                  label: 'Product',
                  hint: 'Pick a medicine',
                  items: products
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p.id as String,
                          child: Text(
                            '${p.name} • ${p.stockQuantity} in stock',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    line.productId.value = id;
                    dynamic product;
                    for (final p in products) {
                      if (p.id == id) product = p;
                    }
                    if (product != null) {
                      line.priceController.text =
                          product.sellPrice.toStringAsFixed(0);
                    }
                    transfer.bump();
                  },
                ),
              ),
              if (canRemove) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.danger,
                  ),
                  tooltip: 'Remove line',
                  onPressed: () {
                    final index = transfer.lines.indexOf(line);
                    transfer.removeLine(index);
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          // Quantity + price side by side only when there is room;
          // on a narrow phone they stack so the fields are never
          // squeezed into unreadable slivers.
          LayoutBuilder(
            builder: (context, constraints) {
              final quantityField = AppTextField(
                controller: line.quantityController,
                label: 'Quantity',
                keyboardType: TextInputType.number,
                onChanged: (_) => transfer.bump(),
              );
              final priceField = PriceField(
                controller: line.priceController,
                label: 'Price (each)',
                onChanged: (_) => transfer.bump(),
              );
              if (constraints.maxWidth < 380) {
                return Column(
                  children: [
                    quantityField,
                    const SizedBox(height: 12),
                    priceField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: quantityField),
                  const SizedBox(width: 12),
                  Expanded(child: priceField),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    final inventory = Get.find<InventoryController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      // Read every observable here first; the nested builders below
      // only get plain values (GetX gotcha).
      final shopList = shops.shops.toList();
      final productList = inventory.products.toList();
      final lineList = transfer.lines.toList();
      final pickedProducts =
          lineList.map((l) => l.productId.value).toList();
      final selectedShopId = transfer.selectedShopId.value;
      final formVersion = transfer.formVersion;
      final total = transfer.formTotal;
      final discount = transfer.discountAmount;
      final payable = transfer.discountedTotal;
      final error = transfer.errorMessage.value;
      final busy = transfer.isLoading.value;
      final shopsLoading = shops.isLoading.value;
      if (shopsLoading && shopList.isEmpty) {
        // Still fetching — don't flash the "No shops yet"
        // empty state for a list that simply hasn't arrived.
        return const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (shopList.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormCard(
                title: 'No shops yet',
                icon: Icons.store_outlined,
                accent: AppTheme.cardOrange,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Add a shop first — transfers send stock from the central store to a shop.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Add a shop',
                      icon: Icons.add,
                      onPressed: () => Get.to(() => AddShopScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'New Transfer',
          icon: Icons.swap_horiz,
          accent: AppTheme.cardTeal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Searchable shop picker: type to filter by name,
              // tap a shop to pick it. Sets selectedShopId
              // exactly as the old dropdown did.
              ShopPickerField(
                shops: shopList,
                selectedShopId: selectedShopId,
                onSelected: (id) => transfer.selectedShopId.value = id,
                formVersion: formVersion,
              ),
              const SizedBox(height: 16),
              const Text(
                'Products',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < lineList.length; i++)
                _lineCard(
                  context,
                  transfer,
                  lineList[i],
                  pickedProducts[i],
                  productList,
                  lineList.length > 1,
                ),
              AppButton(
                label: 'Add another product',
                icon: Icons.add,
                secondary: true,
                onPressed: () => transfer.addLine(),
              ),
              const SizedBox(height: 16),
              // Discount given to the shop, in rupees — a fixed
              // amount, never a percentage.
              PriceField(
                controller: transfer.discountController,
                label: 'Discount for the shop (Rs)',
                onChanged: (_) => transfer.bump(),
              ),
              const SizedBox(height: 16),
              SummaryCard(
                label: 'Subtotal',
                amount: 'Rs ${total.toStringAsFixed(0)}',
                icon: Icons.receipt_long,
                accent: AppTheme.cardTeal,
              ),
              if (discount > 0) ...[
                const SizedBox(height: 8),
                SummaryCard(
                  label: 'Discount',
                  amount: '− Rs ${discount.toStringAsFixed(0)}',
                  icon: Icons.money_off_outlined,
                  accent: AppTheme.cardOrange,
                ),
              ],
              const SizedBox(height: 8),
              SummaryCard(
                label: 'Total after discount',
                amount: 'Rs ${payable.toStringAsFixed(0)}',
                icon: Icons.attach_money,
                accent: AppTheme.cardGreen,
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ],
              const SizedBox(height: 16),
              AppButton(
                label: 'Create transfer & invoice',
                icon: Icons.swap_horiz,
                isLoading: busy,
                onPressed: () async {
                  Shop? shop;
                  for (final s in shopList) {
                    if (s.id == selectedShopId) shop = s;
                  }
                  if (shop == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pick a shop first.')),
                    );
                    return;
                  }
                  final invoice = await transfer.createTransfer(
                    shop: shop,
                    products: productList,
                    soldBy: auth.sellerName,
                    soldById: auth.user.value?.id,
                  );
                  if (!context.mounted) return;
                  if (invoice != null) {
                    Get.to(() => InvoiceDetailScreen(invoice: invoice));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          transfer.errorMessage.value ??
                              'Could not save the transfer.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}
