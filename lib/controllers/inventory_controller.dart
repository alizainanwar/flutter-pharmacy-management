import 'package:get/get.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';

/// Stock on hand for one product, derived from its movements:
/// 'in' adds, 'out' and 'transfer' take stock out of the store.
/// A product with no movements yet keeps its stored stock_quantity.
int computeOnHandStock(Product product, List<StockMovement> movements) {
  final own = movements.where((m) => m.productId == product.id);
  if (own.isEmpty) return product.stockQuantity;
  var total = 0;
  for (final m in own) {
    total += m.type == 'in' ? m.quantity : -m.quantity;
  }
  return total;
}

/// Products and stock movements, loaded from Supabase.
/// A missing table or connection just leaves the lists empty.
class InventoryController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final products = <Product>[].obs;
  final movements = <StockMovement>[].obs;
  final isLoading = false.obs;

  /// Live search text from the Products screen.
  final searchQuery = ''.obs;

  /// Products matching the search (name or category,
  /// case-insensitive); everything when the query is empty.
  List<Product> get filteredProducts {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return products.toList();
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .toList();
  }

  int get totalProducts => products.length;

  int get lowStockCount => products.where((p) => p.isLowStock).length;

  /// Products at or below their low-stock threshold.
  List<Product> get lowStockProducts =>
      products.where((p) => p.isLowStock).toList();

  int get todaysMovements {
    final now = DateTime.now();
    return movements.where((m) {
      final d = m.createdAt;
      return d != null &&
          d.year == now.year &&
          d.month == now.month &&
          d.day == now.day;
    }).length;
  }

  /// Today's movements, newest first.
  List<StockMovement> get todaysMovementsList {
    final now = DateTime.now();
    final list = movements.where((m) {
      final d = m.createdAt;
      return d != null &&
          d.year == now.year &&
          d.month == now.month &&
          d.day == now.day;
    }).toList();
    return list;
  }

  /// Today's sales (out movements) as an amount: price x quantity.
  double get todaysSalesAmount {
    final now = DateTime.now();
    var total = 0.0;
    for (final m in movements) {
      final d = m.createdAt;
      if (m.type == 'out' &&
          d != null &&
          d.year == now.year &&
          d.month == now.month &&
          d.day == now.day) {
        total += m.price * m.quantity;
      }
    }
    return total;
  }

  /// This month's sales (out movements) as an amount.
  double get monthSalesAmount {
    final now = DateTime.now();
    var total = 0.0;
    for (final m in movements) {
      final d = m.createdAt;
      if (m.type == 'out' &&
          d != null &&
          d.year == now.year &&
          d.month == now.month) {
        total += m.price * m.quantity;
      }
    }
    return total;
  }

  /// Value of all stock on hand at cost price.
  double get stockValue {
    var total = 0.0;
    for (final p in products) {
      total += p.costPrice * p.stockQuantity;
    }
    return total;
  }

  /// Stock on hand for one product, from the loaded movements.
  int onHandFor(Product product) =>
      computeOnHandStock(product, movements.toList());

  /// History for one product, newest first.
  List<StockMovement> movementsFor(String productId) {
    final all = movements.toList();
    return all.where((m) => m.productId == productId).toList();
  }

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadProducts(), loadMovements()]);
    _applyDerivedStock();
  }

  Future<void> loadProducts() async {
    final client = _service.client;
    if (client == null) return;
    isLoading.value = true;
    try {
      final rows = await client.from('products').select().order('name');
      products.assignAll(
        (rows as List).map(
          (e) => Product.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
      _applyDerivedStock();
    } catch (_) {
      products.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMovements() async {
    final client = _service.client;
    if (client == null) return;
    try {
      final rows = await client
          .from('stock_movements')
          .select()
          .order('created_at', ascending: false)
          .limit(200);
      movements.assignAll(
        (rows as List).map(
          (e) => StockMovement.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
      _applyDerivedStock();
    } catch (_) {
      movements.clear();
    }
  }

  /// Recompute every product's stock from its movements.
  void _applyDerivedStock() {
    final moves = movements.toList();
    final current = products.toList();
    products.assignAll(
      current
          .map((p) => p.copyWith(stockQuantity: computeOnHandStock(p, moves)))
          .toList(),
    );
  }

  /// Staff may only VIEW products and stock — every write below
  /// refuses for them, as defence in depth for the UI hiding
  /// the add/edit entry points from staff.
  bool get staffWriteBlocked => AuthController.currentIsStaff;

  /// Add a product. Only real `products` columns are inserted
  /// (no supplier column — a supplier is recorded on stock-in).
  /// When opening stock is given, it is recorded as a stock-in
  /// movement with the cost price and the supplier.
  Future<bool> addProduct({
    required String name,
    String category = '',
    String unit = 'pcs',
    double costPrice = 0,
    double sellPrice = 0,
    int minStock = 0,
    String supplier = '',
    int openingStock = 0,
  }) async {
    final client = _service.client;
    if (client == null || name.trim().isEmpty) return false;
    if (staffWriteBlocked) return false;
    try {
      final row = await client
          .from('products')
          .insert({
            'name': name.trim(),
            'category': category.trim(),
            'unit': unit.trim().isEmpty ? 'pcs' : unit.trim(),
            'cost_price': costPrice,
            'sell_price': sellPrice,
            'min_stock': minStock,
          })
          .select('id')
          .single();
      if (openingStock > 0) {
        await client.from('stock_movements').insert({
          'product_id': row['id'].toString(),
          'movement_type': 'in',
          'quantity': openingStock,
          'price': costPrice,
          'source': supplier.trim(),
          'reference': 'Opening stock',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      await refreshAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Update a product's details. Only the editable fields are
  /// written — stock_quantity and the legacy `price` column are
  /// never touched; stock on hand comes from stock movements.
  Future<bool> updateProduct(
    Product product, {
    required String name,
    String category = '',
    String unit = 'pcs',
    double costPrice = 0,
    double sellPrice = 0,
    int minStock = 0,
    String supplier = '',
  }) async {
    final client = _service.client;
    if (client == null || name.trim().isEmpty) return false;
    if (staffWriteBlocked) return false;
    try {
      await client
          .from('products')
          .update({
            'name': name.trim(),
            'category': category.trim(),
            'unit': unit.trim().isEmpty ? 'pcs' : unit.trim(),
            'cost_price': costPrice,
            'sell_price': sellPrice,
            'min_stock': minStock,
            'supplier': supplier.trim(),
          })
          .eq('id', product.id);
      await refreshAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Record new stock arriving from a supplier. Every entry
  /// also records the medicine's serial/batch number, expiry
  /// date (when it has one) and pack size on the movement.
  Future<bool> addStockIn({
    required String productId,
    required int quantity,
    required double cost,
    String supplier = '',
    DateTime? date,
    String note = '',
    String batchNo = '',
    DateTime? expiryDate,
    String packSize = '',
  }) async {
    final client = _service.client;
    if (client == null || quantity <= 0) return false;
    if (staffWriteBlocked) return false;
    final movement = {
      'product_id': productId,
      'movement_type': 'in',
      'quantity': quantity,
      'price': cost,
      'source': supplier.trim(),
      'reference': note.trim(),
      'created_at': (date ?? DateTime.now()).toIso8601String(),
      'batch_no': batchNo.trim(),
      'expiry_date': expiryDate == null
          ? null
          : '${expiryDate.year}-${expiryDate.month.toString().padLeft(2, '0')}-${expiryDate.day.toString().padLeft(2, '0')}',
      'pack_size': packSize.trim(),
    };
    try {
      await client.from('stock_movements').insert(movement);
      await refreshAll();
      return true;
    } catch (_) {
      // The batch_no / expiry_date / pack_size columns are new —
      // if the database does not have them yet, retry without
      // them instead of failing the whole stock-in.
      try {
        movement.remove('batch_no');
        movement.remove('expiry_date');
        movement.remove('pack_size');
        await client.from('stock_movements').insert(movement);
        await refreshAll();
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// Update an existing stock-in entry — a wrong quantity,
  /// cost, supplier, batch number, expiry date or pack size
  /// can be corrected after the fact. Only the movement row
  /// is written; stock on hand is derived from movements, so
  /// refreshAll() recomputes the displayed stock (and the
  /// stored stock_quantity is never written by hand). Staff
  /// are blocked, like every other write. Transfer/out
  /// movements are refused here: their quantities feed
  /// invoices and sales totals, so the pencil only ever
  /// appears on stock-in rows.
  Future<bool> updateMovement(
    StockMovement movement, {
    required int quantity,
    double cost = 0,
    String supplier = '',
    String batchNo = '',
    DateTime? expiryDate,
    String packSize = '',
  }) async {
    final client = _service.client;
    if (client == null || movement.type != 'in') return false;
    if (staffWriteBlocked) return false;
    if (quantity <= 0 || cost < 0) return false;
    final row = {
      'quantity': quantity,
      'price': cost,
      'source': supplier.trim(),
      'batch_no': batchNo.trim(),
      'expiry_date': expiryDate == null
          ? null
          : '${expiryDate.year}-${expiryDate.month.toString().padLeft(2, '0')}-${expiryDate.day.toString().padLeft(2, '0')}',
      'pack_size': packSize.trim(),
    };
    try {
      await client
          .from('stock_movements')
          .update(row)
          .eq('id', movement.id);
      await refreshAll();
      return true;
    } catch (_) {
      // The batch_no / expiry_date / pack_size columns are new —
      // if the database does not have them yet, retry without
      // them instead of failing the whole update.
      try {
        row.remove('batch_no');
        row.remove('expiry_date');
        row.remove('pack_size');
        await client
            .from('stock_movements')
            .update(row)
            .eq('id', movement.id);
        await refreshAll();
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// Sell stock. `price` is the price actually charged — the seller
  /// may raise or lower it from the product's sell price at sale
  /// time, and the adjusted value is what gets recorded.
  /// Kept for past sale records: the open-sell UI is gone (the
  /// owner only transfers stock to shops now), but the history
  /// of earlier sales still lives in the movements table.
  Future<bool> sellProduct({
    required Product product,
    required int quantity,
    required double price,
    required String soldBy,
    String? soldById,
    String note = '',
  }) async {
    final client = _service.client;
    if (client == null) return false;
    if (staffWriteBlocked) return false;
    if (quantity <= 0 || quantity > onHandFor(product) || price <= 0) {
      return false;
    }
    try {
      await client.from('stock_movements').insert({
        'product_id': product.id,
        'movement_type': 'out',
        'quantity': quantity,
        'price': price,
        'sold_by': soldBy,
        'sold_by_id': soldById,
        'reference': note.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });
      await refreshAll();
      return true;
    } catch (_) {
      return false;
    }
  }
}
