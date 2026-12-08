import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/product.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';
import 'inventory_controller.dart';

/// Bill number for a purchase order: PO-<date>-<sequence>, e.g.
/// PO-20261208-0001. There is no purchase-orders table to count,
/// so the sequence always starts at 0001 — the owner types the
/// supplier's own bill number over it when the bill has one.
String buildPurchaseOrderNumber(DateTime date, int existingCount) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final sequence = (existingCount + 1).toString().padLeft(4, '0');
  return 'PO-${date.year}$month$day-$sequence';
}

/// Packs bought + free bonus packs = the packs actually received.
int poNetPacks(int packs, int bonus) => packs + bonus;

/// Units in one pack, from a pack size like "10 tablets" — the
/// leading number, or 1 when the pack size has no number in it
/// (e.g. "Box").
int poPackUnits(String packSize) {
  final match = RegExp(r'\d+').firstMatch(packSize);
  if (match == null) return 1;
  return int.tryParse(match.group(0)!) ?? 1;
}

/// Total units on a line: net packs x units per pack.
int poLineUnits(int netPacks, String packSize) =>
    netPacks * poPackUnits(packSize);

/// One line's subtotal: net packs x pack price, minus the line
/// discount (clamped to 0..gross, so it can never go negative),
/// plus S.Tax and A.Tax.
double poLineSubtotal({
  required int netPacks,
  required double packPrice,
  double discount = 0,
  double sTax = 0,
  double aTax = 0,
}) {
  final gross = netPacks * packPrice;
  final off = discount <= 0
      ? 0.0
      : discount >= gross
      ? gross
      : discount;
  return gross - off + (sTax < 0 ? 0 : sTax) + (aTax < 0 ? 0 : aTax);
}

/// Net rate of one pack after discount and taxes.
double poLineRate(double subtotal, int netPacks) =>
    netPacks <= 0 ? 0 : subtotal / netPacks;

/// Purchase price of ONE unit: the per-unit cost the stock-in
/// movement records.
double poLinePurchasePrice(double subtotal, int units) =>
    units <= 0 ? 0 : subtotal / units;

/// Profit on one unit, in percent, against the sale price (MRP).
double poProfitPercent(double purchasePrice, double salePrice) {
  if (purchasePrice <= 0) return 0;
  return (salePrice - purchasePrice) / purchasePrice * 100;
}

/// Invoice Amount: the subtotals of all the lines added up.
double poInvoiceTotal(List<double> subtotals) {
  var total = 0.0;
  for (final s in subtotals) {
    total += s;
  }
  return total;
}

/// Computed values for one purchase-order line, from its typed
/// fields: net packs, units, subtotal, per-pack rate, per-unit
/// purchase price and profit % against the sale price (MRP).
typedef PoLineComputed =
    ({
      int netPacks,
      int units,
      double subtotal,
      double rate,
      double purchasePrice,
      double profitPercent,
    });

/// One item row on the purchase-order form, mirroring the
/// customer's reference: Batch No, Expiry, Pack Size, Packs,
/// Bonus, Pack Price, Discount, S.Tax, A.Tax and Sale price
/// (MRP). Net Packs, Rate, Subtotal, Units, Purchase price and
/// Profit % are computed from those, never typed.
class PoLineDraft {
  final productId = RxnString();
  final batchNoController = TextEditingController();
  final expiryDate = Rxn<DateTime>();
  final packSizeController = TextEditingController();
  final packsController = TextEditingController();
  final bonusController = TextEditingController();
  final packPriceController = TextEditingController();
  final discountController = TextEditingController();
  final sTaxController = TextEditingController();
  final aTaxController = TextEditingController();
  final salePriceController = TextEditingController();

  void dispose() {
    batchNoController.dispose();
    packSizeController.dispose();
    packsController.dispose();
    bonusController.dispose();
    packPriceController.dispose();
    discountController.dispose();
    sTaxController.dispose();
    aTaxController.dispose();
    salePriceController.dispose();
  }
}

/// A purchase order, mirroring the customer's reference form
/// (NINI's Hospital Management System): Bill No, supplier and
/// date on top, one row per item, the Invoice Amount at the
/// bottom, and Save / Close / Confirm And Finalize actions.
///
/// There is no purchase-orders table — the durable record of a
/// purchase is the stock-in it creates. So Save keeps the
/// validated order as a draft on the form, and Confirm And
/// Finalize records one stock-in movement per item (supplier in,
/// with batch no, expiry and pack size) and clears the form.
class PurchaseOrderController extends GetxController {
  final _service = Get.find<SupabaseService>();

  final billNoController = TextEditingController(
    text: buildPurchaseOrderNumber(DateTime.now(), 0),
  );
  final supplierController = TextEditingController();

  /// Date of the order / bill. Defaults to today.
  final orderDate = DateTime.now().obs;

  /// Item rows on the form.
  final lines = <PoLineDraft>[].obs;

  /// Bumped whenever a line field changes, so the totals refresh.
  final _bump = 0.obs;

  void bump() => _bump.value++;

  final errorMessage = RxnString();
  final isLoading = false.obs;

  /// True after Save validated the form — the draft stays on
  /// the form until it is confirmed or closed.
  final isDraftSaved = false.obs;

  /// Staff may not create purchase orders — defence in depth
  /// for the UI hiding the Purchase Order entry from them.
  bool get staffWriteBlocked => AuthController.currentIsStaff;

