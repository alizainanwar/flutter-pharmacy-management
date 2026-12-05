import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Which main section the sidebar shows: Dashboard, Products,
/// Stock, Sales, Purchases, Shops or Reports.
class NavController extends GetxController {
  static const labels = [
    'Dashboard',
    'Products',
    'Stock',
    'Sales',
    'Purchases',
    'Shops',
    'Reports',
  ];

  static const icons = [
    Icons.dashboard,
    Icons.medication,
    Icons.inventory_2,
    Icons.point_of_sale,
    Icons.shopping_cart,
    Icons.store,
    Icons.bar_chart,
  ];

  final selectedIndex = 0.obs;

  String get title => labels[selectedIndex.value];

  void select(int index) {
    if (index >= 0 && index < labels.length) selectedIndex.value = index;
  }
}
