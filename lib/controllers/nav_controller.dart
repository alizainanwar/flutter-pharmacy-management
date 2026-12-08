import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_controller.dart';
import 'shop_controller.dart';

/// Which main section the sidebar shows: Dashboard, Medicines,
/// Sales, Purchases, Shops, Reports, Transfers, Invoices,
/// Approvals (admin only), Suppliers or Purchase Order.
/// Products and Stock used to be two screens, but they showed
/// the same list — now there is just one Medicines screen.
class NavController extends GetxController {
  static const labels = [
    'Dashboard',
    'Medicines',
    'Sales',
    'Purchases',
    'Shops',
    'Reports',
    'Transfers',
    'Invoices',
    'Approvals',
    'Suppliers',
    'Purchase Order',
  ];

  static const icons = [
    Icons.dashboard,
    Icons.medication,
    Icons.point_of_sale,
    Icons.shopping_cart,
    Icons.store,
    Icons.bar_chart,
    Icons.swap_horiz,
    Icons.receipt_long,
    Icons.how_to_reg,
    Icons.business,
    Icons.shopping_bag,
  ];

  /// Index of Approvals — only the admin ever sees it.
  static const approvalsIndex = 8;

  /// Sections a staff user may never open: Reports, Transfers,
  /// Invoices, Approvals and Purchase Order. Staff only view
  /// products and stock (Dashboard, Medicines, Sales history,
  /// Purchases, Shops list, Suppliers history). Manager and
  /// admin see everything except Approvals, which stays
  /// admin-only.
  static const staffRestrictedIndices = {5, 6, 7, 8, 10};

  /// True when the current user is staff and [index] is one of
  /// the sections staff may not open.
  bool isRestrictedForStaff(int index) =>
      AuthController.currentIsStaff &&
      staffRestrictedIndices.contains(index);

  /// True when the current user may open [index]: staff are
  /// blocked from their restricted set, and Approvals is
  /// admin-only (when an AuthController is registered — in
  /// tests without one, the screen itself falls back to the
  /// dashboard for non-admins).
  bool canOpen(int index) {
    if (index == approvalsIndex &&
        Get.isRegistered<AuthController>() &&
        !AuthController.currentIsAdmin) {
      return false;
    }
    return !isRestrictedForStaff(index);
  }

  final selectedIndex = 0.obs;

  /// Back history: section indices visited before the current
  /// one. select() pushes the current index before switching;
  /// goBack() pops to it. The Android back button and the top
  /// bar back arrow use this instead of closing the app.
  final history = <int>[].obs;

  /// True when there is a previous section to go back to.
  bool get canGoBack => history.isNotEmpty;

  /// Go back to the previous section, if any. Restricted
  /// sections are skipped on the way back, so a staff user
  /// can never land on one through history either. Returns
  /// true when a back step happened, false on the first
  /// section (Dashboard) where back may close the app.
  bool goBack() {
    while (history.isNotEmpty) {
      final previous = history.removeLast();
      if (canOpen(previous)) {
        _show(previous);
        return true;
      }
    }
    return false;
  }

  void select(int index) {
    if (index >= 0 && index < labels.length) {
      // A restricted section redirects to the Dashboard
      // instead of opening — even when asked programmatically.
      if (!canOpen(index)) index = 0;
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
    if (index == 4 || index == 6) {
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
