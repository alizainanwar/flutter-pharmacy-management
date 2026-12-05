import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';

/// Add a new medicine to the store.
class AddProductScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _unitController = TextEditingController(text: 'pcs');
  final _costController = TextEditingController();
  final _sellController = TextEditingController();
  final _minStockController = TextEditingController();
  final _supplierController = TextEditingController();
  final _openingStockController = TextEditingController();

  AddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'New Medicine',
          icon: Icons.medication,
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
            const SizedBox(height: 12),
            AppTextField(
              controller: _openingStockController,
              label: 'Opening stock (optional)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Save Product',
              icon: Icons.check,
              onPressed: () async {
                final name = _nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a product name.'),
                    ),
                  );
                  return;
                }
                final ok = await inventory.addProduct(
                  name: name,
                  category: _categoryController.text,
                  unit: _unitController.text,
                  costPrice:
                      double.tryParse(_costController.text.trim()) ?? 0,
                  sellPrice:
                      double.tryParse(_sellController.text.trim()) ?? 0,
                  minStock:
                      int.tryParse(_minStockController.text.trim()) ?? 0,
                  supplier: _supplierController.text,
                  openingStock:
                      int.tryParse(_openingStockController.text.trim()) ?? 0,
                );
                if (!context.mounted) return;
                if (ok) {
                  Get.back();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not add product. Try again.'),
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
