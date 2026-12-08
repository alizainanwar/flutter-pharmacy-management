import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/admin_controller.dart';
import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/controllers/reports_controller.dart';
import 'package:flutter_pharmacy_management/controllers/shop_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/invoice.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/report_detail.dart';
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/models/shop_report.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/screens/reports_screen.dart';
import 'package:flutter_pharmacy_management/screens/shop_report_detail_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';

/// Reports item detail: what went to each shop and what was
/// bought from each supplier, in the picked period — the pure
/// groupings, the controller state, and both screens.
void main() {
  late ReportsController reports;
  late InventoryController inventory;
  late TransferController transfer;
  late ShopController shops;

  const ahmad = Shop(id: 's1', name: 'Ahmad Store');
  const aliMed = Shop(id: 's2', name: 'Ali Medical Store');

  const panadol = Product(id: 'p1', name: 'Panadol', costPrice: 30, sellPrice: 50);
  const amox = Product(id: 'p2', name: 'Amoxicillin', costPrice: 80, sellPrice: 100);

  final day1Early = DateTime(2025, 12, 6, 8, 0);
  final day1Morning = DateTime(2025, 12, 6, 9, 0);
  final day1Late = DateTime(2025, 12, 6, 11, 0);
  final day1Noon = DateTime(2025, 12, 6, 12, 0);
  final day2 = DateTime(2025, 12, 7, 11, 0);
  final lastYear = DateTime(2025, 1, 15, 9, 0);

  StockMovement move({
    required String id,
    required String productId,
    required String type,
    required int quantity,
    required double price,
    String shopId = '',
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
      shopId: shopId,
      supplier: supplier,
      createdAt: createdAt,
      batchNo: batchNo,
    );
  }

  List<StockMovement> sampleMovements() => [
    // Transfers out to the shops.
    move(id: 't1', productId: 'p1', type: 'transfer', quantity: 10, price: 50, shopId: 's1', createdAt: day1Morning, batchNo: 'B1'),
    move(id: 't2', productId: 'p2', type: 'transfer', quantity: 5, price: 100, shopId: 's1', createdAt: day1Late),
    move(id: 't3', productId: 'p1', type: 'transfer', quantity: 4, price: 50, shopId: 's2', createdAt: day1Noon),
    move(id: 't4', productId: 'p1', type: 'transfer', quantity: 2, price: 50, shopId: 's1', createdAt: day2),
    move(id: 't5', productId: 'p1', type: 'transfer', quantity: 3, price: 50, shopId: 's1', createdAt: lastYear),
    move(id: 't6', productId: 'p1', type: 'transfer', quantity: 1, price: 50, shopId: 's1'),
    // An old 'out' sale has no destination shop.
    move(id: 'o1', productId: 'p1', type: 'out', quantity: 1, price: 50, createdAt: day1Morning),
    // Stock-ins from the suppliers.
    move(id: 'n1', productId: 'p1', type: 'in', quantity: 100, price: 30, supplier: 'MedSupply', createdAt: day1Morning),
    move(id: 'n2', productId: 'p2', type: 'in', quantity: 20, price: 80, supplier: 'MedSupply', createdAt: day2),
    move(id: 'n3', productId: 'p1', type: 'in', quantity: 50, price: 28, supplier: 'HealthCorp', createdAt: day1Early),
    move(id: 'n4', productId: 'p1', type: 'in', quantity: 10, price: 30, supplier: 'MedSupply', createdAt: lastYear),
    move(id: 'n5', productId: 'p1', type: 'in', quantity: 5, price: 30, createdAt: day1Morning),
    move(id: 'n6', productId: 'p2', type: 'in', quantity: 3, price: 80, supplier: 'MedSupply'),
  ];

  List<Invoice> sampleInvoices() => [
    Invoice(id: 'i1', invoiceNumber: 'INV-20251206-0001', shopId: 's1', total: 1400, createdAt: day1Morning),
    Invoice(id: 'i2', invoiceNumber: 'INV-20251206-0002', shopId: 's2', total: 830, createdAt: day1Morning, paymentStatus: 'paid'),
    Invoice(id: 'i3', invoiceNumber: 'INV-20251207-0001', shopId: 's1', total: 500, createdAt: day2),
    Invoice(id: 'i4', invoiceNumber: 'INV-20250115-0001', shopId: 's1', total: 200, createdAt: lastYear),
  ];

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
    reports = Get.put(ReportsController());
    Get.put(NavController());
    inventory.products.assignAll([panadol, amox]);
    inventory.movements.assignAll(sampleMovements());
    shops.shops.assignAll([ahmad, aliMed]);
    transfer.invoices.assignAll(sampleInvoices());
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

  group('dateInReportPeriod', () {
    test('day matches only that calendar day', () {
      expect(dateInReportPeriod(day1Morning, ReportPeriod.day, DateTime(2025, 12, 6, 23, 59)), isTrue);
      expect(dateInReportPeriod(day2, ReportPeriod.day, DateTime(2025, 12, 6)), isFalse);
    });

    test('month matches the same month and year', () {
      expect(dateInReportPeriod(day2, ReportPeriod.month, DateTime(2025, 12, 1)), isTrue);
      expect(dateInReportPeriod(lastYear, ReportPeriod.month, DateTime(2025, 12, 1)), isFalse);
    });

    test('year matches the same year', () {
      expect(dateInReportPeriod(lastYear, ReportPeriod.year, DateTime(2025, 12, 8)), isTrue);
      expect(dateInReportPeriod(DateTime(2024, 6, 1), ReportPeriod.year, DateTime(2025, 12, 8)), isFalse);
    });

    test('custom matches the picked day, nothing without it', () {
      expect(dateInReportPeriod(day1Morning, ReportPeriod.custom, DateTime(2026, 12, 8), DateTime(2025, 12, 6)), isTrue);
      expect(dateInReportPeriod(day2, ReportPeriod.custom, DateTime(2026, 12, 8), DateTime(2025, 12, 6)), isFalse);
      expect(dateInReportPeriod(day1Morning, ReportPeriod.custom, DateTime(2026, 12, 8)), isFalse);
      expect(dateInReportPeriod(null, ReportPeriod.custom, DateTime(2026, 12, 8), DateTime(2025, 12, 6)), isFalse);
      expect(dateInReportPeriod(null, ReportPeriod.month, DateTime(2025, 12, 8)), isFalse);
    });
  });

  group('sentItemsForShop', () {
    test('one picked day, newest first, only that shop', () {
      final out = sentItemsForShop(
        movements: sampleMovements(),
        shopId: 's1',
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 12, 6),
      );
      expect(out.map((m) => m.id), ['t2', 't1']);
    });

    test('last year works from a picked date', () {
      final out = sentItemsForShop(
        movements: sampleMovements(),
        shopId: 's1',
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 1, 15),
      );
      expect(out.map((m) => m.id), ['t5']);
    });

    test('month and year widen the window', () {
      final month = sentItemsForShop(
        movements: sampleMovements(),
        shopId: 's1',
        period: ReportPeriod.month,
        now: DateTime(2025, 12, 20),
      );
      expect(month.map((m) => m.id), ['t4', 't2', 't1']);
      final year = sentItemsForShop(
        movements: sampleMovements(),
        shopId: 's1',
        period: ReportPeriod.year,
        now: DateTime(2025, 12, 20),
      );
      expect(year.map((m) => m.id), ['t4', 't2', 't1', 't5']);
    });

    test('stock-ins, old sales and dateless moves never count', () {
      final out = sentItemsForShop(
        movements: sampleMovements(),
        shopId: 's1',
        period: ReportPeriod.year,
        now: DateTime(2025, 12, 20),
      );
      expect(out.map((m) => m.id), isNot(contains('n1')));
      expect(out.map((m) => m.id), isNot(contains('o1')));
      expect(out.map((m) => m.id), isNot(contains('t6')));
      expect(out, hasLength(4));
    });
  });

  group('supplierPurchasesInPeriod', () {
    test('one picked day, grouped by supplier', () {
      final out = supplierPurchasesInPeriod(
        movements: sampleMovements(),
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 12, 6),
      );
      expect(out.map((s) => s.name), ['MedSupply', 'HealthCorp']);
      expect(out.first.purchaseCount, 1);
      expect(out.first.totalQuantity, 100);
      expect(out.first.totalSpent, 3000);
      expect(out.last.totalQuantity, 50);
      expect(out.last.totalSpent, 1400);
    });

    test('month sums every purchase of the month', () {
      final out = supplierPurchasesInPeriod(
        movements: sampleMovements(),
        period: ReportPeriod.month,
        now: DateTime(2025, 12, 20),
      );
      expect(out.map((s) => s.name), ['MedSupply', 'HealthCorp']);
      expect(out.first.purchaseCount, 2);
      expect(out.first.totalQuantity, 120);
      expect(out.first.totalSpent, 4600);
    });

    test('last year and empty supplier are left out of the day', () {
      final out = supplierPurchasesInPeriod(
        movements: sampleMovements(),
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 1, 15),
      );
      expect(out.map((s) => s.name), ['MedSupply']);
      expect(out.first.totalQuantity, 10);
      expect(out.first.totalSpent, 300);
    });
  });

  group('purchasesForSupplier', () {
    test('one day, newest first', () {
      final out = purchasesForSupplier(
        movements: sampleMovements(),
        supplier: 'MedSupply',
        period: ReportPeriod.month,
        now: DateTime(2025, 12, 20),
      );
      expect(out.map((m) => m.id), ['n2', 'n1']);
      final day = purchasesForSupplier(
        movements: sampleMovements(),
        supplier: 'MedSupply',
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 12, 6),
      );
      expect(day.map((m) => m.id), ['n1']);
    });

    test('unknown supplier is empty', () {
      expect(
        purchasesForSupplier(
          movements: sampleMovements(),
          supplier: 'Nobody',
          period: ReportPeriod.year,
          now: DateTime(2025, 12, 20),
        ),
        isEmpty,
      );
    });
  });

  group('reportPeriodLabel', () {
    test('reads the period in words', () {
      expect(reportPeriodLabel(ReportPeriod.day, null), 'today');
      expect(reportPeriodLabel(ReportPeriod.month, null), 'this month');
      expect(reportPeriodLabel(ReportPeriod.year, null), 'this year');
      expect(
        reportPeriodLabel(ReportPeriod.custom, DateTime(2025, 12, 6)),
        '6 Dec 2025',
      );
      expect(reportPeriodLabel(ReportPeriod.custom, null), 'the picked day');
    });
  });

  group('ReportsController detail', () {
    test('sent items and purchases follow the picked day', () {
      reports.selectDate(DateTime(2025, 12, 6));
      expect(reports.sentItemsFor('s1').map((m) => m.id), ['t2', 't1']);
      expect(
        reports.purchaseSummaries.map((s) => s.name),
        ['MedSupply', 'HealthCorp'],
      );
      expect(reports.purchasesFor('MedSupply').map((m) => m.id), ['n1']);
      expect(reports.purchasesFor('HealthCorp').map((m) => m.id), ['n3']);
    });

    test('changing the period changes the detail too', () {
      reports.selectDate(DateTime(2025, 12, 6));
      expect(reports.sentItemsFor('s1'), hasLength(2));
      reports.selectPeriod(ReportPeriod.month);
      // Month is measured against today (Dec 2026), so the
      // Dec 2025 movements fall outside it.
      expect(reports.sentItemsFor('s1'), isEmpty);
      expect(reports.purchaseSummaries, isEmpty);
    });

    test('expanded supplier toggles open and closed', () {
      expect(reports.expandedPurchaseSupplier.value, isNull);
      reports.togglePurchaseSupplier('MedSupply');
      expect(reports.expandedPurchaseSupplier.value, 'MedSupply');
      reports.togglePurchaseSupplier('MedSupply');
      expect(reports.expandedPurchaseSupplier.value, isNull);
      reports.togglePurchaseSupplier('HealthCorp');
      reports.togglePurchaseSupplier('MedSupply');
      expect(reports.expandedPurchaseSupplier.value, 'MedSupply');
    });
  });

  group('screens', () {
    testWidgets('Reports shows Purchases, tap expands items',
        (tester) async {
      reports.selectDate(DateTime(2025, 12, 6));
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 360,
        height: 1400,
      );
      expect(find.text('Purchases Report'), findsOneWidget);
      expect(find.text('MedSupply'), findsOneWidget);
      expect(find.text('HealthCorp'), findsOneWidget);
      expect(find.text('Rs 3000'), findsOneWidget);
      expect(find.textContaining('Panadol'), findsNothing);
      await tester.ensureVisible(find.text('MedSupply'));
      await tester.tap(find.text('MedSupply'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Panadol'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Reports purchases expand at desktop width',
        (tester) async {
      reports.selectDate(DateTime(2025, 12, 6));
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 1280,
        height: 1000,
      );
      await tester.ensureVisible(find.text('HealthCorp'));
      await tester.tap(find.text('HealthCorp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Panadol'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping a shop card opens its sent items',
        (tester) async {
      reports.selectDate(DateTime(2025, 12, 6));
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 360,
        height: 1400,
      );
      await tester.ensureVisible(find.text('Ahmad Store'));
      await tester.tap(find.text('Ahmad Store'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Items sent'), findsOneWidget);
      expect(find.text('Rs 1000'), findsOneWidget);
      expect(find.textContaining('Panadol'), findsOneWidget);
      expect(find.textContaining('Amoxicillin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Shop detail at desktop width, no overflow',
        (tester) async {
      reports.selectDate(DateTime(2025, 12, 6));
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 1280,
        height: 1000,
      );
      await tester.ensureVisible(find.text('Ali Medical Store'));
      await tester.tap(find.text('Ali Medical Store'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Items sent'), findsOneWidget);
      // Rs 200 twice: the summary total and the one item's amount.
      expect(find.text('Rs 200'), findsNWidgets(2));
      expect(find.textContaining('Panadol'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
