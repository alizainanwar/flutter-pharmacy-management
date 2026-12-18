import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/invoice.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';
import 'inventory_controller.dart';
import 'shop_controller.dart';

/// Invoice number for a transfer: INV-<date>-<sequence>, e.g.
/// INV-20261206-0003 for the 3rd invoice of 6 Dec 2026.
String buildInvoiceNumber(DateTime date, int existingCount) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final sequence = (existingCount + 1).toString().padLeft(4, '0');
  return 'INV-${date.year}$month$day-$sequence';
}

/// Total of one transfer's lines: price x quantity each.
double transferLinesTotal(List<({double price, int quantity})> lines) {
  var total = 0.0;
  for (final line in lines) {
    total += line.price * line.quantity;
  }
  return total;
}

/// Discount in rupees, clamped to 0..subtotal: never negative,
/// never more than the subtotal itself, so the total after
/// discount can never go below zero.
double applyDiscountRs(double subtotal, double discount) {
  if (discount <= 0) return 0;
  if (discount >= subtotal) return subtotal;
  return discount;
}

/// One product line on the transfer form. The price starts at the
/// product's sell price but the seller can change it — the adjusted
/// price is what the invoice and the stock movement record.
class TransferLineDraft {
  final productId = RxnString();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();

  void dispose() {
    quantityController.dispose();
    priceController.dispose();
  }
}

