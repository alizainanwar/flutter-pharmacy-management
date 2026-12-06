import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';

/// Edit an existing shop's details. Prefilled with the shop's
/// current name, address and phone. Only those three fields
/// change — the shop's transfers and invoices are untouched.
class EditShopScreen extends StatelessWidget {
  final Shop shop;

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  EditShopScreen({super.key, required this.shop}) {
    _nameController.text = shop.name;
    _addressController.text = shop.address;
    _phoneController.text = shop.phone;
  }

  @override
  Widget build(BuildContext context) {
    final shops = Get.find<ShopController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Shop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: shop.name,
          icon: Icons.edit,
          accent: AppTheme.cardOrange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Shop name',
                hint: 'e.g. City Medical Store',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _addressController,
                label: 'Address (optional)',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _phoneController,
                label: 'Phone (optional)',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save Changes',
                icon: Icons.check,
                onPressed: () async {
                  final name = _nameController.text.trim();
                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter a shop name.')),
                    );
                    return;
                  }
                  final ok = await shops.updateShop(
                    shop,
                    name: name,
                    address: _addressController.text,
                    phone: _phoneController.text,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    Get.back();
                    Get.snackbar('Saved', 'Shop updated.');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update shop. Try again.'),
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
