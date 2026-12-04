/// An invoice for stock sent from the central store to a shop.
class Invoice {
  final String id;
  final String invoiceNumber;
  final String shopId;
  final double total;
  final String soldBy;
  final DateTime? createdAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.shopId,
    this.total = 0,
    this.soldBy = '',
    this.createdAt,
  });

  factory Invoice.fromMap(Map<String, dynamic> map) {
    final created = map['created_at'];
    return Invoice(
      id: map['id']?.toString() ?? '',
      invoiceNumber: map['invoice_number'] as String? ?? '',
      shopId: map['shop_id']?.toString() ?? '',
      total: (map['total'] as num?)?.toDouble() ?? 0,
      soldBy: map['sold_by'] as String? ?? '',
      createdAt: created == null ? null : DateTime.tryParse(created.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'shop_id': shopId,
      'total': total,
      'sold_by': soldBy,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

/// One line on an invoice — a product, a quantity and its price.
class InvoiceItem {
  final String id;
  final String invoiceId;
  final String productId;
  final int quantity;
  final double price;
  final double lineTotal;

  const InvoiceItem({
    this.id = '',
    required this.invoiceId,
    required this.productId,
    required this.quantity,
    this.price = 0,
    this.lineTotal = 0,
  });

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    final price = (map['price'] as num?)?.toDouble() ?? 0;
    final quantity = (map['quantity'] as num?)?.toInt() ?? 0;
    return InvoiceItem(
      id: map['id']?.toString() ?? '',
      invoiceId: map['invoice_id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      quantity: quantity,
      price: price,
      lineTotal:
          (map['line_total'] as num?)?.toDouble() ?? price * quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'quantity': quantity,
      'price': price,
      'line_total': lineTotal,
    };
  }
}
