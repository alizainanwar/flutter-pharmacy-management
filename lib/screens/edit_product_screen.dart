import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../models/product.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';

/// Edit an existing product's details. Prefilled with the
/// product's current values. Stock is NOT edited here — stock
/// on hand comes from stock movements, not from this form.
class EditProductScreen extends StatelessWidget {
  final Product product;

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _unitController = TextEditingController();
  final _costController = TextEditingController();
  final _sellController = TextEditingController();
  final _minStockController = TextEditingController();
  final _supplierController = TextEditingController();

  EditProductScreen({super.key, required this.product}) {
    _nameController.text = product.name;
    _categoryController.text = product.category;
    _unitController.text = product.unit;
    _costController.text = _priceText(product.costPrice);
    _sellController.text = _priceText(product.sellPrice);
    _minStockController.text = product.minStock.toString();
    _supplierController.text = product.supplier;
  }

  /// Whole prices show without ".0" (100, not 100.0).
  static String _priceText(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: product.name,
          icon: Icons.edit,
          child: Column(
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Name',
                hint: 'e.g. Panadol',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _categoryController,
                label: 'Category',
                hint: 'e.g. Tablet',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _unitController,
                label: 'Unit',
                hint: 'e.g. strip, box, bottle',
              ),
              const SizedBox(height: 12),
              PriceField(controller: _costController, label: 'Cost price'),
              const SizedBox(height: 12),
              PriceField(controller: _sellController, label: 'Sell price'),
              const SizedBox(height: 12),
              AppTextField(
                controller: _minStockController,
                label: 'Low-stock threshold',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _supplierController,
                label: 'Supplier',
                hint: 'e.g. ABC Pharma',
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save Changes',
                icon: Icons.check,
                onPressed: () async {
                  final name = _nameController.text.trim();
                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter a product name.')),
                    );
                    return;
                  }
                  final costPrice =
                      double.tryParse(_costController.text.trim()) ?? 0;
                  final sellPrice =
                      double.tryParse(_sellController.text.trim()) ?? 0;
                  if (costPrice < 0 || sellPrice < 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Prices cannot be negative.'),
                      ),
                    );
                    return;
                  }
                  final ok = await inventory.updateProduct(
                    product,
                    name: name,
                    category: _categoryController.text,
                    unit: _unitController.text,
                    costPrice: costPrice,
                    sellPrice: sellPrice,
                    minStock:
                        int.tryParse(_minStockController.text.trim()) ?? 0,
                    supplier: _supplierController.text,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    Get.back();
                    Get.snackbar('Saved', 'Product updated.');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update product. Try again.'),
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