  @override
  void onInit() {
    super.onInit();
    addLine();
  }

  @override
  void onClose() {
    for (final line in lines) {
      line.dispose();
    }
    billNoController.dispose();
    supplierController.dispose();
    super.onClose();
  }

  void addLine() => lines.add(PoLineDraft());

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
    billNoController.text = buildPurchaseOrderNumber(DateTime.now(), 0);
    supplierController.clear();
    orderDate.value = DateTime.now();
    errorMessage.value = null;
    isDraftSaved.value = false;
    addLine();
    bump();
  }

  double _num(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0;

  int _int(TextEditingController c) =>
      int.tryParse(c.text.trim()) ?? 0;

  /// Computed values for one line, from its typed fields.
  /// Reads [_bump] first so an Obx watching this rebuilds
  /// whenever any line field changes.
  PoLineComputed computedFor(PoLineDraft line) {
    _bump.value;
    final netPacks = poNetPacks(
      _int(line.packsController),
      _int(line.bonusController),
    );
    final units = poLineUnits(netPacks, line.packSizeController.text);
    final subtotal = poLineSubtotal(
      netPacks: netPacks,
      packPrice: _num(line.packPriceController),
      discount: _num(line.discountController),
      sTax: _num(line.sTaxController),
      aTax: _num(line.aTaxController),
    );
    final rate = poLineRate(subtotal, netPacks);
    final purchasePrice = poLinePurchasePrice(subtotal, units);
    return (
      netPacks: netPacks,
      units: units,
      subtotal: subtotal,
      rate: rate,
      purchasePrice: purchasePrice,
      profitPercent: poProfitPercent(
        purchasePrice,
        _num(line.salePriceController),
      ),
    );
  }

  /// Invoice Amount: the subtotals of all the form's lines.
  double get invoiceTotal {
    _bump.value;
    var total = 0.0;
    for (final line in lines) {
      total += computedFor(line).subtotal;
    }
    return total;
  }

  /// Lines with a product picked and packs above 0, with their
  /// resolved product and computed values — the lines a confirm
  /// actually records. Empty spare lines are skipped.
  List<
    ({
      PoLineDraft draft,
      Product product,
      int units,
      double purchasePrice,
    })
  >
  validEntries(List<Product> products) {
    final byId = {for (final p in products) p.id: p};
    final out = <({PoLineDraft draft, Product product, int units, double purchasePrice, })>[];
    for (final line in lines) {
      final product = byId[line.productId.value];
      if (product == null) continue;
      final computed = computedFor(line);
      if (_int(line.packsController) <= 0) continue;
      out.add((
        draft: line,
        product: product,
        units: computed.units,
        purchasePrice: computed.purchasePrice,
      ));
    }
    return out;
  }

  /// The form is ready to save/confirm: a supplier, a bill
  /// number, and at least one item with a product and packs.
  /// Sets [errorMessage] and returns false when it is not.
  bool validate({required List<Product> products}) {
    errorMessage.value = null;
    if (supplierController.text.trim().isEmpty) {
      errorMessage.value = 'Enter the supplier name.';
      return false;
    }
    if (billNoController.text.trim().isEmpty) {
      errorMessage.value = 'Enter the bill number.';
      return false;
    }
    for (final line in lines) {
      if (line.productId.value != null &&
          _int(line.packsController) <= 0) {
        errorMessage.value = 'Packs must be above 0 on every item.';
        return false;
      }
    }
    if (validEntries(products).isEmpty) {
      errorMessage.value =
          'Add at least one item with a product and packs.';
      return false;
    }
    return true;
  }

  /// Save the order as a draft: validates and keeps it on the
  /// form until it is confirmed or closed.
  bool saveDraft({required List<Product> products}) {
    if (staffWriteBlocked) {
      errorMessage.value = 'Staff cannot create purchase orders.';
      return false;
    }
    if (!validate(products: products)) return false;
    isDraftSaved.value = true;
    return true;
  }

  /// Confirm and finalize: validates, then records one stock-in
  /// movement per item (supplier in, with batch no, expiry and
  /// pack size on each movement) and clears the form. Returns
  /// true only when every item was recorded.
  Future<bool> confirmAndFinalize({
    required List<Product> products,
  }) async {
    final client = _service.client;
    final inventory = Get.find<InventoryController>();
    errorMessage.value = null;
    if (client == null) {
      errorMessage.value = 'Supabase is not connected yet.';
      return false;
    }
    if (staffWriteBlocked) {
      errorMessage.value = 'Staff cannot create purchase orders.';
      return false;
    }
    if (!validate(products: products)) return false;
    final entries = validEntries(products);
    final billNo = billNoController.text.trim();
    final supplier = supplierController.text.trim();
    final date = orderDate.value;
    isLoading.value = true;
    try {
      for (final entry in entries) {
        final ok = await inventory.addStockIn(
          productId: entry.product.id,
          quantity: entry.units,
          cost: entry.purchasePrice,
          supplier: supplier,
          date: date,
          note: 'PO $billNo',
          batchNo: entry.draft.batchNoController.text,
          expiryDate: entry.draft.expiryDate.value,
          packSize: entry.draft.packSizeController.text,
        );
        if (!ok) {
          errorMessage.value =
              'Could not record stock for ${entry.product.name}. '
              'Try again.';
          return false;
        }
      }
      resetForm();
      return true;
    } finally {
      isLoading.value = false;
    }
  }
}
