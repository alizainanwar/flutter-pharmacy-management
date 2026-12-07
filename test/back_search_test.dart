import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/screens/main_screen.dart';
import 'package:flutter_pharmacy_management/screens/products_screen.dart';
import 'package:flutter_pharmacy_management/screens/shops_screen.dart';
import 'package:flutter_pharmacy_management/screens/transfer_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';

/// Back navigation, live search and the searchable shop picker.
///
/// 1. Back: NavController keeps a history of visited sections;
///    select() pushes the current section, goBack() pops to it,
///    and the top bar shows a back arrow whenever there is
///    somewhere to go back to (never on Dashboard).
/// 2. Search: Products and Shops filter live by the typed text
///    (name + category / name + address, case-insensitive).
/// 3. Shop picker: typing on the Transfer screen filters the
///    shops by name; tapping one selects it.
void main() {
  late NavController nav;
  late InventoryController inventory;
  late ShopController shops;
  late TransferController transfer;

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
  const amoxicillin = Product(
    id: 'p2',
    name: 'Amoxicillin',
    category: 'Capsule',
    unit: 'strip',
    costPrice: 60,
    sellPrice: 80,
    stockQuantity: 30,
    minStock: 5,
  );
  const aliShop = Shop(
    id: 's1',
    name: 'Ali Medical Store',
    address: 'Jalalpur',
    phone: '03001234567',
  );
  const cityShop = Shop(
    id: 's2',
    name: 'City Pharmacy',
    address: 'Lahore',
    phone: '03007654321',
  );

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller load is a no-op and nothing hits Supabase.
    Get.put(SupabaseService());
    Get.put(AuthController());
    inventory = Get.put(InventoryController());
    shops = Get.put(ShopController());
    transfer = Get.put(TransferController());
    Get.put(AdminController());
    nav = Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  group('back navigation history', () {
    test('starts on Dashboard with nowhere to go back to', () {
      expect(nav.selectedIndex.value, 0);
      expect(nav.canGoBack, isFalse);
      expect(nav.goBack(), isFalse);
      expect(nav.selectedIndex.value, 0);
    });

    test('select pushes the current section, goBack pops to it', () {
      nav.select(1); // Medicines
      expect(nav.canGoBack, isTrue);
      nav.select(2); // Sales
      expect(nav.selectedIndex.value, 2);
      expect(nav.goBack(), isTrue);
      expect(nav.selectedIndex.value, 1);
      expect(nav.canGoBack, isTrue);
      expect(nav.goBack(), isTrue);
      expect(nav.selectedIndex.value, 0);
      expect(nav.canGoBack, isFalse);
      expect(nav.goBack(), isFalse);
    });

    test('selecting the same section twice pushes no history', () {
      nav.select(4); // Shops
      expect(nav.history.length, 1);
      nav.select(4); // again — refresh only, no new entry
      expect(nav.history.length, 1);
      expect(nav.goBack(), isTrue);
      expect(nav.selectedIndex.value, 0);
    });

    testWidgets('back arrow appears on Medicines, hidden on Dashboard', (
      tester,
    ) async {
      await tester.pumpWidget(
        const GetMaterialApp(home: MainScreen()),
      );
      await tester.pump();
      // Dashboard: no back arrow, but the sidebar toggle is there.
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      nav.select(1); // Medicines
      await tester.pump();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      // Tapping it goes back to the Dashboard.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      expect(nav.selectedIndex.value, 0);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });
  });

  group('product search', () {
    test('filters by name, case-insensitive', () {
      inventory.products.assignAll([panadol, amoxicillin]);
      inventory.searchQuery.value = 'panadol';
      expect(inventory.filteredProducts.map((p) => p.id), ['p1']);
      inventory.searchQuery.value = 'PANADOL';
      expect(inventory.filteredProducts.map((p) => p.id), ['p1']);
    });

    test('also matches category, empty query shows everything', () {
      inventory.products.assignAll([panadol, amoxicillin]);
      inventory.searchQuery.value = 'capsule';
      expect(inventory.filteredProducts.map((p) => p.id), ['p2']);
      inventory.searchQuery.value = 'zzz';
      expect(inventory.filteredProducts, isEmpty);
      inventory.searchQuery.value = '';
      expect(inventory.filteredProducts.length, 2);
    });

    testWidgets('typing in the search field filters the list live', (
      tester,
    ) async {
      inventory.products.assignAll([panadol, amoxicillin]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ProductsScreen())),
      );
      await tester.pump();
      expect(find.text('Panadol'), findsOneWidget);
      expect(find.text('Amoxicillin'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'amox',
      );
      await tester.pump();
      expect(find.text('Panadol'), findsNothing);
      expect(find.text('Amoxicillin'), findsOneWidget);
      // No match at all shows the "not found" empty state.
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No products found'), findsOneWidget);
    });
  });

  group('shop search', () {
    test('filters by name or address, case-insensitive', () {
      shops.shops.assignAll([aliShop, cityShop]);
      shops.searchQuery.value = 'ali';
      expect(shops.filteredShops.map((s) => s.id), ['s1']);
      shops.searchQuery.value = 'LAHORE';
      expect(shops.filteredShops.map((s) => s.id), ['s2']);
      shops.searchQuery.value = 'zzz';
      expect(shops.filteredShops, isEmpty);
      shops.searchQuery.value = '';
      expect(shops.filteredShops.length, 2);
    });

    testWidgets('typing in the search field filters the shop list', (
      tester,
    ) async {
      shops.shops.assignAll([aliShop, cityShop]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ShopsScreen())),
      );
      await tester.pump();
      expect(find.text('Ali Medical Store'), findsOneWidget);
      expect(find.text('City Pharmacy'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'city');
      await tester.pump();
      expect(find.text('Ali Medical Store'), findsNothing);
      expect(find.text('City Pharmacy'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No shops found'), findsOneWidget);
    });
  });

  group('transfer shop picker', () {
    testWidgets('typing filters the shops, tapping one selects it', (
      tester,
    ) async {
      shops.shops.assignAll([aliShop, cityShop]);
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TransferScreen())),
      );
      await tester.pump();
      final field = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText == 'Type to find a shop',
      );
      expect(field, findsOneWidget);
      expect(transfer.selectedShopId.value, isNull);
      await tester.tap(field);
      await tester.enterText(field, 'ali');
      await tester.pump();
      // Only the matching shop is offered; the other is hidden.
      expect(find.text('Ali Medical Store'), findsOneWidget);
      expect(find.text('City Pharmacy'), findsNothing);
      await tester.tap(find.text('Ali Medical Store'));
      await tester.pump();
      expect(transfer.selectedShopId.value, 's1');
    });

    testWidgets('a word matching no shop shows "No matching shop"', (
      tester,
    ) async {
      shops.shops.assignAll([aliShop, cityShop]);
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TransferScreen())),
      );
      await tester.pump();
      final field = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText == 'Type to find a shop',
      );
      await tester.tap(field);
      await tester.enterText(field, 'zzz');
      await tester.pump();
      expect(find.text('No matching shop'), findsOneWidget);
      expect(transfer.selectedShopId.value, isNull);
    });
  });
}
