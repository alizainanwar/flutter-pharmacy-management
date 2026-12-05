import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/shop_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController());
    Get.put(NavController());
    Get.put(InventoryController());
    Get.put(ShopController());
  }
}
