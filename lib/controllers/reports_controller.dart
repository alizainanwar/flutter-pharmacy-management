import 'package:get/get.dart';

import '../models/shop_report.dart';
import 'shop_controller.dart';
import 'transfer_controller.dart';

/// Per-shop reports: how much stock went to each shop, how
/// much they paid and how much is still pending, for today,
/// this month, this year — or one single day picked from the
/// calendar. The aggregation itself is the pure
/// [buildShopReports] helper; this controller only holds the
/// picked period/date and feeds it the live invoices and shops.
class ReportsController extends GetxController {
  final period = ReportPeriod.month.obs;

  /// The calendar day picked for [ReportPeriod.custom], or
  /// null when one of the preset periods is active.
  final selectedDate = Rxn<DateTime>();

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
}
