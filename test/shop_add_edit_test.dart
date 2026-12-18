import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/screens/edit_shop_screen.dart';
import 'package:flutter_pharmacy_management/screens/main_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';

/// Add Shop + edit shops.
///
/// 1. The Shops section has an always-visible "Add Shop" button
///    in the top bar (like Products has "Add New") — even when
///    shops already exist — and it opens the Add Shop screen.
/// 2. Every shop card has a pencil button that opens an edit
///    screen prefilled with that shop's name, address and phone;
///    saving with an empty name is refused.
/// 3. updateShop refuses to run without a connection or a name.
void main() {
  late NavController nav;
  late ShopController shops;

  const aliShop = Shop(
    id: 's1',
    name: 'Ali Medical Store',
    address: 'Jalalpur',
    phone: '03001234567',
  );

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller load is a no-op and nothing hits Supabase.
    Get.put(SupabaseService());
    Get.put(AuthController());
    Get.put(InventoryController());
    shops = Get.put(ShopController());
    Get.put(TransferController());
    Get.put(AdminController());
    nav = Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  /// Pump MainScreen at desktop width and step time forward.
  /// pumpAndSettle cannot be used: the dashboard's Overview
  /// auto-scroll timer never settles.
  Future<void> pumpWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const GetMaterialApp(home: MainScreen()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> step(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 100));
  }

  test('updateShop returns false without a connection', () async {
    expect(
      await shops.updateShop(aliShop, name: 'New Name'),
      isFalse,
    );
  });

  test('updateShop returns false with an empty name', () async {
    expect(await shops.updateShop(aliShop, name: '   '), isFalse);
  });

  testWidgets(
    'Shops section shows a top-bar "Add Shop" button even with shops',
    (tester) async {
      shops.shops.assignAll([aliShop]);
      await pumpWide(tester);
      // Dashboard first: the top bar says "Add New", no Add Shop.
      expect(find.text('Add New'), findsOneWidget);
      expect(find.text('Add Shop'), findsNothing);
      nav.select(4); // Shops
      await step(tester);
      // The in-screen "Add a shop" button is there too, but the
      // top-bar button is the always-visible one: exact label.
      expect(find.text('Add Shop'), findsOneWidget);
      expect(find.text('Add a shop'), findsOneWidget);
      // Tapping it opens the Add Shop screen.
      await tester.tap(find.text('Add Shop'));
      await step(tester);
      expect(find.text('New Shop'), findsOneWidget);
    },
  );

  testWidgets(
    'Products section keeps the "Add New" top-bar button',
    (tester) async {
      await pumpWide(tester);
      nav.select(1); // Medicines
      await step(tester);
      expect(find.text('Add New'), findsOneWidget);
      expect(find.text('Add Shop'), findsNothing);
    },
  );

  testWidgets(
    'pencil on a shop card opens the edit screen prefilled',
    (tester) async {
      shops.shops.assignAll([aliShop]);
      await pumpWide(tester);
      nav.select(4); // Shops
      await step(tester);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await step(tester);
      expect(find.text('Edit Shop'), findsOneWidget);
      // Fields are prefilled with the shop's current details.
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields.map((f) => f.controller?.text).toList(), [
        'Ali Medical Store',
        'Jalalpur',
        '03001234567',
      ]);
    },
  );

  testWidgets(
    'edit screen refuses an empty shop name',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(home: EditShopScreen(shop: aliShop)),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, '');
      await tester.tap(find.text('Save Changes'));
      await tester.pump();
      expect(find.text('Enter a shop name.'), findsOneWidget);
    },
  );
}
