import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'shop_controller.dart';

/// Which main section the sidebar shows: Dashboard, Products,
/// Stock, Sales, Purchases, Shops, Reports, Transfers, Invoices
/// or Approvals (admin only).
class NavController extends GetxController {
  static const labels = [
    'Dashboard',
    'Products',
    'Stock',
    'Sales',
    'Purchases',
    'Shops',
    'Reports',
    'Transfers',
    'Invoices',
    'Approvals',
  ];

  static const icons = [
    Icons.dashboard,
    Icons.medication,
    Icons.inventory_2,
    Icons.point_of_sale,
    Icons.shopping_cart,
    Icons.store,
    Icons.bar_chart,
    Icons.swap_horiz,
    Icons.receipt_long,
    Icons.how_to_reg,
  ];

  /// Index of Approvals — only the admin ever sees it.
  static const approvalsIndex = 9;

  final selectedIndex = 0.obs;

  /// Whether the docked sidebar is shown on wide screens.
  /// The top bar toggle flips it; the content then takes the
  /// full width. Defaults to shown.
  final sidebarVisible = true.obs;

  void toggleSidebar() => sidebarVisible.value = !sidebarVisible.value;

  String get title => labels[selectedIndex.value];

  void select(int index) {
    if (index >= 0 && index < labels.length) {
      selectedIndex.value = index;
      // Shops and Transfers read the shop list — re-fetch it on
      // every visit so a shop added after app start shows up
      // instead of the stale list loaded once in onInit.
      if (index == 5 || index == 7) {
        if (Get.isRegistered<ShopController>()) {
          Get.find<ShopController>().loadShops();
        }
      }
    }
  }
}
