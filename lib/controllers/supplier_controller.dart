import 'package:get/get.dart';

import '../models/stock_movement.dart';
import '../models/supplier_summary.dart';
import 'inventory_controller.dart';

/// Suppliers, built live from the stock-in movements: every
/// company the owner has bought from, with what was bought
/// from each. Read-only — suppliers are recorded on stock-in,
/// never invented here.
class SupplierController extends GetxController {
  final _inventory = Get.find<InventoryController>();

  /// Live search text from the Suppliers screen.
  final searchQuery = ''.obs;

  /// Every supplier, summed up from the loaded movements.
  List<SupplierSummary> get summaries =>
      buildSupplierSummaries(_inventory.movements.toList());

  /// Suppliers matching the search (name, case-insensitive).
  List<SupplierSummary> get filteredSuppliers =>
      filterSuppliers(summaries, searchQuery.value);

  /// Purchase history of one supplier, newest first.
  List<StockMovement> purchasesFor(String supplier) =>
      supplierPurchases(_inventory.movements.toList(), supplier);
}
