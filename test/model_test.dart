import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pharmacy_management/controllers/inventory_controller.dart';
import 'package:flutter_pharmacy_management/controllers/transfer_controller.dart';
import 'package:flutter_pharmacy_management/models/app_notification.dart';
import 'package:flutter_pharmacy_management/models/invoice.dart';
import 'package:flutter_pharmacy_management/models/product.dart';
import 'package:flutter_pharmacy_management/models/profile.dart';
import 'package:flutter_pharmacy_management/models/stock_movement.dart';

void main() {
  group('Product', () {
    test('parses cost and sell prices from a Supabase map', () {
      final product = Product.fromMap({
        'id': 'p1',
        'name': 'Panadol',
        'category': 'Tablet',
        'unit': 'strip',
        'cost_price': 100,
        'sell_price': 120,
        'stock_quantity': 50,
        'min_stock': 10,
      });
      expect(product.name, 'Panadol');
      expect(product.costPrice, 100.0);
      expect(product.sellPrice, 120.0);
      expect(product.minStock, 10);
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

    test('copyWith changes only the given fields', () {
      const product = Product(
        id: 'p4',
        name: 'Panadol',
        stockQuantity: 50,
        minStock: 10,
      );
      final updated = product.copyWith(stockQuantity: 30);
      expect(updated.stockQuantity, 30);
      expect(updated.name, 'Panadol');
      expect(updated.minStock, 10);
      expect(updated.isLowStock, isFalse);
      expect(product.stockQuantity, 50);
    });
  });

  group('Product edit', () {
    test('copyWith keeps id and stock while editing details', () {
      const product = Product(
        id: 'p5',
        name: 'Panadol',
        category: 'Tablet',
        unit: 'strip',
        costPrice: 100,
        sellPrice: 120,
        stockQuantity: 50,
        minStock: 10,
        supplier: 'ABC Pharma',
      );
      final edited = product.copyWith(
        name: 'Panadol Extra',
        costPrice: 110,
        sellPrice: 130,
        minStock: 5,
        supplier: 'XYZ Pharma',
      );
      expect(edited.id, 'p5');
      expect(edited.stockQuantity, 50);
      expect(edited.name, 'Panadol Extra');
      expect(edited.costPrice, 110.0);
      expect(edited.sellPrice, 130.0);
      expect(edited.minStock, 5);
      expect(edited.supplier, 'XYZ Pharma');
      expect(product.name, 'Panadol');
    });
  });

  group('computeOnHandStock', () {
    const product = Product(id: 'p1', name: 'Panadol', stockQuantity: 50);

    test('adds ins and subtracts outs and transfers', () {
      final movements = [
        const StockMovement(
          id: 'm1',
          productId: 'p1',
          type: 'in',
          quantity: 20,
        ),
        const StockMovement(
          id: 'm2',
          productId: 'p1',
          type: 'out',
          quantity: 5,
        ),
        const StockMovement(
          id: 'm3',
          productId: 'p1',
          type: 'transfer',
          quantity: 3,
        ),
        // Another product's movements must not count.
        const StockMovement(
          id: 'm4',
          productId: 'p2',
          type: 'in',
          quantity: 99,
        ),
      ];
      expect(computeOnHandStock(product, movements), 12);
    });

    test('falls back to stored stock when there are no movements', () {
      expect(computeOnHandStock(product, const []), 50);
    });
  });

  group('Product toJson', () {
    test('toJson round-trips the stored columns', () {
      const product = Product(
        id: 'p3',
        name: 'Risek',
        category: 'Capsule',
        unit: 'box',
        costPrice: 400,
        sellPrice: 450,
        minStock: 5,
      );
      final back = Product.fromMap(product.toJson());
      expect(back.name, product.name);
      expect(back.costPrice, product.costPrice);
      expect(back.sellPrice, product.sellPrice);
      expect(back.minStock, product.minStock);
    });
  });

  group('StockMovement', () {
    test('parses a movement with price and seller', () {
      final movement = StockMovement.fromMap({
        'id': 'm1',
        'product_id': 'p1',
        'movement_type': 'out',
        'quantity': 10,
        'price': 150,
        'source': 'ABC Pharma',
        'sold_by': 'Ali Zain Anwar',
        'sold_by_id': 'u1',
        'reference': 'Sale to Shop A',
        'created_at': '2026-12-04T10:00:00Z',
      });
      expect(movement.type, 'out');
      expect(movement.quantity, 10);
      expect(movement.price, 150.0);
      expect(movement.soldBy, 'Ali Zain Anwar');
      expect(movement.soldById, 'u1');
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
        'sold_by': 'Ali Zain Anwar',
        'created_at': '2026-12-04T10:00:00Z',
      });
      expect(invoice.invoiceNumber, 'INV-0001');
      expect(invoice.total, 1500.0);
      expect(invoice.soldBy, 'Ali Zain Anwar');
      const item = InvoiceItem(
        invoiceId: 'i1',
        productId: 'p1',
        quantity: 10,
        price: 150,
        lineTotal: 1500,
      );
      expect(item.toJson()['quantity'], 10);
      expect(item.lineTotal, 1500.0);
      // The table has no line_total column, so toJson leaves it out.
      expect(item.toJson().containsKey('line_total'), isFalse);
    });
  });

  group('Profile', () {
    test('parses role and approval status', () {
      final profile = Profile.fromMap({
        'id': 'u1',
        'email': 'new@example.com',
        'name': 'New User',
        'role': 'manager',
        'status': 'pending',
      });
      expect(profile.role, 'manager');
      expect(profile.status, 'pending');
    });

    test('rows without a status read as approved', () {
      final profile = Profile.fromMap({
        'id': 'u2',
        'email': 'old@example.com',
        'name': 'Old User',
        'role': 'staff',
      });
      expect(profile.status, 'approved');
    });

    test('copyWith changes only role and status', () {
      const profile = Profile(
        id: 'u3',
        email: 'a@example.com',
        name: 'A',
        role: 'staff',
        status: 'pending',
      );
      final approved = profile.copyWith(role: 'manager', status: 'approved');
      expect(approved.role, 'manager');
      expect(approved.status, 'approved');
      expect(approved.email, 'a@example.com');
      expect(profile.status, 'pending');
    });
  });

  group('Invoice payment status', () {
    test('reads payment_status, defaults to pending', () {
      final paid = Invoice.fromMap({
        'id': 'i1',
        'invoice_number': 'INV-0001',
        'shop_id': 's1',
        'total': 1500,
        'payment_status': 'paid',
      });
      expect(paid.paymentStatus, 'paid');
      expect(paid.isPendingPayment, isFalse);
      final fresh = Invoice.fromMap({
        'id': 'i2',
        'invoice_number': 'INV-0002',
        'shop_id': 's1',
        'total': 800,
      });
      expect(fresh.paymentStatus, 'pending');
      expect(fresh.isPendingPayment, isTrue);
    });
  });

  group('Notifications', () {
    final low = Product.fromMap({
      'id': 'p1',
      'name': 'ghhj',
      'stock_quantity': 0,
      'min_stock': 90,
    });
    const invoice = Invoice(
      id: 'i1',
      invoiceNumber: 'INV-20261206-0001',
      shopId: 's1',
      total: 1500,
    );
    const pendingUser = Profile(
      id: 'u1',
      email: 'new@example.com',
      name: 'New User',
      role: 'manager',
      status: 'pending',
    );

    test('builds low stock, pending payment and approval items', () {
      final items = buildNotifications(
        lowStockProducts: [low],
        pendingInvoices: [invoice],
        shopNames: {'s1': 'City Medical Store'},
        pendingUsers: [pendingUser],
        isAdmin: true,
      );
      expect(items.length, 3);
      expect(items[0].kind, AppNotificationKind.lowStock);
      expect(items[0].title, 'ghhj is low on stock');
      expect(items[0].subtitle, '0 left, minimum 90');
      expect(items[0].product, low);
      expect(items[1].kind, AppNotificationKind.pendingPayment);
      expect(
        items[1].title,
        'Invoice INV-20261206-0001 to City Medical Store',
      );
      expect(items[1].subtitle, 'Rs 1500 pending');
      expect(items[1].invoice, invoice);
      expect(items[2].kind, AppNotificationKind.pendingApproval);
      expect(items[2].title, 'New signup waiting: New User');
      expect(items[2].subtitle, 'Manager — waiting for approval');
    });

    test('hides pending approvals from non-admins', () {
      final items = buildNotifications(
        lowStockProducts: [low],
        pendingInvoices: [invoice],
        shopNames: {'s1': 'City Medical Store'},
        pendingUsers: [pendingUser],
        isAdmin: false,
      );
      expect(items.length, 2);
      expect(
        items.map((i) => i.kind),
        everyElement(isNot(AppNotificationKind.pendingApproval)),
      );
    });

    test('empty when nothing is pending', () {
      expect(
        buildNotifications(
          lowStockProducts: [],
          pendingInvoices: [],
          shopNames: {},
          pendingUsers: [],
          isAdmin: true,
        ),
        isEmpty,
      );
    });
  });

  group('Invoice numbers and transfer totals', () {
    test('buildInvoiceNumber uses date and sequence', () {
      expect(
        buildInvoiceNumber(DateTime(2026, 12, 6), 0),
        'INV-20261206-0001',
      );
      expect(
        buildInvoiceNumber(DateTime(2026, 12, 6), 2),
        'INV-20261206-0003',
      );
    });

    test('transferLinesTotal sums price x quantity', () {
      expect(
        transferLinesTotal([
          (price: 120.0, quantity: 10),
          (price: 50.0, quantity: 4),
        ]),
        1400.0,
      );
      expect(transferLinesTotal([]), 0.0);
    });
  });
}
