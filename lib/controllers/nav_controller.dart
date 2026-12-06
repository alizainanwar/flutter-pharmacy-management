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

  /// Back history: section indices visited before the current
  /// one. select() pushes the current index before switching;
  /// goBack() pops to it. The Android back button and the top
  /// bar back arrow use this instead of closing the app.
  final history = <int>[].obs;

  /// True when there is a previous section to go back to.
  bool get canGoBack => history.isNotEmpty;

  /// Go back to the previous section, if any. Returns true
  /// when a back step happened, false on the first section
  /// (Dashboard) where back may close the app as normal.
  bool goBack() {
    if (history.isEmpty) return false;
    _show(history.removeLast());
    return true;
  }

  void select(int index) {
    if (index >= 0 && index < labels.length) {
      if (index == selectedIndex.value) {
        // Same section again: no history entry, but still
        // refresh (e.g. re-tapping Shops re-fetches the list).
        _maybeReloadShops(index);
        return;
      }
      history.add(selectedIndex.value);
      // Keep the stack bounded; the oldest visit drops off.
      if (history.length > 20) history.removeAt(0);
      _show(index);
    }
  }

  /// Switch to [index] without touching the history.
  void _show(int index) {
    selectedIndex.value = index;
    _maybeReloadShops(index);
  }

  /// Shops and Transfers read the shop list — re-fetch it on
  /// every visit so a shop added after app start shows up
  /// instead of the stale list loaded once in onInit.
  void _maybeReloadShops(int index) {
    if (index == 5 || index == 7) {
      if (Get.isRegistered<ShopController>()) {
        Get.find<ShopController>().loadShops();
      }
    }
  }

  /// Whether the docked sidebar is shown on wide screens.
  /// The top bar toggle flips it; the content then takes the
  /// full width. Defaults to shown.
  final sidebarVisible = true.obs;

  void toggleSidebar() => sidebarVisible.value = !sidebarVisible.value;

  String get title => labels[selectedIndex.value];
}
