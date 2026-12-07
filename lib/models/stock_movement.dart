/// One stock movement: in from a supplier, out to a shop, or a transfer.
/// Real table columns: product_id, movement_type (in/out/transfer),
/// quantity, price, source, destination, reference, created_by,
/// sold_by, sold_by_id, created_at, batch_no, expiry_date, pack_size.
///
/// `price` is the price at which THIS movement/sale happened — the
/// seller can raise or lower it from the product's default sell price
/// at sale time, and the adjusted value is what gets recorded here.
///
/// `batchNo` / `expiryDate` / `packSize` are recorded on every
/// stock-in: every medicine has a serial/batch number, an expiry
/// date (when it has one) and a pack size (e.g. "10 tablets").
class StockMovement {
  final String id;
  final String productId;
  final String type;
  final int quantity;
  final double price;
  final String supplier;
  final String shopId;
  final String soldBy;
  final String soldById;
  final String note;
  final DateTime? createdAt;
  final String batchNo;
  final DateTime? expiryDate;
  final String packSize;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.price = 0,
    this.supplier = '',
    this.shopId = '',
    this.soldBy = '',
    this.soldById = '',
    this.note = '',
    this.createdAt,
    this.batchNo = '',
    this.expiryDate,
    this.packSize = '',
  });

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    final created = map['created_at'];
    final expiry = map['expiry_date'];
    return StockMovement(
      id: map['id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      // Accept the older `movement_type` name too.
      type: map['type'] as String? ?? map['movement_type'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      supplier: map['supplier'] as String? ?? map['source'] as String? ?? '',
      // A transfer stores the receiving shop's id in `destination`.
      shopId:
          map['shop_id']?.toString() ??
          map['destination']?.toString() ??
          '',
      soldBy: map['sold_by'] as String? ?? '',
      soldById: map['sold_by_id']?.toString() ?? '',
      // Accept the older `reference` name too.
      note: map['note'] as String? ?? map['reference'] as String? ?? '',
      createdAt: created == null ? null : DateTime.tryParse(created.toString()),
      batchNo: map['batch_no'] as String? ?? '',
      expiryDate: expiry == null
          ? null
          : DateTime.tryParse(expiry.toString()),
      packSize: map['pack_size'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'movement_type': type,
      'quantity': quantity,
      'price': price,
      'source': supplier,
      'destination': shopId,
      'sold_by': soldBy,
      'sold_by_id': soldById,
      'reference': note,
      'created_at': createdAt?.toIso8601String(),
      'batch_no': batchNo,
      'expiry_date': expiryDate == null
          ? null
          : '${expiryDate!.year}-${expiryDate!.month.toString().padLeft(2, '0')}-${expiryDate!.day.toString().padLeft(2, '0')}',
      'pack_size': packSize,
    };
  }
}
