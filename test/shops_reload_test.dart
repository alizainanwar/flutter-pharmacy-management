import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/screens/transfer_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';
import 'package:flutter_pharmacy_management/widgets/app_shell.dart';

/// Stale-shops regression: the shop list used to load only once
/// in ShopController.onInit, and the top-bar refresh only reloaded
/// products + movements — so a shop added after app start never
/// appeared on Transfers/Shops until the whole app restarted.
/// These tests prove the list now re-fetches on navigation and
/// on refresh, and that Transfers shows a spinner (not the
/// "No shops yet" empty state) while the list is still loading.
class _CountingShopController extends ShopController {
  int loadCount = 0;

  @override
  Future<void> loadShops() async {
    loadCount++;
  }
}

void main() {
  late _CountingShopController shops;
  late NavController nav;

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller load is a no-op; the counting shop controller
    // records each loadShops call instead of hitting Supabase.
    Get.put(SupabaseService());
    Get.put(AuthController());
    Get.put(InventoryController());
    shops =
        Get.put<ShopController>(_CountingShopController())
            as _CountingShopController;
    Get.put(TransferController());
    Get.put(AdminController());
    nav = Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  test('selecting Transfers reloads the shop list', () {
    // 1 load from onInit at registration.
    expect(shops.loadCount, 1);
    nav.select(6);
    expect(nav.selectedIndex.value, 6);
    expect(shops.loadCount, 2);
  });

  test('selecting Shops reloads the shop list', () {
    expect(shops.loadCount, 1);
    nav.select(4);
    expect(nav.selectedIndex.value, 4);
    expect(shops.loadCount, 2);
  });

  test('selecting another section does not reload shops', () {
    expect(shops.loadCount, 1);
    nav.select(1);
    expect(nav.selectedIndex.value, 1);
    expect(shops.loadCount, 1);
  });

  testWidgets(
    'TransferScreen shows a spinner while shops load, not "No shops yet"',
    (tester) async {
      shops.isLoading.value = true;
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: TransferScreen()),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('No shops yet'), findsNothing);

      shops.isLoading.value = false;
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('No shops yet'), findsOneWidget);
    },
  );

  testWidgets('top-bar refresh button reloads shops', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      const GetMaterialApp(
        home: AppShell(title: 'Transfers', child: Text('content')),
      ),
    );
    await tester.pump();
    expect(shops.loadCount, 1);
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();
    expect(shops.loadCount, 2);
    expect(tester.takeException(), isNull);
  });
}
