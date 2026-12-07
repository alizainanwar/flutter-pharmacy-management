import 'package:get/get.dart';

import '../models/shop_report.dart';
import 'shop_controller.dart';
import 'transfer_controller.dart';

/// Per-shop reports: how much stock went to each shop, how
/// much they paid and how much is still pending, for today,
/// this month or this year. The aggregation itself is the pure
/// [buildShopReports] helper; this controller only holds the
/// picked period and feeds it the live invoices and shops.
class ReportsController extends GetxController {
  final period = ReportPeriod.month.obs;

  void selectPeriod(ReportPeriod value) => period.value = value;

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
    );
  }
}
