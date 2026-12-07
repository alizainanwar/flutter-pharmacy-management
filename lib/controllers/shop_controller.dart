import 'package:get/get.dart';

import '../models/shop.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';

/// Shops that receive stock from the central store, loaded from Supabase.
/// A missing table or connection just leaves the list empty.
class ShopController extends GetxController {
  final _service = Get.find<SupabaseService>();

  /// Staff may only VIEW shops — adding or editing one is
  /// refused here, as defence in depth for the UI hiding
  /// the add/edit entry points from staff.
  bool get staffWriteBlocked => AuthController.currentIsStaff;

  final shops = <Shop>[].obs;
  final isLoading = false.obs;

  /// Live search text from the Shops screen.
  final searchQuery = ''.obs;

  /// Shops matching the search (name or address,
  /// case-insensitive); everything when the query is empty.
  List<Shop> get filteredShops {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return shops.toList();
    return shops
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadShops();
  }

  Future<void> loadShops() async {
    final client = _service.client;
    if (client == null) return;
    isLoading.value = true;
    try {
      final rows = await client.from('shops').select().order('name');
      shops.assignAll(
        (rows as List).map(
          (e) => Shop.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
    } catch (_) {
      shops.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Add a shop that can receive stock transfers. The real column
  /// for the address is `location` (there is no `address` column).
  Future<bool> addShop({
    required String name,
    String address = '',
    String phone = '',
  }) async {
    final client = _service.client;
    if (client == null || name.trim().isEmpty) return false;
    if (staffWriteBlocked) return false;
    try {
      await client.from('shops').insert({
        'name': name.trim(),
        'location': address.trim(),
        'phone': phone.trim(),
      });
      await loadShops();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Update an existing shop's details. Only the name, address
  /// and phone columns change — nothing else on the row.
  Future<bool> updateShop(
    Shop shop, {
    required String name,
    String address = '',
    String phone = '',
  }) async {
    final client = _service.client;
    if (client == null || name.trim().isEmpty) return false;
    if (staffWriteBlocked) return false;
    try {
      await client
          .from('shops')
          .update({
            'name': name.trim(),
            'location': address.trim(),
            'phone': phone.trim(),
          })
          .eq('id', shop.id);
      await loadShops();
      return true;
    } catch (_) {
      return false;
    }
  }
}
