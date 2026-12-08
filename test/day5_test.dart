import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/purchase_order_controller.dart';
import 'package:flutter_pharmacy_management/controllers/reports_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/supplier_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/models/supplier_summary.dart';
import 'package:flutter_pharmacy_management/screens/main_screen.dart';
import 'package:flutter_pharmacy_management/screens/purchase_order_screen.dart';
import 'package:flutter_pharmacy_management/screens/suppliers_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';

/// Day 5: Suppliers + Purchase Order — supplier summaries from
/// stock-in movements, the purchase-order maths (packs, bonus,
/// taxes, rate, purchase price, profit %), and both screens.
void main() {
  late AuthController auth;
  late NavController nav;
  late InventoryController inventory;
  late SupplierController suppliers;
  late PurchaseOrderController po;

  const panadol = Product(
    id: 'p1',
    name: 'Panadol',
    category: 'Tablet',
    unit: 'strip',
    costPrice: 100,
    sellPrice: 120,
    stockQuantity: 50,
    minStock: 10,
  );
  const brufen = Product(
    id: 'p2',
    name: 'Brufen',
    category: 'Tablet',
    unit: 'strip',
    costPrice: 50,
    sellPrice: 70,
    stockQuantity: 20,
    minStock: 5,
  );

  StockMovement movement({
    required String id,
    required String productId,
    String type = 'in',
    required int quantity,
    required double price,
    String supplier = '',
    DateTime? createdAt,
    String batchNo = '',
  }) {
    return StockMovement(
      id: id,
      productId: productId,
      type: type,
      quantity: quantity,
      price: price,
      supplier: supplier,
      createdAt: createdAt,
      batchNo: batchNo,
    );
  }

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller load is a no-op and nothing hits Supabase.
    Get.put(SupabaseService());
    auth = Get.put(AuthController());
    inventory = Get.put(InventoryController());
    Get.put(ShopController());
    Get.put(TransferController());
    Get.put(AdminController());
    Get.put(ReportsController());
    nav = Get.put(NavController());
    suppliers = Get.put(SupplierController());
    po = Get.put(PurchaseOrderController());
  });

  tearDown(() {
    Get.reset();
  });

  /// Pump [child] at a fixed logical surface size, then fail if
  /// any overflow (or other Flutter error) was reported.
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
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: child),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }

  void seedMovements() {
    final now = DateTime.now();
    inventory.movements.assignAll([
      movement(
        id: 'm1',
        productId: 'p1',
        quantity: 100,
        price: 100,
        supplier: 'ABC Pharma',
        createdAt: now,
        batchNo: 'B-1',
      ),
      movement(
        id: 'm2',
        productId: 'p2',
        quantity: 50,
        price: 50,
        supplier: 'ABC Pharma',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      movement(
        id: 'm3',
        productId: 'p1',
        quantity: 20,
        price: 100,
        supplier: 'City Distributors',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      // Out movements and supplier-less stock-ins never make a
      // supplier row.
      movement(
        id: 'm4',
        productId: 'p1',
        type: 'out',
        quantity: 5,
        price: 120,
        supplier: 'ABC Pharma',
        createdAt: now,
      ),
      movement(
        id: 'm5',
        productId: 'p1',
        quantity: 10,
        price: 100,
        createdAt: now,
      ),
    ]);
  }

  group('purchase order maths', () {
    test('bill number is PO-YYYYMMDD-NNNN', () {
      expect(
        buildPurchaseOrderNumber(DateTime(2026, 12, 8), 0),
        'PO-20261208-0001',
      );
      expect(
        buildPurchaseOrderNumber(DateTime(2026, 12, 8), 2),
        'PO-20261208-0003',
      );
    });

    test('net packs add the free bonus packs', () {
      expect(poNetPacks(10, 1), 11);
      expect(poNetPacks(10, 0), 10);
    });

    test('pack units read the number in the pack size', () {
      expect(poPackUnits('10 tablets'), 10);
      expect(poPackUnits('1 bottle'), 1);
      expect(poPackUnits('Box'), 1);
      expect(poPackUnits(''), 1);
    });

    test('line units are net packs x units per pack', () {
      expect(poLineUnits(11, '10 tablets'), 110);
      expect(poLineUnits(5, 'Box'), 5);
    });

    test('line subtotal subtracts discount and adds taxes', () {
      expect(
        poLineSubtotal(
          netPacks: 10,
          packPrice: 100,
          discount: 50,
          sTax: 20,
          aTax: 10,
        ),
        980,
      );
      // Discount can never take the subtotal below the taxes.
      expect(
        poLineSubtotal(netPacks: 10, packPrice: 100, discount: 5000),
        0,
      );
      expect(poLineSubtotal(netPacks: 0, packPrice: 100), 0);
    });

    test('rate is per pack, purchase price is per unit', () {
      expect(poLineRate(1100, 11), 100);
      expect(poLineRate(1100, 0), 0);
      expect(poLinePurchasePrice(1100, 110), 10);
      expect(poLinePurchasePrice(1100, 0), 0);
    });

    test('profit percent compares sale price to purchase price', () {
      expect(poProfitPercent(10, 12), 20);
      expect(poProfitPercent(10, 10), 0);
      expect(poProfitPercent(0, 12), 0);
    });

    test('invoice total adds the line subtotals', () {
      expect(poInvoiceTotal([1100, 250]), 1350);
      expect(poInvoiceTotal([]), 0);
    });
  });

  group('supplier summaries', () {
    test('groups stock-ins by supplier with totals', () {
      seedMovements();
      final list = buildSupplierSummaries(inventory.movements.toList());
      expect(list.length, 2);
      final abc = list.firstWhere((s) => s.name == 'ABC Pharma');
      expect(abc.purchaseCount, 2);
      expect(abc.totalQuantity, 150);
      expect(abc.totalSpent, 12500);
      expect(abc.productIds.length, 2);
      final city = list.firstWhere((s) => s.name == 'City Distributors');
      expect(city.purchaseCount, 1);
      expect(city.totalQuantity, 20);
      expect(city.totalSpent, 2000);
    });

    test('most recently bought-from supplier comes first', () {
      seedMovements();
      final list = buildSupplierSummaries(inventory.movements.toList());
      expect(list.first.name, 'ABC Pharma');
    });

    test('purchase history is newest first, this supplier only', () {
      seedMovements();
      final history = supplierPurchases(
        inventory.movements.toList(),
        'ABC Pharma',
      );
      expect(history.length, 2);
      expect(history.first.id, 'm1');
      expect(history.last.id, 'm2');
    });

    test('filter matches the supplier name, case-insensitive', () {
      seedMovements();
      final list = buildSupplierSummaries(inventory.movements.toList());
      expect(filterSuppliers(list, 'abc').length, 1);
      expect(filterSuppliers(list, 'CITY').length, 1);
      expect(filterSuppliers(list, 'zzz'), isEmpty);
      expect(filterSuppliers(list, '').length, 2);
    });
  });

  group('supplier controller', () {
    test('search filters the summaries live', () {
      seedMovements();
      expect(suppliers.filteredSuppliers.length, 2);
      suppliers.searchQuery.value = 'city';
      expect(suppliers.filteredSuppliers.length, 1);
      expect(suppliers.filteredSuppliers.first.name, 'City Distributors');
      suppliers.searchQuery.value = '';
      expect(suppliers.filteredSuppliers.length, 2);
    });
  });

  group('purchase order controller', () {
    test('starts with one empty line and a bill number', () {
      expect(po.lines.length, 1);
      expect(po.billNoController.text, startsWith('PO-'));
      expect(po.invoiceTotal, 0);
    });

    test('computed values follow the typed fields', () {
      final line = po.lines.first;
      line.packsController.text = '10';
      line.bonusController.text = '1';
      line.packSizeController.text = '10 tablets';
      line.packPriceController.text = '100';
      line.discountController.text = '50';
      line.sTaxController.text = '20';
      line.aTaxController.text = '10';
      line.salePriceController.text = '12';
      po.bump();
      final c = po.computedFor(line);
      expect(c.netPacks, 11);
      expect(c.units, 110);
      expect(c.subtotal, 1080);
      expect(c.rate, closeTo(98.18, 0.01));
      expect(c.purchasePrice, closeTo(9.82, 0.01));
      expect(c.profitPercent, closeTo(22.2, 0.1));
      expect(po.invoiceTotal, 1080);
    });

    test('save refuses without a supplier or an item', () {
      expect(po.saveDraft(products: [panadol]), isFalse);
      expect(po.errorMessage.value, 'Enter the supplier name.');
      po.supplierController.text = 'ABC Pharma';
      expect(po.saveDraft(products: [panadol]), isFalse);
      expect(
        po.errorMessage.value,
        'Add at least one item with a product and packs.',
      );
    });

    test('save keeps a valid order as a draft', () {
      po.supplierController.text = 'ABC Pharma';
      po.lines.first.productId.value = 'p1';
      po.lines.first.packsController.text = '10';
      po.lines.first.packPriceController.text = '100';
      po.bump();
      expect(po.saveDraft(products: [panadol]), isTrue);
      expect(po.isDraftSaved.value, isTrue);
    });

    test('staff cannot save a purchase order', () {
      auth.role.value = 'staff';
      po.supplierController.text = 'ABC Pharma';
      po.lines.first.productId.value = 'p1';
      po.lines.first.packsController.text = '10';
      expect(po.saveDraft(products: [panadol]), isFalse);
      expect(po.staffWriteBlocked, isTrue);
    });

    test('confirm refuses without a connection', () async {
      po.supplierController.text = 'ABC Pharma';
      po.lines.first.productId.value = 'p1';
      po.lines.first.packsController.text = '10';
      expect(await po.confirmAndFinalize(products: [panadol]), isFalse);
      expect(po.errorMessage.value, 'Supabase is not connected yet.');
    });

    test('close resets the form', () {
      po.supplierController.text = 'ABC Pharma';
      po.addLine();
      expect(po.lines.length, 2);
      po.resetForm();
      expect(po.lines.length, 1);
      expect(po.supplierController.text, isEmpty);
      expect(po.isDraftSaved.value, isFalse);
    });
  });

  group('nav', () {
    test('staff cannot open Purchase Order but can open Suppliers', () {
      auth.role.value = 'staff';
      expect(nav.canOpen(10), isFalse);
      expect(nav.canOpen(9), isTrue);
      auth.role.value = 'admin';
      expect(nav.canOpen(10), isTrue);
      expect(nav.canOpen(9), isTrue);
    });

    testWidgets('sidebar hides Purchase Order from staff', (tester) async {
      auth.role.value = 'staff';
      inventory.products.assignAll([panadol]);
      // Wide surface: the sidebar is docked, not a drawer.
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        const GetMaterialApp(home: MainScreen()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Suppliers'), findsOneWidget);
      expect(find.text('Purchase Order'), findsNothing);
    });
  });

  group('suppliers screen', () {
    testWidgets('lists suppliers with totals', (tester) async {
      auth.role.value = 'admin';
      seedMovements();
      await pumpAt(
        tester,
        const SuppliersScreen(),
        width: 1280,
        height: 800,
      );
      expect(find.text('ABC Pharma'), findsOneWidget);
      expect(find.text('City Distributors'), findsOneWidget);
      expect(find.text('Rs 12500'), findsOneWidget);
      expect(find.text('Rs 2000'), findsOneWidget);
    });

    testWidgets('search filters the list live', (tester) async {
      auth.role.value = 'admin';
      seedMovements();
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SuppliersScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Search suppliers...'),
        'city',
      );
      await tester.pump();
      expect(find.text('City Distributors'), findsOneWidget);
      expect(find.text('ABC Pharma'), findsNothing);
    });

    testWidgets('tapping a supplier opens its purchase history', (
      tester,
    ) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol, brufen]);
      seedMovements();
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SuppliersScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('ABC Pharma'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Purchase history'), findsOneWidget);
      expect(find.textContaining('Panadol • 100 pcs'), findsOneWidget);
      expect(find.text('Rs 10000'), findsOneWidget);
    });

    testWidgets('empty state when nothing was ever bought', (
      tester,
    ) async {
      auth.role.value = 'admin';
      await pumpAt(
        tester,
        const SuppliersScreen(),
        width: 360,
        height: 800,
      );
      expect(find.text('No suppliers yet'), findsOneWidget);
    });
  });

  group('purchase order screen', () {
    testWidgets('renders the reference fields at phone width', (
      tester,
    ) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await pumpAt(
        tester,
        const PurchaseOrderScreen(),
        width: 360,
        height: 800,
      );
      expect(find.text('Bill No'), findsOneWidget);
      expect(find.text('Supplier'), findsOneWidget);
      expect(find.text('Batch No'), findsOneWidget);
      expect(find.text('Pack Size'), findsOneWidget);
      expect(find.text('Packs'), findsOneWidget);
      expect(find.text('Bonus (free packs)'), findsOneWidget);
      expect(find.text('Pack Price'), findsOneWidget);
      expect(find.text('Discount'), findsOneWidget);
      expect(find.text('S.Tax'), findsOneWidget);
      expect(find.text('A.Tax'), findsOneWidget);
      expect(find.text('Sale price (MRP)'), findsOneWidget);
      expect(find.text('Invoice Amount'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('Confirm And Finalize'), findsOneWidget);
    });

    testWidgets('renders at desktop width too', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await pumpAt(
        tester,
        const PurchaseOrderScreen(),
        width: 1280,
        height: 800,
      );
      expect(find.text('New Purchase Order'), findsOneWidget);
    });

    testWidgets('invoice total follows packs, bonus and price', (
      tester,
    ) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: PurchaseOrderScreen()),
          ),
        ),
      );
      await tester.pump();
      // Pick the product through the controller (the dropdown
      // popup is awkward to drive in a test); the screen reads
      // the same state either way.
      po.lines.first.productId.value = 'p1';
      po.bump();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Packs'),
        '10',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bonus (free packs)'),
        '1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pack Price'),
        '100',
      );
      await tester.pump();
      expect(find.text('Net Packs: 11  •  Units: 11'), findsOneWidget);
      expect(find.text('Rs 1100'), findsWidgets);
    });

    testWidgets('Save without a supplier shows the error', (
      tester,
    ) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: PurchaseOrderScreen()),
          ),
        ),
      );
      await tester.pump();
      // The Save button sits below the fold — scroll it into
      // view first, or the tap misses it.
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(po.errorMessage.value, 'Enter the supplier name.');
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('Close clears the form', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: PurchaseOrderScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Supplier'),
        'ABC Pharma',
      );
      await tester.pump();
      expect(po.supplierController.text, 'ABC Pharma');
      await tester.ensureVisible(find.text('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(po.supplierController.text, isEmpty);
    });
  });
}
