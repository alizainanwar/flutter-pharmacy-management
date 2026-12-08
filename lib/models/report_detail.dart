import 'shop_report.dart';
import 'stock_movement.dart';
import 'supplier_summary.dart';

/// Item-level detail for Reports: what actually went to a shop
/// and what was bought from each supplier, in the same period
/// as the per-shop summary rows. Pure helpers over the loaded
/// stock movements — no Supabase, so they are unit-testable.
/// A movement is dated by its created_at; dateless movements
/// fall outside every period (see [dateInReportPeriod]).
List<StockMovement> _newestFirst(List<StockMovement> list) {
  list.sort((a, b) {
    final da = a.createdAt;
    final db = b.createdAt;
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  });
  return list;
}

/// Items sent to one shop in [period]: the 'transfer' movements
/// with that shop in `destination` (the receiving shop), newest
/// first. Stock-ins ('in') and old 'out' sales have no
/// destination shop, so they never appear here.
List<StockMovement> sentItemsForShop({
  required List<StockMovement> movements,
  required String shopId,
  required ReportPeriod period,
  required DateTime now,
  DateTime? selectedDate,
}) {
  final list = movements
      .where(
        (m) =>
            m.type == 'transfer' &&
            m.shopId == shopId &&
            dateInReportPeriod(m.createdAt, period, now, selectedDate),
      )
      .toList();
  return _newestFirst(list);
}

/// What was purchased in [period], grouped by supplier: the
/// 'in' movements of the period, summed per company by the
/// same [buildSupplierSummaries] the Suppliers screen uses.
/// Movements with no supplier recorded belong to no company
/// and are left out, as there.
List<SupplierSummary> supplierPurchasesInPeriod({
  required List<StockMovement> movements,
  required ReportPeriod period,
  required DateTime now,
  DateTime? selectedDate,
}) {
  final inPeriod = movements
      .where(
        (m) =>
            m.type == 'in' &&
            dateInReportPeriod(m.createdAt, period, now, selectedDate),
      )
      .toList();
  return buildSupplierSummaries(inPeriod);
}

/// One supplier's items bought in [period], newest first.
List<StockMovement> purchasesForSupplier({
  required List<StockMovement> movements,
  required String supplier,
  required ReportPeriod period,
  required DateTime now,
  DateTime? selectedDate,
}) {
  final list = supplierPurchases(movements, supplier)
      .where(
        (m) => dateInReportPeriod(m.createdAt, period, now, selectedDate),
      )
      .toList();
  return _newestFirst(list);
}
