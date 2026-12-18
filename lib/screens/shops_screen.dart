import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/shop_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
import 'add_shop_screen.dart';
import 'edit_shop_screen.dart';

/// Shops that receive stock from the central store, as
/// Teacher-style cards: white with a very light pastel tint,
/// a colored icon in a colored rounded square, a bold name,
/// and grey address/phone details.
/// A search field at the top filters the list live by name
/// or address as the owner types.
class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shops = Get.find<ShopController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      final items = shops.filteredShops;
      final hasShops = shops.shops.isNotEmpty;
      final loading = shops.isLoading.value;
      final query = shops.searchQuery.value.trim();
      // Staff only view shops — no add or edit entry points.
      final isStaff = auth.isStaff;
      final addShopButton = AppButton(
        label: 'Add a shop',
        icon: Icons.add,
        onPressed: () => Get.to(() => AddShopScreen()),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            hint: 'Search shops...',
            onChanged: (value) => shops.searchQuery.value = value,
          ),
          const SizedBox(height: 16),
          if (loading && !hasShops)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty && query.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const EmptyState(
                    icon: Icons.store_outlined,
                    title: 'No shops yet',
                    subtitle: 'Add a shop to send it stock from the store.',
                    accent: AppTheme.cardOrange,
                  ),
                  const SizedBox(height: 16),
                  if (!isStaff) addShopButton,
                ],
              ),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No shops found',
                    subtitle: 'No shop matches "$query". Try another word.',
                    accent: AppTheme.cardOrange,
                  ),
                  const SizedBox(height: 16),
                  if (!isStaff) addShopButton,
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isStaff) addShopButton,
                if (!isStaff) const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final shop = items[index];
                    final details = [
                      if (shop.address.isNotEmpty) shop.address,
                      if (shop.phone.isNotEmpty) shop.phone,
                    ].join(' • ');
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.pastel(AppTheme.cardOrange),
                        borderRadius:
                            BorderRadius.circular(AppTheme.cardRadius),
                        boxShadow: [AppTheme.softShadow],
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.cardOrange,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.store,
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
                                  shop.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                if (details.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    details,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Staff only view — no edit pencil for them.
                          if (!isStaff)
                            IconButton(
                              onPressed: () => Get.to(
                                () => EditShopScreen(shop: shop),
                              ),
                              tooltip: 'Edit shop',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppTheme.primary,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
        ],
      );
    });
  }
}
