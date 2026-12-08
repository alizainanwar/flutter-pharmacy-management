import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/nav_controller.dart';
import '../widgets/app_shell.dart';
import 'add_product_screen.dart';
import 'add_shop_screen.dart';
import 'admin_approvals_screen.dart';
import 'home_screen.dart';
import 'invoices_screen.dart';
import 'products_screen.dart';
import 'purchase_order_screen.dart';
import 'purchases_screen.dart';
import 'reports_screen.dart';
import 'sales_screen.dart';
import 'shops_screen.dart';
import 'suppliers_screen.dart';
import 'transfer_screen.dart';

/// Main screen: the sidebar shell with a content switcher.
/// The sidebar picks the section; the content area shows it.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  Widget _content(int index, bool isAdmin, bool isStaff) {
    // Staff can never land on a restricted section — even if
    // the nav history or a stale link asks for one, they get
    // the dashboard instead.
    if (isStaff && NavController.staffRestrictedIndices.contains(index)) {
      return const HomeScreen();
    }
    switch (index) {
      case 1:
        return const ProductsScreen();
      case 2:
        return const SalesScreen();
      case 3:
        return const PurchasesScreen();
      case 4:
        return const ShopsScreen();
      case 5:
        return const ReportsScreen();
      case 6:
        return const TransferScreen();
      case 7:
        return const InvoicesScreen();
      case 8:
        // Approvals is admin-only; anyone else gets the dashboard.
        return isAdmin
            ? const AdminApprovalsScreen()
            : const HomeScreen();
      case 9:
        return const SuppliersScreen();
      case 10:
        return const PurchaseOrderScreen();
      case 0:
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      final index = nav.selectedIndex.value;
      final isAdmin = auth.isAdmin;
      final isStaff = auth.isStaff;
      final canGoBack = nav.canGoBack;
      // The top-bar Add button opens the add screen for the
      // section in view: a product on Dashboard/Medicines, a
      // shop on Shops. Other sections have their own add
      // entry points (or none). Staff never see it — they can
      // only view.
      final showAdd =
          !isStaff && (index == 0 || index == 1 || index == 4);
      // Android back: go to the previous section while there is
      // one; only on Dashboard (history empty) may the app close
      // as normal. Pushed sub-screens (Product Detail, Add
      // Product, ...) are separate routes above this one, so
      // their own back button / system back still pops them.
      return PopScope(
        canPop: !canGoBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) nav.goBack();
        },
        child: AppShell(
          title: nav.title,
          actions: showAdd
              ? [
                  AddNewButton(
                    label: index == 4 ? 'Add Shop' : 'Add New',
                    onPressed: () => Get.to(
                      () => index == 4
                          ? AddShopScreen()
                          : AddProductScreen(),
                    ),
                  ),
                ]
              : null,
          child: _content(index, isAdmin, isStaff),
        ),
      );
    });
  }
}
