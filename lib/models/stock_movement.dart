/// One stock movement: in from a supplier, out to a shop, or a transfer.
/// Table columns: product_id, type (in/out/transfer), quantity,
/// supplier, shop_id, note, created_at.
class StockMovement {
  final String id;
  final String productId;
  final String type;
  final int quantity;
  final String supplier;
  final String shopId;
  final String note;
  final DateTime? createdAt;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.supplier = '',
    this.shopId = '',
    this.note = '',
    this.createdAt,
  });

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    final created = map['created_at'];
    return StockMovement(
      id: map['id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      // Accept the older `movement_type` name too.
      type: map['type'] as String? ?? map['movement_type'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      supplier: map['supplier'] as String? ?? map['source'] as String? ?? '',
      shopId: map['shop_id']?.toString() ?? '',
      // Accept the older `reference` name too.
      note: map['note'] as String? ?? map['reference'] as String? ?? '',
      createdAt: created == null ? null : DateTime.tryParse(created.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'supplier': supplier,
      'shop_id': shopId,
      'note': note,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
