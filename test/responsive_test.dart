import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/invoice.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/profile.dart';
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/screens/add_product_screen.dart';
import 'package:flutter_pharmacy_management/screens/add_stock_screen.dart';
import 'package:flutter_pharmacy_management/screens/admin_approvals_screen.dart';
import 'package:flutter_pharmacy_management/screens/home_screen.dart';
import 'package:flutter_pharmacy_management/screens/invoices_screen.dart';
import 'package:flutter_pharmacy_management/screens/login_screen.dart';
import 'package:flutter_pharmacy_management/screens/product_detail_screen.dart';
import 'package:flutter_pharmacy_management/screens/products_screen.dart';
import 'package:flutter_pharmacy_management/screens/sales_screen.dart';
import 'package:flutter_pharmacy_management/screens/stock_screen.dart';
import 'package:flutter_pharmacy_management/screens/thermal_receipt_screen.dart';
import 'package:flutter_pharmacy_management/screens/transfer_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';
import 'package:flutter_pharmacy_management/widgets/app_button.dart';
import 'package:flutter_pharmacy_management/widgets/quick_access_card.dart';

/// Responsive checks: every screen pumped at a 360x800 phone
/// surface (and the dashboard also at desktop width) must
/// render with NO overflow error. Flutter surfaces overflows as
/// test failures via [WidgetTester.takeException], so this is
/// the real check — the owner's screenshot proved the dashboard
/// overflowed ("RIGHT OVERFLOWED BY 19 PIXELS" on the hero,
/// "BOTTOM OVERFLOWED BY 6.0 PIXELS" on a Quick Access card).
void main() {
  const longName =
      'A Very Long Medicine Name That Keeps Going And Going 500mg '
      'Tablets Extra Strength Formula';

  const testProduct = Product(
    id: 'p1',
    name: 'Panadol',
    category: 'Tablet',
    unit: 'strip',
    costPrice: 100,
    sellPrice: 120,
    stockQuantity: 50,
    minStock: 10,
    supplier: 'ABC Pharma',
  );

  const longProduct = Product(
    id: 'p2',
    name: longName,
    category: 'Tablet',
    unit: 'strip',
    costPrice: 60,
    sellPrice: 80,
    stockQuantity: 0,
    minStock: 90,
    supplier: 'A Very Long Supplier Company Name Pvt Ltd',
  );

  late InventoryController inventory;
  late ShopController shops;
  late TransferController transfer;
  late AdminController admin;

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every controller
    // load is a no-op and the screens render from seeded data.
    Get.put(SupabaseService());
    Get.put(AuthController());
    inventory = Get.put(InventoryController());
    shops = Get.put(ShopController());
    transfer = Get.put(TransferController());
    admin = Get.put(AdminController());
    Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  /// Pump [child] at a fixed logical surface size, let entrance
  /// animations and the Overview auto-scroll drift run, then fail
  /// if any overflow (or other Flutter error) was reported.
  Future<void> pumpAt(
    WidgetTester tester,
    Widget child, {
    required double width,
    required double height,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(GetMaterialApp(home: child));
    // Step through time instead of pumpAndSettle: the Overview
    // auto-scroll timer never settles, so pumpAndSettle times out.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }

  /// Shell content screens render inside the app shell's scroll
  /// view in the real app — mirror that here.
  Widget inScroll(Widget child) {
    return Scaffold(body: SingleChildScrollView(child: child));
  }

  void seedStore() {
    inventory.products.assignAll([testProduct, longProduct]);
    inventory.movements.assignAll([
      StockMovement(
        id: 'm1',
        productId: 'p1',
        type: 'in',
        quantity: 5,
        price: 100,
        supplier: 'ABC Pharma',
        createdAt: DateTime.now(),
      ),
      StockMovement(
        id: 'm2',
        productId: 'p1',
        type: 'out',
        quantity: 5,
        price: 120,
        soldBy: 'Ali Zain Anwar',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  testWidgets('Dashboard at 360px phone width has no overflow', (
    tester,
  ) async {
    seedStore();
    transfer.invoices.assignAll([
      const Invoice(
        id: 'i1',
        invoiceNumber: 'INV-20261206-0001',
        shopId: 's1',
        total: 1500,
        soldBy: 'Ali Zain Anwar',
      ),
    ]);
    await pumpAt(
      tester,
      inScroll(const HomeScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('Dashboard at 1280px desktop width has no overflow', (
    tester,
  ) async {
    seedStore();
    await pumpAt(
      tester,
      inScroll(const HomeScreen()),
      width: 1280,
      height: 800,
    );
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Dashboard with empty data at 360px has no overflow', (
    tester,
  ) async {
    await pumpAt(
      tester,
      inScroll(const HomeScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Products list with long names at 360px has no overflow', (
    tester,
  ) async {
    seedStore();
    await pumpAt(
      tester,
      inScroll(const ProductsScreen()),
      width: 360,
      height: 800,
    );
    expect(find.textContaining('Panadol'), findsOneWidget);
  });

  testWidgets('Product detail with a long name at 360px has no overflow', (
    tester,
  ) async {
    seedStore();
    await pumpAt(
      tester,
      ProductDetailScreen(product: longProduct),
      width: 360,
      height: 800,
    );
    expect(find.textContaining('Very Long Medicine'), findsNWidgets(2));
  });

  testWidgets('Add Product form at 360px has no overflow', (tester) async {
    await pumpAt(
      tester,
      AddProductScreen(),
      width: 360,
      height: 800,
    );
    expect(find.text('New Medicine'), findsOneWidget);
  });

  testWidgets('Add Stock with a long product name at 360px has no overflow', (
    tester,
  ) async {
    await pumpAt(
      tester,
      AddStockScreen(product: longProduct),
      width: 360,
      height: 800,
    );
    expect(find.text('New Stock Arrival'), findsOneWidget);
  });

  testWidgets('Thermal receipt at 360px has no overflow', (tester) async {
    const invoice = Invoice(
      id: 'i1',
      invoiceNumber: 'INV-20261207-0001',
      shopId: 's1',
      total: 1400,
      discountRs: 100,
      soldBy: 'Ali Zain Anwar',
    );
    await pumpAt(
      tester,
      const Scaffold(body: ThermalReceiptScreen(invoice: invoice)),
      width: 360,
      height: 800,
    );
    expect(find.text('Thermal Receipt'), findsOneWidget);
    expect(find.text('INV-20261207-0001'), findsOneWidget);
  });

  testWidgets('Transfer form at 360px has no overflow', (tester) async {
    seedStore();
    shops.shops.assignAll([
      const Shop(
        id: 's1',
        name: 'City Medical Store With A Very Long Name',
        address: 'Main Bazaar, Lahore',
        phone: '03001234567',
      ),
    ]);
    await pumpAt(
      tester,
      // TransferScreen is shell content with no Scaffold of its
      // own — give it one, like the real app shell does, so the
      // dropdowns and text fields have a Material ancestor.
      const Scaffold(body: TransferScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text('New Transfer'), findsOneWidget);
  });

  testWidgets('Sales list with long labels at 360px has no overflow', (
    tester,
  ) async {
    seedStore();
    await pumpAt(
      tester,
      inScroll(const SalesScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text("Today's Sales"), findsOneWidget);
  });

  testWidgets('Stock list at 360px has no overflow', (tester) async {
    seedStore();
    await pumpAt(
      tester,
      inScroll(const StockScreen()),
      width: 360,
      height: 800,
    );
    expect(find.textContaining('Panadol'), findsOneWidget);
  });

  testWidgets('Invoices list with a long shop name at 360px has no overflow', (
    tester,
  ) async {
    transfer.invoices.assignAll([
      const Invoice(
        id: 'i1',
        invoiceNumber: 'INV-20261206-0001',
        shopId: 's1',
        total: 1234567,
        soldBy: 'Ali Zain Anwar',
      ),
    ]);
    shops.shops.assignAll([
      const Shop(
        id: 's1',
        name: 'City Medical Store With A Very Long Name',
        address: 'Main Bazaar, Lahore',
      ),
    ]);
    await pumpAt(
      tester,
      inScroll(const InvoicesScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text('INV-20261206-0001'), findsOneWidget);
  });

  testWidgets('Admin approvals with long names at 360px has no overflow', (
    tester,
  ) async {
    admin.pendingUsers.assignAll([
      const Profile(
        id: 'u1',
        email: 'averylongusernamefortestingpurposes@example.com',
        name: 'A Very Long Pending User Name That Keeps Going',
        role: 'manager',
        status: 'pending',
      ),
    ]);
    await pumpAt(
      tester,
      inScroll(const AdminApprovalsScreen()),
      width: 360,
      height: 800,
    );
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Staff'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
  });

  testWidgets('Login at 360px has no overflow', (tester) async {
    await pumpAt(
      tester,
      LoginScreen(),
      width: 360,
      height: 800,
    );
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('AppButton with a long label in a narrow width has no overflow', (
    tester,
  ) async {
    await pumpAt(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(
            width: 90,
            child: AppButton(label: 'Manager', onPressed: null),
          ),
        ),
      ),
      width: 360,
      height: 800,
    );
    expect(find.text('Manager'), findsOneWidget);
  });

  testWidgets('QuickAccessCard with a long subtitle at 150px has no overflow', (
    tester,
  ) async {
    await pumpAt(
      tester,
      Scaffold(
        body: Center(
          child: SizedBox(
            width: 150,
            child: QuickAccessCard(
              title: 'Add Stock',
              subtitle: 'New stock arrivals from the supplier today',
              icon: Icons.inventory_2,
              accent: Colors.teal,
              onTap: () {},
            ),
          ),
        ),
      ),
      width: 360,
      height: 800,
    );
    expect(find.text('Add Stock'), findsOneWidget);
  });
}
