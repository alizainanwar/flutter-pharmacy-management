import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/widgets/app_button.dart';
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
}
