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
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/models/shop_report.dart';
import 'package:flutter_pharmacy_management/screens/invoices_screen.dart';
import 'package:flutter_pharmacy_management/screens/reports_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';
import 'package:flutter_pharmacy_management/widgets/date_filter_chip.dart';

/// Reports date picker + Invoices search and date filter:
/// the custom-day report aggregation, the invoice filter
/// (shop name / invoice number / one day), the controller
/// state, and both screens with the new controls.
void main() {
  late ReportsController reports;
  late TransferController transfer;
  late ShopController shops;

  const ahmad = Shop(id: 's1', name: 'Ahmad Store');
  const aliMed = Shop(id: 's2', name: 'Ali Medical Store');

  Invoice invoice({
    required String id,
    required String number,
    required String shopId,
    required double total,
    DateTime? createdAt,
    String paymentStatus = 'pending',
  }) {
    return Invoice(
      id: id,
      invoiceNumber: number,
      shopId: shopId,
      total: total,
      createdAt: createdAt,
      paymentStatus: paymentStatus,
    );
  }

  final day1 = DateTime(2025, 12, 6, 10, 30);
  final day2 = DateTime(2025, 12, 7, 11, 0);
  final lastYear = DateTime(2025, 1, 15, 9, 0);

  List<Invoice> sampleInvoices() => [
    invoice(
      id: 'i1',
      number: 'INV-20251206-0001',
      shopId: 's1',
      total: 1400,
      createdAt: day1,
    ),
    invoice(
      id: 'i2',
      number: 'INV-20251206-0002',
      shopId: 's2',
      total: 830,
      createdAt: day1,
      paymentStatus: 'paid',
    ),
    invoice(
      id: 'i3',
      number: 'INV-20251207-0001',
      shopId: 's1',
      total: 500,
      createdAt: day2,
    ),
    invoice(
      id: 'i4',
      number: 'INV-20250115-0001',
      shopId: 's1',
      total: 200,
      createdAt: lastYear,
    ),
  ];

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so every real
    // controller load is a no-op and nothing hits Supabase.
    Get.put(SupabaseService());
    Get.put(AuthController());
    Get.put(InventoryController());
    shops = Get.put(ShopController());
    transfer = Get.put(TransferController());
    Get.put(AdminController());
    reports = Get.put(ReportsController());
    Get.put(NavController());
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

  group('custom-day report', () {
    test('only the picked day counts, even last year', () {
      final rows = buildShopReports(
        invoices: sampleInvoices(),
        shops: [ahmad, aliMed],
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 1, 15),
      );
      expect(rows.length, 1);
      expect(rows.first.shopName, 'Ahmad Store');
      expect(rows.first.stockValue, 200);
      expect(rows.first.pending, 200);
    });

    test('same day across shops, other days excluded', () {
      final rows = buildShopReports(
        invoices: sampleInvoices(),
        shops: [ahmad, aliMed],
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
        selectedDate: DateTime(2025, 12, 6),
      );
      expect(rows.length, 2);
      expect(rows.first.shopName, 'Ahmad Store');
      expect(rows.first.stockValue, 1400);
      expect(rows.first.pending, 1400);
      expect(rows.last.shopName, 'Ali Medical Store');
      expect(rows.last.paid, 830);
    });

    test('custom with no date matches nothing', () {
      final rows = buildShopReports(
        invoices: sampleInvoices(),
        shops: [ahmad, aliMed],
        period: ReportPeriod.custom,
        now: DateTime(2026, 12, 8),
      );
      expect(rows, isEmpty);
    });

    test('day/month/year periods still ignore the picked date', () {
      final rows = buildShopReports(
        invoices: sampleInvoices(),
        shops: [ahmad, aliMed],
        period: ReportPeriod.month,
        now: DateTime(2025, 12, 20),
        selectedDate: DateTime(2025, 1, 15),
      );
      expect(rows.length, 2);
      expect(rows.first.stockValue, 1900);
    });
  });

  group('ReportsController date picking', () {
    test('selectDate stores the day at midnight and picks custom', () {
      reports.selectDate(DateTime(2025, 12, 6, 15, 45));
      expect(reports.period.value, ReportPeriod.custom);
      expect(reports.selectedDate.value, DateTime(2025, 12, 6));
      final rows = reports.rows;
      expect(rows.length, 2);
      expect(rows.first.stockValue, 1400);
    });

    test('selectPeriod drops the picked date again', () {
      reports.selectDate(DateTime(2025, 12, 6));
      reports.selectPeriod(ReportPeriod.month);
      expect(reports.selectedDate.value, isNull);
      expect(reports.period.value, ReportPeriod.month);
    });
  });

  group('filterInvoices', () {
    final names = {'s1': 'Ahmad Store', 's2': 'Ali Medical Store'};

    test('empty query and no date returns everything in order', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: '',
        shopNames: names,
      );
      expect(out.map((i) => i.id), ['i1', 'i2', 'i3', 'i4']);
    });

    test('matches shop name, case-insensitive', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: 'AHMAD',
        shopNames: names,
      );
      expect(out.map((i) => i.id), ['i1', 'i3', 'i4']);
    });

    test('matches invoice number, partial', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: '0002',
        shopNames: names,
      );
      expect(out.map((i) => i.id), ['i2']);
    });

    test('date keeps only that day', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: '',
        shopNames: names,
        date: DateTime(2025, 12, 6),
      );
      expect(out.map((i) => i.id), ['i1', 'i2']);
    });

    test('date and query combine', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: 'ali medical',
        shopNames: names,
        date: DateTime(2025, 12, 6),
      );
      expect(out.map((i) => i.id), ['i2']);
    });

    test('dateless invoice is excluded by a date filter', () {
      final withDateless = [
        ...sampleInvoices(),
        invoice(
          id: 'i5',
          number: 'INV-XXXX-0001',
          shopId: 's1',
          total: 99,
        ),
      ];
      final out = filterInvoices(
        invoices: withDateless,
        query: '',
        shopNames: names,
        date: DateTime(2025, 12, 6),
      );
      expect(out.map((i) => i.id), ['i1', 'i2']);
    });

    test('no match returns an empty list', () {
      final out = filterInvoices(
        invoices: sampleInvoices(),
        query: 'no such shop',
        shopNames: names,
      );
      expect(out, isEmpty);
    });
  });

  group('TransferController invoice filters', () {
    test('search and date filter the live list', () {
      transfer.invoiceSearchQuery.value = 'ahmad';
      expect(
        transfer.filteredInvoices.map((i) => i.id),
        ['i1', 'i3', 'i4'],
      );
      transfer.invoiceDate.value = DateTime(2025, 12, 6);
      expect(
        transfer.filteredInvoices.map((i) => i.id),
        ['i1'],
      );
      transfer.clearInvoiceDate();
      expect(transfer.invoiceDate.value, isNull);
      expect(transfer.filteredInvoices.length, 3);
    });
  });

  group('formatDayLabel', () {
    test('reads like 12 Dec 2025', () {
      expect(formatDayLabel(DateTime(2025, 12, 6)), '6 Dec 2025');
      expect(formatDayLabel(DateTime(2024, 1, 1)), '1 Jan 2024');
    });
  });

  group('screens', () {
    testWidgets('Reports shows the calendar chip, no overflow',
        (tester) async {
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 360,
        height: 1200,
      );
      expect(find.text('Pick a date'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsWidgets);
    });

    testWidgets('Reports calendar chip picks a day', (tester) async {
      await pumpAt(
        tester,
        const ReportsScreen(),
        width: 1280,
        height: 900,
      );
      await tester.tap(find.text('Pick a date'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(reports.period.value, ReportPeriod.custom);
      expect(reports.selectedDate.value, isNotNull);
      expect(find.text('Pick a date'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Invoices shows search and calendar, no overflow',
        (tester) async {
      await pumpAt(
        tester,
        const InvoicesScreen(),
        width: 360,
        height: 1200,
      );
      expect(find.text('Search by shop or invoice no...'), findsOneWidget);
      expect(find.text('Pick a date'), findsOneWidget);
      expect(find.text('INV-20251206-0001'), findsOneWidget);
    });

    testWidgets('Invoices search narrows the list', (tester) async {
      await pumpAt(
        tester,
        const InvoicesScreen(),
        width: 1280,
        height: 900,
      );
      await tester.enterText(
        find.byType(TextField),
        'ali medical',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('INV-20251206-0002'), findsOneWidget);
      expect(find.text('INV-20251206-0001'), findsNothing);
      expect(find.text('INV-20251207-0001'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Invoices calendar filters to one day', (tester) async {
      await pumpAt(
        tester,
        const InvoicesScreen(),
        width: 1280,
        height: 900,
      );
      await tester.tap(find.text('Pick a date'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(transfer.invoiceDate.value, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });
}
