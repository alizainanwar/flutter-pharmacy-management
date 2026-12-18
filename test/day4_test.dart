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
import 'package:flutter_pharmacy_management/models/shop.dart';
import 'package:flutter_pharmacy_management/models/shop_report.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/screens/home_screen.dart';
import 'package:flutter_pharmacy_management/screens/main_screen.dart';
import 'package:flutter_pharmacy_management/screens/products_screen.dart';
import 'package:flutter_pharmacy_management/screens/thermal_receipt_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';
import 'package:flutter_pharmacy_management/widgets/invoice_tile.dart';
import 'package:flutter_pharmacy_management/widgets/movement_tile.dart';
import 'package:flutter_pharmacy_management/widgets/status_pill.dart';

/// Day 4: no open sell, transfers-only scope, role permissions,
/// payment status + Mark Paid, Rs discount, batch stock fields,
/// per-shop reports, thermal receipt.
void main() {
  late AuthController auth;
  late NavController nav;
  late InventoryController inventory;
  late ShopController shops;
  late TransferController transfer;
  late ReportsController reports;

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
    auth = Get.put(AuthController());
    inventory = Get.put(InventoryController());
    shops = Get.put(ShopController());
    transfer = Get.put(TransferController());
    Get.put(AdminController());
    reports = Get.put(ReportsController());
    nav = Get.put(NavController());
  });

  tearDown(() {
    Get.reset();
  });

  group('discount math', () {
    test('applyDiscountRs clamps to 0..subtotal', () {
      expect(applyDiscountRs(1000, 200), 200);
      expect(applyDiscountRs(1000, 0), 0);
      expect(applyDiscountRs(1000, -50), 0);
      expect(applyDiscountRs(1000, 1500), 1000);
      expect(applyDiscountRs(0, 100), 0);
    });

    test('form total minus discount is what the shop owes', () {
      final line = transfer.lines.first;
      line.priceController.text = '100';
      line.quantityController.text = '2';
      expect(transfer.formTotal, 200);
      transfer.discountController.text = '50';
      expect(transfer.discountAmount, 50);
      expect(transfer.discountedTotal, 150);
      // More discount than the subtotal never makes a negative total.
      transfer.discountController.text = '9999';
      expect(transfer.discountAmount, 200);
      expect(transfer.discountedTotal, 0);
      transfer.discountController.clear();
      expect(transfer.discountedTotal, 200);
    });
  });

  group('invoice payment status and discount', () {
    test('fromMap defaults to pending with no discount', () {
      final invoice = Invoice.fromMap({
        'id': 'i1',
        'invoice_number': 'INV-0001',
        'shop_id': 's1',
        'total': 1500,
      });
      expect(invoice.paymentStatus, 'pending');
      expect(invoice.isPendingPayment, isTrue);
      expect(invoice.discountRs, 0);
      expect(invoice.subtotal, 1500);
    });

    test('fromMap reads a paid invoice with a discount', () {
      final invoice = Invoice.fromMap({
        'id': 'i2',
        'invoice_number': 'INV-0002',
        'shop_id': 's1',
        'total': 1400,
        'payment_status': 'paid',
        'discount_rs': 100,
      });
      expect(invoice.paymentStatus, 'paid');
      expect(invoice.isPendingPayment, isFalse);
      expect(invoice.discountRs, 100);
      expect(invoice.subtotal, 1500);
      expect(invoice.copyWith(paymentStatus: 'paid').paymentStatus, 'paid');
    });

    test('markPaid refuses without a connection', () async {
      expect(await transfer.markPaid('i1'), isFalse);
    });

    testWidgets('StatusPill shows Paid green and Pending amber', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StatusPill(paid: true),
                StatusPill(paid: false),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('InvoiceTile shows the payment status pill', (
      tester,
    ) async {
      const invoice = Invoice(
        id: 'i1',
        invoiceNumber: 'INV-20261207-0001',
        shopId: 's1',
        total: 1500,
        soldBy: 'Ali Zain Anwar',
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InvoiceTile(
              invoice: invoice,
              shopName: 'Ali Medical Store',
            ),
          ),
        ),
      );
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Rs 1500'), findsOneWidget);
    });

    testWidgets('thermal receipt shows discount and status', (
      tester,
    ) async {
      const invoice = Invoice(
        id: 'i1',
        invoiceNumber: 'INV-20261207-0001',
        shopId: 's1',
        total: 1400,
        discountRs: 100,
        soldBy: 'Ali Zain Anwar',
      );
      shops.shops.assignAll([aliShop]);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ThermalReceiptScreen(invoice: invoice)),
        ),
      );
      await tester.pump();
      expect(find.text('Thermal Receipt'), findsOneWidget);
      expect(find.text('Rs 1400'), findsOneWidget);
      expect(find.textContaining('Rs 100'), findsWidgets);
      expect(find.text('PAYMENT: PENDING'), findsOneWidget);
    });
  });

  group('stock movement batch fields', () {
    test('fromMap reads batch, expiry and pack size', () {
      final movement = StockMovement.fromMap({
        'id': 'm1',
        'product_id': 'p1',
        'movement_type': 'in',
        'quantity': 20,
        'price': 100,
        'batch_no': 'B-2026-118',
        'expiry_date': '2027-06-30',
        'pack_size': '10 tablets',
      });
      expect(movement.batchNo, 'B-2026-118');
      expect(movement.expiryDate?.year, 2027);
      expect(movement.expiryDate?.month, 6);
      expect(movement.packSize, '10 tablets');
    });

    test('fromMap defaults batch fields to empty when missing', () {
      final movement = StockMovement.fromMap({
        'id': 'm2',
        'product_id': 'p1',
        'movement_type': 'in',
        'quantity': 5,
        'price': 90,
      });
      expect(movement.batchNo, '');
      expect(movement.expiryDate, isNull);
      expect(movement.packSize, '');
    });

    testWidgets('MovementTile shows batch, expiry and pack size', (
      tester,
    ) async {
      final movement = StockMovement(
        id: 'm1',
        productId: 'p1',
        type: 'in',
        quantity: 20,
        price: 100,
        supplier: 'ABC Pharma',
        batchNo: 'B-2026-118',
        expiryDate: DateTime(2027, 6, 30),
        packSize: '10 tablets',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MovementTile(movement: movement)),
        ),
      );
      expect(find.textContaining('B-2026-118'), findsOneWidget);
      expect(find.textContaining('30-06-2027'), findsOneWidget);
      expect(find.textContaining('10 tablets'), findsOneWidget);
    });
  });

  group('per-shop reports', () {
    Invoice invoice({
      required String id,
      required String shopId,
      required double total,
      required String status,
      required DateTime date,
    }) {
      return Invoice(
        id: id,
        invoiceNumber: 'INV-$id',
        shopId: shopId,
        total: total,
        paymentStatus: status,
        createdAt: date,
      );
    }

    test('aggregates paid and pending per shop for the day', () {
      final now = DateTime.now();
      final rows = buildShopReports(
        invoices: [
          invoice(
            id: 'a',
            shopId: 's1',
            total: 1000,
            status: 'paid',
            date: now,
          ),
          invoice(
            id: 'b',
            shopId: 's1',
            total: 500,
            status: 'pending',
            date: now,
          ),
          invoice(
            id: 'c',
            shopId: 's2',
            total: 300,
            status: 'pending',
            date: now,
          ),
        ],
        shops: [aliShop, cityShop],
        period: ReportPeriod.day,
        now: now,
      );
      expect(rows.length, 2);
      expect(rows.first.shopId, 's1');
      expect(rows.first.stockValue, 1500);
      expect(rows.first.paid, 1000);
      expect(rows.first.pending, 500);
      expect(rows.last.shopName, 'City Pharmacy');
      expect(rows.last.pending, 300);
    });

    test('day, month and year periods filter by date', () {
      final now = DateTime.now();
      // A different month in the SAME year, so the year total
      // is stable no matter which month the test runs in.
      final otherMonth = DateTime(
        now.year,
        now.month == 12 ? 11 : now.month + 1,
        5,
      );
      final lastYear = DateTime(now.year - 1, 3, 5);
      final invoices = [
        invoice(
          id: 'a',
          shopId: 's1',
          total: 100,
          status: 'paid',
          date: now,
        ),
        invoice(
          id: 'b',
          shopId: 's1',
          total: 200,
          status: 'paid',
          date: otherMonth,
        ),
        invoice(
          id: 'c',
          shopId: 's1',
          total: 400,
          status: 'paid',
          date: lastYear,
        ),
      ];
      final day = buildShopReports(
        invoices: invoices,
        shops: [aliShop],
        period: ReportPeriod.day,
        now: now,
      );
      expect(day.single.stockValue, 100);
      final month = buildShopReports(
        invoices: invoices,
        shops: [aliShop],
        period: ReportPeriod.month,
        now: now,
      );
      expect(month.single.stockValue, 100);
      final year = buildShopReports(
        invoices: invoices,
        shops: [aliShop],
        period: ReportPeriod.year,
        now: now,
      );
      expect(year.single.stockValue, 300);
      // An invoice without a date is in no period.
      final dateless = buildShopReports(
        invoices: [
          const Invoice(id: 'd', invoiceNumber: 'INV-d', shopId: 's1'),
        ],
        shops: [aliShop],
        period: ReportPeriod.year,
        now: now,
      );
      expect(dateless, isEmpty);
    });

    test('ReportsController switches period and aggregates', () {
      final now = DateTime.now();
      transfer.invoices.assignAll([
        invoice(
          id: 'a',
          shopId: 's1',
          total: 700,
          status: 'pending',
          date: now,
        ),
      ]);
      shops.shops.assignAll([aliShop]);
      expect(reports.period.value, ReportPeriod.month);
      expect(reports.rows.single.pending, 700);
      reports.selectPeriod(ReportPeriod.day);
      expect(reports.rows.single.shopName, 'Ali Medical Store');
      reports.selectPeriod(ReportPeriod.year);
      expect(reports.rows.length, 1);
    });
  });

  group('role gating', () {
    test('staff cannot open Transfers, Invoices, Reports, Approvals', () {
      auth.role.value = 'staff';
      expect(nav.canOpen(6), isFalse);
      expect(nav.canOpen(7), isFalse);
      expect(nav.canOpen(5), isFalse);
      expect(nav.canOpen(8), isFalse);
      nav.select(6);
      expect(nav.selectedIndex.value, 0);
      nav.select(5);
      expect(nav.selectedIndex.value, 0);
      nav.select(1);
      expect(nav.selectedIndex.value, 1);
    });

    test('manager can open Transfers but not Approvals', () {
      auth.role.value = 'manager';
      expect(nav.canOpen(6), isTrue);
      expect(nav.canOpen(8), isFalse);
      nav.select(6);
      expect(nav.selectedIndex.value, 6);
      nav.select(8);
      expect(nav.selectedIndex.value, 0);
    });

    test('admin can open everything', () {
      auth.role.value = 'admin';
      expect(nav.canOpen(8), isTrue);
      nav.select(8);
      expect(nav.selectedIndex.value, 8);
    });

    test('goBack skips restricted sections for staff', () {
      auth.role.value = 'manager';
      nav.select(6); // Transfers, history [0]
      nav.select(1); // Medicines, history [0, 6]
      auth.role.value = 'staff';
      expect(nav.goBack(), isTrue);
      expect(nav.selectedIndex.value, 0);
    });

    test('staff write methods are blocked in the controllers', () {
      auth.role.value = 'staff';
      expect(inventory.staffWriteBlocked, isTrue);
      expect(shops.staffWriteBlocked, isTrue);
      expect(transfer.staffWriteBlocked, isTrue);
      auth.role.value = 'admin';
      expect(inventory.staffWriteBlocked, isFalse);
      expect(shops.staffWriteBlocked, isFalse);
      expect(transfer.staffWriteBlocked, isFalse);
    });

    testWidgets('dashboard shows Transfer, never Sell', (tester) async {
      auth.role.value = 'admin';
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: HomeScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Transfer'), findsOneWidget);
      expect(find.text('Sell'), findsNothing);
    });

    testWidgets('staff dashboard hides Transfer and Reports cards', (
      tester,
    ) async {
      auth.role.value = 'staff';
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: HomeScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Transfer'), findsNothing);
      expect(find.text('Reports'), findsNothing);
      expect(find.text('Medicines'), findsWidgets);
    });

    testWidgets('staff sees no Add button', (tester) async {
      auth.role.value = 'staff';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const GetMaterialApp(home: MainScreen()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Add New'), findsNothing);
    });

    testWidgets('admin sees the Add button', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const GetMaterialApp(home: MainScreen()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Add New'), findsOneWidget);
    });

    testWidgets('staff products list has no edit pencil', (tester) async {
      auth.role.value = 'staff';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ProductsScreen())),
      );
      await tester.pump();
      expect(find.text('Panadol'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });

    testWidgets('admin products list has the edit pencil', (tester) async {
      auth.role.value = 'admin';
      inventory.products.assignAll([panadol]);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ProductsScreen())),
      );
      await tester.pump();
      expect(find.text('Panadol'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });
  });
}
