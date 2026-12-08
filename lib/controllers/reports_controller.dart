import 'package:get/get.dart';

import '../models/report_detail.dart';
import '../models/shop_report.dart';
import '../models/stock_movement.dart';
import '../models/supplier_summary.dart';
import 'inventory_controller.dart';
import 'shop_controller.dart';
import 'transfer_controller.dart';

/// Per-shop reports: how much stock went to each shop, how
/// much they paid and how much is still pending, for today,
/// this month, this year — or one single day picked from the
/// calendar. The aggregation itself is the pure
/// [buildShopReports] helper; this controller only holds the
/// picked period/date and feeds it the live invoices and shops.
///
/// The same period also drives the item-level detail (see
/// [sentItemsFor], [purchaseSummaries], [purchasesFor]): what
/// actually went to a shop, and what was bought from each
/// supplier, in that period.
class ReportsController extends GetxController {
  final period = ReportPeriod.month.obs;

  /// The calendar day picked for [ReportPeriod.custom], or
  /// null when one of the preset periods is active.
  final selectedDate = Rxn<DateTime>();

  /// Which supplier row is expanded in the Purchases section
  /// of Reports (null when none is open).
  final expandedPurchaseSupplier = RxnString();

  /// Open one supplier's items, or close it when it is open.
  void togglePurchaseSupplier(String name) {
    expandedPurchaseSupplier.value =
        expandedPurchaseSupplier.value == name ? null : name;
  }

  /// Back to a preset period — the picked date is dropped.
  void selectPeriod(ReportPeriod value) {
    selectedDate.value = null;
    period.value = value;
  }

  /// Show one day's report: the date is stored at midnight
  /// (time of day never matters for a report) and the period
  /// switches to custom.
  void selectDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
    period.value = ReportPeriod.custom;
  }

  List<ShopReportRow> get rows {
    if (!Get.isRegistered<TransferController>() ||
        !Get.isRegistered<ShopController>()) {
      return [];
    }
    return buildShopReports(
      invoices: Get.find<TransferController>().invoices.toList(),
      shops: Get.find<ShopController>().shops.toList(),
      period: period.value,
      now: DateTime.now(),
      selectedDate: selectedDate.value,
    );
  }

  /// Items sent to one shop in the picked period, newest
  /// first — the 'transfer' movements to that shop.
  List<StockMovement> sentItemsFor(String shopId) {
    if (!Get.isRegistered<InventoryController>()) return [];
    return sentItemsForShop(
      movements: Get.find<InventoryController>().movements.toList(),
      shopId: shopId,
      period: period.value,
      now: DateTime.now(),
      selectedDate: selectedDate.value,
    );
  }

  /// What was purchased in the picked period, grouped by
  /// supplier — totals per company, most recent first.
  List<SupplierSummary> get purchaseSummaries {
    if (!Get.isRegistered<InventoryController>()) return [];
    return supplierPurchasesInPeriod(
      movements: Get.find<InventoryController>().movements.toList(),
      period: period.value,
      now: DateTime.now(),
      selectedDate: selectedDate.value,
    );
  }

  /// One supplier's items bought in the picked period, newest
  /// first — the expanded rows of the Purchases section.
  List<StockMovement> purchasesFor(String supplier) {
    if (!Get.isRegistered<InventoryController>()) return [];
    return purchasesForSupplier(
      movements: Get.find<InventoryController>().movements.toList(),
      supplier: supplier,
      period: period.value,
      now: DateTime.now(),
      selectedDate: selectedDate.value,
    );
  }
}
