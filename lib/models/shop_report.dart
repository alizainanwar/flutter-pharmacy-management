import 'invoice.dart';
import 'shop.dart';

/// Which slice of time a per-shop report covers.
enum ReportPeriod { day, month, year }

/// One shop's numbers for a period: how much stock (by value)
/// went to them, how much of that money they paid, and how
/// much is still pending. Pure data — no Supabase, so the
/// aggregation is unit-testable on its own.
class ShopReportRow {
  final String shopId;
  final String shopName;
  final double stockValue;
  final double paid;
  final double pending;

  const ShopReportRow({
    required this.shopId,
    required this.shopName,
    this.stockValue = 0,
    this.paid = 0,
    this.pending = 0,
  });
}

/// Build one row per shop that received stock in [period],
/// from the invoices (their totals and payment status).
/// Invoices without a date fall outside every period.
/// Rows come back biggest first.
List<ShopReportRow> buildShopReports({
  required List<Invoice> invoices,
  required List<Shop> shops,
  required ReportPeriod period,
  required DateTime now,
}) {
  bool inPeriod(DateTime? date) {
    if (date == null) return false;
    switch (period) {
      case ReportPeriod.day:
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      case ReportPeriod.month:
        return date.year == now.year && date.month == now.month;
      case ReportPeriod.year:
        return date.year == now.year;
    }
  }

  final names = {for (final s in shops) s.id: s.name};
  final totals = <String, double>{};
  final paidTotals = <String, double>{};
  final pendingTotals = <String, double>{};
  for (final invoice in invoices) {
    if (!inPeriod(invoice.createdAt)) continue;
    totals[invoice.shopId] =
        (totals[invoice.shopId] ?? 0) + invoice.total;
    if (invoice.isPendingPayment) {
      pendingTotals[invoice.shopId] =
          (pendingTotals[invoice.shopId] ?? 0) + invoice.total;
    } else {
      paidTotals[invoice.shopId] =
          (paidTotals[invoice.shopId] ?? 0) + invoice.total;
    }
  }
  final rows = totals.entries.map((entry) {
    return ShopReportRow(
      shopId: entry.key,
      shopName: names[entry.key] ?? 'Shop',
      stockValue: entry.value,
      paid: paidTotals[entry.key] ?? 0,
      pending: pendingTotals[entry.key] ?? 0,
    );
  }).toList();
  rows.sort((a, b) => b.stockValue.compareTo(a.stockValue));
  return rows;
}
