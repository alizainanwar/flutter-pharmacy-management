import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/screens/edit_stock_screen.dart';
import 'package:flutter_pharmacy_management/screens/product_detail_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';

/// Merge Products/Stock into one Medicines screen + edit old
/// stock entries. Products and Stock showed the same list, so
/// the Stock screen is gone and the sidebar entry is now
/// "Medicines"; old stock-in entries can be corrected from
/// the Stock History pencil on Product Detail.
void main() {
  late AuthController auth;
  late InventoryController inventory;
  late NavController nav;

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

  const stockIn = StockMovement(
    id: 'm1',
    productId: 'p1',
    type: 'in',
    quantity: 50,
    price: 100,
    supplier: 'ABC Pharma',
    batchNo: 'B-2026-118',
    expiryDate: null,
    packSize: '10 tablets',
    createdAt: null,
  );

  StockMovement stockInWithExpiry() => StockMovement(
    id: 'm1',
    productId: 'p1',
    type: 'in',
    quantity: 50,
    price: 100,
    supplier: 'ABC Pharma',
    batchNo: 'B-2026-118',
    expiryDate: DateTime(2027, 6, 15),
    packSize: '10 tablets',
    createdAt: DateTime(2026, 12, 6),
  );

  const transferOut = StockMovement(
    id: 'm2',
    productId: 'p1',
    type: 'transfer',
    quantity: 5,
    price: 120,
    shopId: 's1',
    createdAt: null,
  );

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller call is a no-op and nothing hits Supabase.
    Get.put(SupabaseService());
    auth = Get.put(AuthController());
    inventory = Get.put(InventoryController());
    nav = Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  group('merged Medicines nav', () {
    test('one screen: no Stock entry, sidebar says Medicines', () {
      // Day 5 added Suppliers (9) and Purchase Order (10).
      expect(NavController.labels.length, 11);
      expect(NavController.labels, isNot(contains('Stock')));
      expect(NavController.labels[1], 'Medicines');
      expect(NavController.labels[2], 'Sales');
      expect(NavController.labels[4], 'Shops');
      expect(NavController.labels[6], 'Transfers');
      expect(NavController.labels[9], 'Suppliers');
      expect(NavController.labels[10], 'Purchase Order');
      expect(NavController.approvalsIndex, 8);
      // Day 5: Purchase Order is staff-restricted too (it writes
      // stock); Suppliers history stays open to staff.
      expect(NavController.staffRestrictedIndices, {5, 6, 7, 8, 10});
    });

    test('staff can open Medicines but not Reports/Transfers', () {
      auth.role.value = 'staff';
      expect(nav.canOpen(1), isTrue);
      expect(nav.canOpen(5), isFalse);
      expect(nav.canOpen(6), isFalse);
      expect(nav.canOpen(7), isFalse);
      expect(nav.canOpen(8), isFalse);
    });
  });

  group('updateMovement guards', () {
    test('refuses without a connection', () async {
      expect(await inventory.updateMovement(stockIn, quantity: 40), isFalse);
    });

    test('refuses for staff', () async {
      auth.role.value = 'staff';
      expect(inventory.staffWriteBlocked, isTrue);
      expect(await inventory.updateMovement(stockIn, quantity: 40), isFalse);
    });

    test('refuses a bad quantity or a negative cost', () async {
      expect(await inventory.updateMovement(stockIn, quantity: 0), isFalse);
      expect(
        await inventory.updateMovement(stockIn, quantity: -5),
        isFalse,
      );
      expect(
        await inventory.updateMovement(stockIn, quantity: 10, cost: -1),
        isFalse,
      );
    });

    test('refuses transfer/out movements — only stock-in is editable', () async {
      expect(
        await inventory.updateMovement(transferOut, quantity: 4),
        isFalse,
      );
      const saleOut = StockMovement(
        id: 'm3',
        productId: 'p1',
        type: 'out',
        quantity: 5,
        price: 120,
      );
      expect(await inventory.updateMovement(saleOut, quantity: 4), isFalse);
    });
  });

  group('edit stock screen', () {
    testWidgets('prefills the entry values', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(home: EditStockScreen(movement: stockInWithExpiry())),
      );
      await tester.pump();
      expect(find.text('Edit Stock'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('ABC Pharma'), findsOneWidget);
      expect(find.text('B-2026-118'), findsOneWidget);
      expect(find.text('10 tablets'), findsOneWidget);
      expect(find.text('Expiry: 15-06-2027'), findsOneWidget);
    });

    testWidgets('refuses a quantity of 0', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(home: EditStockScreen(movement: stockIn)),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, '0');
      await tester.tap(find.text('Save Changes'));
      await tester.pump();
      expect(find.text('Enter a quantity above 0.'), findsOneWidget);
    });
  });

  group('stock history pencil', () {
    testWidgets('admin sees a pencil on stock-in rows', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      inventory.movements.assignAll([stockIn]);
      await tester.pumpWidget(
        GetMaterialApp(home: ProductDetailScreen(product: panadol)),
      );
      await tester.pump();
      // AppBar pencil (edit product) + history pencil (edit stock).
      expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));
      // Tapping the history pencil opens the edit stock screen.
      // (By tooltip: in a Scaffold the AppBar icon sorts after
      // the body icon, so .last would tap the wrong pencil.)
      await tester.tap(find.byTooltip('Edit stock entry'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Stock Entry'), findsOneWidget);
    });

    testWidgets('no pencil on transfer rows', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      inventory.movements.assignAll([transferOut]);
      await tester.pumpWidget(
        GetMaterialApp(home: ProductDetailScreen(product: panadol)),
      );
      await tester.pump();
      // Only the AppBar pencil (edit product).
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('staff see no pencil at all', (tester) async {
      auth.role.value = 'staff';
      inventory.products.assignAll([panadol]);
      inventory.movements.assignAll([stockIn]);
      await tester.pumpWidget(
        GetMaterialApp(home: ProductDetailScreen(product: panadol)),
      );
      await tester.pump();
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });
  });
}
