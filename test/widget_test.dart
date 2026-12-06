import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/nav_controller.dart';
import 'package:flutter_pharmacy_management/models/invoice.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';
import 'package:flutter_pharmacy_management/widgets/app_button.dart';
import 'package:flutter_pharmacy_management/widgets/horizontal_card_row.dart';
import 'package:flutter_pharmacy_management/widgets/invoice_tile.dart';
import 'package:flutter_pharmacy_management/widgets/movement_tile.dart';
import 'package:flutter_pharmacy_management/widgets/price_field.dart';
import 'package:flutter_pharmacy_management/widgets/product_tile.dart';

void main() {
  testWidgets('ProductTile shows name, prices and stock', (tester) async {
    const product = Product(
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
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProductTile(product: product)),
      ),
    );
    expect(find.text('Panadol'), findsOneWidget);
    expect(find.textContaining('50 in stock'), findsOneWidget);
    expect(find.textContaining('Cost Rs 100'), findsOneWidget);
    expect(find.textContaining('Sell Rs 120'), findsOneWidget);
    expect(find.text('Low stock'), findsNothing);
  });

  testWidgets('ProductTile flags low stock', (tester) async {
    const product = Product(
      id: 'p2',
      name: 'Brufen',
      category: 'Tablet',
      unit: 'strip',
      costPrice: 60,
      sellPrice: 80,
      stockQuantity: 3,
      minStock: 10,
      supplier: 'ABC Pharma',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProductTile(product: product)),
      ),
    );
    expect(find.text('Low stock'), findsOneWidget);
  });

  testWidgets('AppButton shows label and fires onPressed', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Login', onPressed: () => pressed = true),
        ),
      ),
    );
    expect(find.text('Login'), findsOneWidget);
    await tester.tap(find.text('Login'));
    expect(pressed, isTrue);
  });

  testWidgets('MovementTile shows a stock-in row with supplier', (
    tester,
  ) async {
    const movement = StockMovement(
      id: 'm1',
      productId: 'p1',
      type: 'in',
      quantity: 20,
      price: 100,
      supplier: 'ABC Pharma',
      createdAt: null,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MovementTile(movement: movement)),
      ),
    );
    expect(find.textContaining('Stock in'), findsOneWidget);
    expect(find.textContaining('Qty 20'), findsOneWidget);
    expect(find.textContaining('ABC Pharma'), findsOneWidget);
    expect(find.textContaining('Rs 100'), findsOneWidget);
  });

  testWidgets('MovementTile shows a sale with the seller name', (
    tester,
  ) async {
    const movement = StockMovement(
      id: 'm2',
      productId: 'p1',
      type: 'out',
      quantity: 5,
      price: 150,
      soldBy: 'Ali Zain Anwar',
      note: 'Sale to Shop A',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MovementTile(movement: movement)),
      ),
    );
    expect(find.textContaining('Sale • Qty 5'), findsOneWidget);
    expect(find.textContaining('Qty 5'), findsOneWidget);
    expect(find.textContaining('Ali Zain Anwar'), findsOneWidget);
    expect(find.textContaining('Sale to Shop A'), findsOneWidget);
  });

  testWidgets('PriceField shows the prefilled price with Rs prefix', (
    tester,
  ) async {
    final controller = TextEditingController(text: '120');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PriceField(controller: controller, label: 'Sell price'),
        ),
      ),
    );
    expect(find.text('Sell price'), findsOneWidget);
    expect(find.text('Rs '), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '120');
  });

  testWidgets('InvoiceTile shows number, shop and total', (tester) async {
    const invoice = Invoice(
      id: 'i1',
      invoiceNumber: 'INV-20261206-0001',
      shopId: 's1',
      total: 1500,
      soldBy: 'Ali Zain Anwar',
      createdAt: null,
    );
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InvoiceTile(
            invoice: invoice,
            shopName: 'City Medical Store',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.text('INV-20261206-0001'), findsOneWidget);
    expect(find.textContaining('City Medical Store'), findsOneWidget);
    expect(find.text('Rs 1500'), findsOneWidget);
    await tester.tap(find.text('INV-20261206-0001'));
    expect(tapped, isTrue);
  });

  testWidgets('HorizontalCardRow without autoScroll shows each card once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: HorizontalCardRow(
              cardWidth: 150,
              children: const [
                Text('A'),
                Text('B'),
                Text('C'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('HorizontalCardRow autoScroll drifts forward on its own', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: HorizontalCardRow(
              cardWidth: 150,
              autoScroll: true,
              children: const [
                Text('A'),
                Text('B'),
                Text('C'),
              ],
            ),
          ),
        ),
      ),
    );
    // The cards are laid out twice so the row can loop.
    expect(find.text('A'), findsNWidgets(2));
    final scrollView =
        tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
    final controller = scrollView.controller!;
    expect(controller.offset, 0);
    // The drift waits 3 s after opening so the first card is
    // fully visible first; nothing moves during that delay.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(controller.offset, 0);
    // Pump in small steps: one long pump only fires the drift
    // timer once in the test's fake clock.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // ~0.6 px every 16 ms is about 35 px in a second.
    expect(controller.offset, greaterThan(10));
    expect(controller.offset, lessThan(100));
  });

  testWidgets('HorizontalCardRow autoScroll pauses on drag, resumes later', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: HorizontalCardRow(
              cardWidth: 150,
              autoScroll: true,
              children: const [
                Text('A'),
                Text('B'),
                Text('C'),
              ],
            ),
          ),
        ),
      ),
    );
    final scrollView =
        tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
    final controller = scrollView.controller!;
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-80, 0),
    );
    await tester.pumpAndSettle();
    final pausedOffset = controller.offset;
    // Still paused 1 s after the drag ended (resume takes 3 s).
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(controller.offset, pausedOffset);
    // After the 3 s resume delay the drift starts again.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(controller.offset, greaterThan(pausedOffset));
  });

  test('NavController sidebar toggle flips sidebarVisible', () {
    Get.testMode = true;
    final nav = NavController();
    expect(nav.sidebarVisible.value, isTrue);
    nav.toggleSidebar();
    expect(nav.sidebarVisible.value, isFalse);
    nav.toggleSidebar();
    expect(nav.sidebarVisible.value, isTrue);
    Get.reset();
  });
}
