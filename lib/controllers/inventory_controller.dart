import 'package:get/get.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/supabase_service.dart';

/// Products and stock movements, loaded from Supabase.
/// A missing table or connection just leaves the lists empty.
class InventoryController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final products = <Product>[].obs;
  final movements = <StockMovement>[].obs;
  final isLoading = false.obs;

  int get totalProducts => products.length;

  int get lowStockCount => products.where((p) => p.isLowStock).length;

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

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadProducts(), loadMovements()]);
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
          .limit(50);
      movements.assignAll(
        (rows as List).map(
          (e) => StockMovement.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
    } catch (_) {
      movements.clear();
    }
  }
}
