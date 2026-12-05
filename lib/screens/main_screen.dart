import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/nav_controller.dart';
import '../widgets/app_shell.dart';
import 'add_product_screen.dart';
import 'home_screen.dart';
import 'products_screen.dart';
import 'purchases_screen.dart';
import 'reports_screen.dart';
import 'sales_screen.dart';
import 'shops_screen.dart';
import 'stock_screen.dart';

/// Main screen: the dark sidebar shell with a content switcher.
/// The sidebar picks the section; the content area shows it.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  Widget _content(int index) {
    switch (index) {
      case 1:
        return const ProductsScreen();
      case 2:
        return const StockScreen();
      case 3:
        return const SalesScreen();
      case 4:
        return const PurchasesScreen();
      case 5:
        return const ShopsScreen();
      case 6:
        return const ReportsScreen();
      case 0:
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return Obx(() {
      final index = nav.selectedIndex.value;
      final showAdd = index == 0 || index == 1;
      return AppShell(
        title: nav.title,
        actions: showAdd
            ? [
                AddNewButton(
                  onPressed: () => Get.to(() => AddProductScreen()),
                ),
              ]
            : null,
        child: _content(index),
      );
    });
  }
}
