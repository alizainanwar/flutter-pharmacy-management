import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';

String _todayLabel() {
  final now = DateTime.now();
  final day = now.day.toString().padLeft(2, '0');
  final month = now.month.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

/// Record new stock arriving from a supplier.
class AddStockScreen extends StatelessWidget {
  final Product product;

  final _quantityController = TextEditingController();
  final _supplierController = TextEditingController();
  final _noteController = TextEditingController();
  late final TextEditingController _costController;
  late final TextEditingController _dateController;

  AddStockScreen({super.key, required this.product}) {
    _costController = TextEditingController(
      text: product.costPrice.toStringAsFixed(0),
    );
    _dateController = TextEditingController(text: _todayLabel());
  }

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Stock • ${product.name}',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'New Stock Arrival',
          icon: Icons.inventory_2,
          accent: AppTheme.cardTeal,
          child: Column(
            children: [
            AppTextField(
              controller: _quantityController,
              label: 'Quantity',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _supplierController,
              label: 'Supplier name',
              hint: 'e.g. ABC Pharma',
            ),
            const SizedBox(height: 12),
            PriceField(controller: _costController, label: 'Cost per unit'),
            const SizedBox(height: 12),
            AppTextField(
              controller: _dateController,
              label: 'Date',
              hint: 'YYYY-MM-DD',
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _noteController,
              label: 'Note (optional)',
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Save Stock',
              icon: Icons.check,
              onPressed: () async {
                final quantity =
                    int.tryParse(_quantityController.text.trim()) ?? 0;
                if (quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a quantity above 0.'),
                    ),
                  );
                  return;
                }
                final date =
                    DateTime.tryParse(_dateController.text.trim());
                final ok = await inventory.addStockIn(
                  productId: product.id,
                  quantity: quantity,
                  cost: double.tryParse(_costController.text.trim()) ?? 0,
                  supplier: _supplierController.text,
                  date: date,
                  note: _noteController.text,
                );
                if (!context.mounted) return;
                if (ok) {
                  Get.back();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not add stock. Try again.'),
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
