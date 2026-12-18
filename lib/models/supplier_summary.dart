import 'stock_movement.dart';

/// One company the owner buys from, summed up from the stock-in
/// movements that carry its name in `source`. There is no
/// suppliers table — the companies are exactly the names recorded
/// on Add Stock / purchase-order stock-ins, so nothing is invented.
/// Movements with no supplier recorded are left out: they belong
/// to no company.
class SupplierSummary {
  final String name;

  /// How many separate stock-in entries came from this supplier.
  final int purchaseCount;

  /// Total units bought from this supplier.
  final int totalQuantity;

  /// Total amount paid to this supplier (price x quantity).
  final double totalSpent;

  /// Date of the most recent purchase from this supplier.
  final DateTime? lastPurchase;

  /// Ids of the distinct products bought from this supplier.
  final List<String> productIds;

  const SupplierSummary({
    required this.name,
    required this.purchaseCount,
    required this.totalQuantity,
    required this.totalSpent,
    required this.lastPurchase,
    required this.productIds,
  });
}

/// Group every stock-in movement by supplier name, most recently
/// bought-from first.
List<SupplierSummary> buildSupplierSummaries(
  List<StockMovement> movements,
) {
  final bySupplier = <String, List<StockMovement>>{};
  for (final m in movements) {
    if (m.type != 'in') continue;
    final name = m.supplier.trim();
    if (name.isEmpty) continue;
    bySupplier.putIfAbsent(name, () => []).add(m);
  }
  final summaries = <SupplierSummary>[];
  for (final entry in bySupplier.entries) {
    final list = entry.value;
    var quantity = 0;
    var spent = 0.0;
    DateTime? last;
    final productIds = <String>{};
    for (final m in list) {
      quantity += m.quantity;
      spent += m.price * m.quantity;
      productIds.add(m.productId);
      final d = m.createdAt;
      if (d != null && (last == null || d.isAfter(last))) last = d;
    }
    summaries.add(
      SupplierSummary(
        name: entry.key,
        purchaseCount: list.length,
        totalQuantity: quantity,
        totalSpent: spent,
        lastPurchase: last,
        productIds: productIds.toList(),
      ),
    );
  }
  summaries.sort((a, b) {
    final la = a.lastPurchase;
    final lb = b.lastPurchase;
    if (la == null && lb == null) return a.name.compareTo(b.name);
    if (la == null) return 1;
    if (lb == null) return -1;
    final byDate = lb.compareTo(la);
    return byDate != 0 ? byDate : a.name.compareTo(b.name);
  });
  return summaries;
}

/// Purchase history of one supplier: its stock-in movements,
/// newest first.
List<StockMovement> supplierPurchases(
  List<StockMovement> movements,
  String supplier,
) {
  final name = supplier.trim().toLowerCase();
  final list = movements
      .where(
        (m) =>
            m.type == 'in' && m.supplier.trim().toLowerCase() == name,
      )
      .toList();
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

/// Suppliers matching the search (name, case-insensitive);
/// everything when the query is empty.
List<SupplierSummary> filterSuppliers(
  List<SupplierSummary> suppliers,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return suppliers.toList();
  return suppliers
      .where((s) => s.name.toLowerCase().contains(q))
      .toList();
}