/// Store-to-shop transfers and their invoices, in Supabase.
///
/// A transfer takes stock out of the central store (a 'transfer'
/// stock movement per product, with the shop id in `destination`
/// and the invoice number as the reference) and creates an invoice
/// (number, date, shop, line items with the price at transfer time,
/// total) so the shop's received stock is always on record.
class TransferController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final invoices = <Invoice>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  /// Live search text from the Invoices screen (invoice
  /// number or shop name) and the calendar day picked there.
  final invoiceSearchQuery = ''.obs;
  final invoiceDate = Rxn<DateTime>();

  /// Invoices matching the search and the picked day; everything
  /// when neither filter is set. Shop names come from the
  /// ShopController when it is registered.
  List<Invoice> get filteredInvoices {
    final names = Get.isRegistered<ShopController>()
        ? {
            for (final s in Get.find<ShopController>().shops.toList())
              s.id: s.name,
          }
        : <String, String>{};
    return filterInvoices(
      invoices: invoices.toList(),
      query: invoiceSearchQuery.value,
      shopNames: names,
      date: invoiceDate.value,
    );
  }

  /// Drop the picked day (the search text is left alone).
  void clearInvoiceDate() => invoiceDate.value = null;

  /// The shop picked on the transfer form.
  final selectedShopId = RxnString();

  /// Product lines on the transfer form.
  final lines = <TransferLineDraft>[].obs;

  /// Bumped whenever a line field changes, so the total refreshes.
  final _bump = 0.obs;

  void bump() => _bump.value++;

  /// Bumped on every form reset, so the shop picker (keyed by
  /// this version) rebuilds with a fresh, empty field.
  final _formVersion = 0.obs;

  int get formVersion => _formVersion.value;

  /// Total of the form lines at their current prices.
  double get formTotal {
    _bump.value;
    var total = 0.0;
    for (final line in lines) {
      final price = double.tryParse(line.priceController.text.trim()) ?? 0;
      final quantity = int.tryParse(line.quantityController.text.trim()) ?? 0;
      total += price * quantity;
    }
    return total;
  }

  /// Discount typed on the transfer form, in rupees — a fixed
  /// amount, never a percentage — clamped to 0..formTotal.
  final discountController = TextEditingController();

  double get discountAmount {
    _bump.value;
    final typed =
        double.tryParse(discountController.text.trim()) ?? 0;
    return applyDiscountRs(formTotal, typed);
  }

  /// What the shop actually owes: subtotal minus discount.
  double get discountedTotal => formTotal - discountAmount;

  /// Staff may not create transfers — defence in depth for the
  /// UI hiding the Transfer entry points from them.
  bool get staffWriteBlocked => AuthController.currentIsStaff;

  @override
  void onInit() {
    super.onInit();
    addLine();
    loadInvoices();
  }

  @override
  void onClose() {
    for (final line in lines) {
      line.dispose();
    }
    discountController.dispose();
    super.onClose();
  }

  void addLine() => lines.add(TransferLineDraft());

  void removeLine(int index) {
    if (index < 0 || index >= lines.length) return;
    lines[index].dispose();
    lines.removeAt(index);
    bump();
  }

  void resetForm() {
    for (final line in lines) {
      line.dispose();
    }
    lines.clear();
    selectedShopId.value = null;
    discountController.clear();
    _formVersion.value++;
    addLine();
    bump();
  }

  Future<void> loadInvoices() async {
    final client = _service.client;
    if (client == null) return;
    isLoading.value = true;
    try {
      final rows = await client
          .from('invoices')
          .select()
          .order('created_at', ascending: false)
          .limit(100);
      invoices.assignAll(
        (rows as List).map(
          (e) => Invoice.fromMap(Map<String, dynamic>.from(e as Map)),
        ),
      );
    } catch (_) {
      invoices.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Invoices whose payment is still pending (none marked paid).
  List<Invoice> get pendingInvoices =>
      invoices.where((i) => i.isPendingPayment).toList();

  /// Line items of one invoice, with the product names resolved
  /// by the caller from the product list.
  Future<List<InvoiceItem>> loadItems(String invoiceId) async {
    final client = _service.client;
    if (client == null) return [];
    try {
      final rows = await client
          .from('invoice_items')
          .select()
          .eq('invoice_id', invoiceId);
      return (rows as List)
          .map((e) => InvoiceItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Mark an invoice Paid once the shop's money has arrived.
  /// Admin only in the UI; staff are refused here too. Returns
  /// false without a connection or when the update fails.
  Future<bool> markPaid(String invoiceId) async {
    final client = _service.client;
    if (client == null) return false;
    if (AuthController.currentIsStaff) {
      errorMessage.value = 'Staff cannot change payment status.';
      return false;
    }
    try {
      await client
          .from('invoices')
          .update({'payment_status': 'paid'})
          .eq('id', invoiceId);
      await loadInvoices();
      return true;
    } catch (_) {
      errorMessage.value = 'Could not mark the invoice paid. Try again.';
      return false;
    }
  }

  /// Create a transfer + invoice. Returns the invoice on success,
  /// null on failure (see [errorMessage]). The invoice total is
  /// the DISCOUNTED total: subtotal minus the Rs discount typed
  /// on the form, and the payment status starts as 'pending'.
  Future<Invoice?> createTransfer({
    required Shop shop,
    required List<Product> products,
    required String soldBy,
    String? soldById,
  }) async {
    final client = _service.client;
    final inventory = Get.find<InventoryController>();
    errorMessage.value = null;
    if (client == null) {
      errorMessage.value = 'Supabase is not connected yet.';
      return null;
    }
    if (AuthController.currentIsStaff) {
      errorMessage.value = 'Staff cannot create transfers.';
      return null;
    }
    final byId = {for (final p in products) p.id: p};
    final valid = <({Product product, int quantity, double price})>[];
    for (final line in lines) {
      final product = byId[line.productId.value];
      final quantity = int.tryParse(line.quantityController.text.trim()) ?? 0;
      final price = double.tryParse(line.priceController.text.trim()) ?? 0;
      if (product == null || quantity <= 0 || price <= 0) continue;
      if (quantity > inventory.onHandFor(product)) {
        errorMessage.value =
            'Only ${inventory.onHandFor(product)} ${product.unit} of '
            '${product.name} in stock.';
        return null;
      }
      valid.add((product: product, quantity: quantity, price: price));
    }
    if (valid.isEmpty) {
      errorMessage.value =
          'Pick a product, a quantity and a price for at least one line.';
      return null;
    }
    final subtotal = transferLinesTotal(
      valid.map((l) => (price: l.price, quantity: l.quantity)).toList(),
    );
    final discount = discountAmount;
    final total = subtotal - discount;
    final invoiceNumber = buildInvoiceNumber(DateTime.now(), invoices.length);
    try {
      final invoiceId = await _insertInvoice(
        client,
        invoiceNumber: invoiceNumber,
        shopId: shop.id,
        total: total,
        discountRs: discount,
        soldBy: soldBy,
      );
      for (final line in valid) {
        await client.from('invoice_items').insert({
          'invoice_id': invoiceId,
          'product_id': line.product.id,
          'quantity': line.quantity,
          'price': line.price,
        });
      }
      for (final line in valid) {
        await client.from('stock_movements').insert({
          'product_id': line.product.id,
          'movement_type': 'transfer',
          'quantity': line.quantity,
          'price': line.price,
          'destination': shop.id,
          'sold_by': soldBy,
          'sold_by_id': soldById,
          'reference': invoiceNumber,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      await inventory.refreshAll();
      await loadInvoices();
      resetForm();
      return Invoice(
        id: invoiceId,
        invoiceNumber: invoiceNumber,
        shopId: shop.id,
        total: total,
        soldBy: soldBy,
        createdAt: DateTime.now(),
        paymentStatus: 'pending',
        discountRs: discount,
      );
    } catch (_) {
      errorMessage.value = 'Could not save the transfer. Try again.';
      return null;
    }
  }

  /// Insert the invoice row. The payment_status and discount_rs
  /// columns are new — if the database does not have them yet,
  /// fall back to the old column set instead of failing the
  /// whole transfer (the model still reads both with defaults).
  Future<String> _insertInvoice(
    SupabaseClient client, {
    required String invoiceNumber,
    required String shopId,
    required double total,
    required double discountRs,
    required String soldBy,
  }) async {
    try {
      final row = await client
          .from('invoices')
          .insert({
            'invoice_number': invoiceNumber,
            'shop_id': shopId,
            'total': total,
            'discount_rs': discountRs,
            'payment_status': 'pending',
            'sold_by': soldBy,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select('id')
          .single();
      return row['id'].toString();
    } catch (_) {
      final row = await client
          .from('invoices')
          .insert({
            'invoice_number': invoiceNumber,
            'shop_id': shopId,
            'total': total,
            'sold_by': soldBy,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select('id')
          .single();
      return row['id'].toString();
    }
  }
}
