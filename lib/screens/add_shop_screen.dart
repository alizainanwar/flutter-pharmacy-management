import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';

/// Add a shop that receives stock from the central store.
class AddShopScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  AddShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shops = Get.find<ShopController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Add Shop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'New Shop',
          icon: Icons.store,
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
                label: 'Add Shop',
                icon: Icons.add,
                onPressed: () async {
                  if (_nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a shop name.'),
                      ),
                    );
                    return;
                  }
                  final ok = await shops.addShop(
                    name: _nameController.text,
                    address: _addressController.text,
                    phone: _phoneController.text,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    Get.back();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not add shop. Try again.'),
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
