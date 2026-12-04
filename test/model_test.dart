import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pharmacy_management/models/invoice.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';

void main() {
  group('Product', () {
    test('parses from a Supabase map', () {
      final product = Product.fromMap({
        'id': 'p1',
        'name': 'Panadol',
        'category': 'Tablet',
        'unit': 'strip',
        'price': 120,
        'stock_quantity': 50,
        'min_stock': 10,
        'supplier': 'ABC Pharma',
      });
      expect(product.name, 'Panadol');
      expect(product.price, 120.0);
      expect(product.stockQuantity, 50);
      expect(product.isLowStock, isFalse);
    });

    test('flags low stock at or below minimum', () {
      final product = Product.fromMap({
        'id': 'p2',
        'name': 'Brufen',
        'stock_quantity': 5,
        'min_stock': 10,
      });
      expect(product.isLowStock, isTrue);
    });

    test('toJson round-trips', () {
      const product = Product(
        id: 'p3',
        name: 'Risek',
        category: 'Capsule',
        unit: 'box',
        price: 450,
        stockQuantity: 20,
        minStock: 5,
        supplier: 'XYZ Pharma',
      );
      final back = Product.fromMap(product.toJson());
      expect(back.name, product.name);
      expect(back.price, product.price);
      expect(back.stockQuantity, product.stockQuantity);
    });
  });

  group('StockMovement', () {
    test('parses a movement with created_at', () {
      final movement = StockMovement.fromMap({
        'id': 'm1',
        'product_id': 'p1',
        'type': 'in',
        'quantity': 100,
        'supplier': 'ABC Pharma',
        'shop_id': 's1',
        'note': 'PO-001',
        'created_at': '2026-12-04T10:00:00Z',
      });
      expect(movement.type, 'in');
      expect(movement.quantity, 100);
      expect(movement.supplier, 'ABC Pharma');
      expect(movement.createdAt?.year, 2026);
    });
  });

  group('Invoice', () {
    test('parses an invoice and its items', () {
      final invoice = Invoice.fromMap({
        'id': 'i1',
        'invoice_number': 'INV-0001',
        'shop_id': 's1',
        'total': 1500,
        'created_at': '2026-12-04T10:00:00Z',
      });
      expect(invoice.invoiceNumber, 'INV-0001');
      expect(invoice.total, 1500.0);
      const item = InvoiceItem(
        invoiceId: 'i1',
        productId: 'p1',
        quantity: 10,
        price: 150,
      );
      expect(item.toJson()['quantity'], 10);
    });
  });
}
