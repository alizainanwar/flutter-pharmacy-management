import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';

/// Sell stock. The price field starts at the product's sell price
/// but the seller can raise or lower it — the adjusted price is
/// what gets recorded for this sale.
class SellScreen extends StatelessWidget {
  final Product product;

  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  late final TextEditingController _priceController;

  SellScreen({super.key, required this.product}) {
    _priceController = TextEditingController(
      text: product.sellPrice.toStringAsFixed(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sell • ${product.name}',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'Record a Sale',
          icon: Icons.point_of_sale,
          accent: AppTheme.cardBlue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Container(
              decoration: BoxDecoration(
                color: AppTheme.pastel(AppTheme.cardBlue),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'In stock: ${product.stockQuantity} ${product.unit}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Seller: ${auth.sellerName}',
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _quantityController,
              label: 'Quantity',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            PriceField(
              controller: _priceController,
              label: 'Sale price (you can change it)',
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _noteController,
              label: 'Note (optional)',
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Record Sale',
              icon: Icons.point_of_sale,
              onPressed: () async {
                final quantity =
                    int.tryParse(_quantityController.text.trim()) ?? 0;
                final price =
                    double.tryParse(_priceController.text.trim()) ?? 0;
                final onHand = inventory.onHandFor(product);
                if (quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a quantity above 0.'),
                    ),
                  );
                  return;
                }
                if (quantity > onHand) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Only $onHand in stock.',
                      ),
                    ),
                  );
                  return;
                }
                if (price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a price above 0.'),
                    ),
                  );
                  return;
                }
                final ok = await inventory.sellProduct(
                  product: product,
                  quantity: quantity,
                  price: price,
                  soldBy: auth.sellerName,
                  soldById: auth.user.value?.id,
                  note: _noteController.text,
                );
                if (!context.mounted) return;
                if (ok) {
                  Get.back();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not record sale. Try again.'),
                    ),
                  );
                }
              },
            ),
            ],
          ),
        ),
      ),
    );
  }
}
