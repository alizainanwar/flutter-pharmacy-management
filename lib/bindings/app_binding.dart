import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/purchase_order_controller.dart';
import '../controllers/reports_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/supplier_controller.dart';
import '../controllers/transfer_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController());
    Get.put(NavController());
    Get.put(InventoryController());
    Get.put(ShopController());
    Get.put(TransferController());
    Get.put(AdminController());
    Get.put(ReportsController());
    Get.put(SupplierController());
    Get.put(PurchaseOrderController());
  }
}
