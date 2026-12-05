import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../theme/app_theme.dart';

/// Shops that receive stock from the central store.
class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shops = Get.find<ShopController>();
    return Obx(() {
      final items = shops.shops.toList();
      final loading = shops.isLoading.value;
      if (loading && items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (items.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No shops added yet.',
              style: TextStyle(color: AppTheme.muted),
            ),
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final shop = items[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.tealSoft,
                child: Icon(Icons.store, color: AppTheme.teal),
              ),
              title: Text(
                shop.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  if (shop.address.isNotEmpty) shop.address,
                  if (shop.phone.isNotEmpty) shop.phone,
                ].join(' • '),
              ),
            ),
          );
        },
      );
    });
  }
}
