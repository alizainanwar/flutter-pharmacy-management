/// A medicine or product kept in the central store.
///
/// Every product has two prices: cost_price (kitne ki khareedi) and
/// sell_price (kitne ki bechi). The old `price` column is legacy and
/// is NOT used anywhere in the app.
class Product {
  final String id;
  final String name;
  final String category;
  final String unit;
  final double costPrice;
  final double sellPrice;
  final int stockQuantity;
  final int minStock;
  final String supplier;

  const Product({
    required this.id,
    required this.name,
    this.category = '',
    this.unit = 'pcs',
    this.costPrice = 0,
    this.sellPrice = 0,
    this.stockQuantity = 0,
    this.minStock = 0,
    this.supplier = '',
  });

  bool get isLowStock => stockQuantity <= minStock;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? unit,
    double? costPrice,
    double? sellPrice,
    int? stockQuantity,
    int? minStock,
    String? supplier,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      costPrice: costPrice ?? this.costPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minStock: minStock ?? this.minStock,
      supplier: supplier ?? this.supplier,
    );
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      unit: map['unit'] as String? ?? 'pcs',
      costPrice: (map['cost_price'] as num?)?.toDouble() ?? 0,
      sellPrice: (map['sell_price'] as num?)?.toDouble() ?? 0,
      stockQuantity: (map['stock_quantity'] as num?)?.toInt() ?? 0,
      // Table column is `low_stock_threshold`; accept `min_stock` too.
      minStock:
          (map['low_stock_threshold'] as num?)?.toInt() ??
          (map['min_stock'] as num?)?.toInt() ??
          0,
      supplier: map['supplier'] as String? ?? '',
    );
  }

  /// Only real table columns — stock quantity and supplier are
  /// derived from stock_movements (Day 2) and are not stored here.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'cost_price': costPrice,
      'sell_price': sellPrice,
      'low_stock_threshold': minStock,
    };
  }
}
