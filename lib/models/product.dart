/// A medicine or product kept in the central store.
class Product {
  final String id;
  final String name;
  final String category;
  final String unit;
  final double price;
  final int stockQuantity;
  final int minStock;
  final String supplier;

  const Product({
    required this.id,
    required this.name,
    this.category = '',
    this.unit = 'pcs',
    this.price = 0,
    this.stockQuantity = 0,
    this.minStock = 0,
    this.supplier = '',
  });

  bool get isLowStock => stockQuantity <= minStock;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      unit: map['unit'] as String? ?? 'pcs',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      stockQuantity: (map['stock_quantity'] as num?)?.toInt() ?? 0,
      // Table column is `low_stock_threshold`; accept `min_stock` too.
      minStock:
          (map['low_stock_threshold'] as num?)?.toInt() ??
          (map['min_stock'] as num?)?.toInt() ??
          0,
      supplier: map['supplier'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'price': price,
      'stock_quantity': stockQuantity,
      'min_stock': minStock,
      'supplier': supplier,
    };
  }
}
