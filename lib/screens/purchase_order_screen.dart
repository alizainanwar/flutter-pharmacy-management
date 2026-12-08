import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/purchase_order_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';
import '../widgets/summary_card.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// A purchase order, mirroring the customer's reference form
/// (NINI's Hospital Management System): Bill No, supplier and
/// date on top, one row per item — Batch No, Expiry, Pack Size,
/// Packs, Bonus, Net Packs, Pack Price, Discount, S.Tax, A.Tax,
/// Rate, Subtotal, Units, Purchase price, Sale price (MRP) and
/// Profit % — the Invoice Amount at the bottom, and Save, Close
/// and Confirm And Finalize actions.
///
/// Net Packs, Rate, Subtotal, Units, Purchase price and Profit %
/// are computed from the typed fields, never typed. Confirm And
/// Finalize records one stock-in movement per item (supplier in,
/// with batch no, expiry and pack size) and clears the form;
/// Save keeps the validated order as a draft on the form.
class PurchaseOrderScreen extends StatelessWidget {
  const PurchaseOrderScreen({super.key});

  /// Two fields side by side when there is room; stacked on a
  /// narrow phone so they are never squeezed into slivers.
  Widget _fieldRow(
    BuildContext context,
    Widget first,
    Widget second,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 380) {
          return Column(
            children: [
              first,
              const SizedBox(height: 12),
              second,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  /// A date picker row in the same style as the Add Stock expiry
  /// picker: a lavender box with a calendar icon and the date.
  Widget _dateRow({
    required DateTime? date,
    required String emptyLabel,
    required ValueChanged<DateTime> onPicked,
    VoidCallback? onClear,
  }) {
    return Builder(
      builder: (context) {
        return InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) onPicked(picked);
          },
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: AppTheme.border),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: AppTheme.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    date == null ? emptyLabel : _dateLabel(date),
                    style: TextStyle(
                      color: date == null ? AppTheme.muted : AppTheme.ink,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (date != null && onClear != null)
                  IconButton(
                    icon: const Icon(
                      Icons.clear,
                      size: 18,
                      color: AppTheme.muted,
                    ),
                    tooltip: 'Clear date',
                    onPressed: onClear,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _lineCard(
    BuildContext context,
    PurchaseOrderController po,
    PoLineDraft line,
    String? pickedProductId,
    List products,
    bool canRemove,
  ) {
    final computed = po.computedFor(line);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppDropdown<String>(
                  value: pickedProductId,
                  label: 'Product',
                  hint: 'Pick a medicine',
                  items: products
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p.id as String,
                          child: Text(
                            '${p.name} • ${p.stockQuantity} in stock',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    line.productId.value = id;
                    dynamic product;
                    for (final p in products) {
                      if (p.id == id) product = p;
                    }
                    if (product != null) {
                      // Prefill from the product: pack price from
                      // its cost price, sale price from its MRP.
                      line.packPriceController.text =
                          product.costPrice.toStringAsFixed(0);
                      line.salePriceController.text =
                          product.sellPrice.toStringAsFixed(0);
                    }
                    po.bump();
                  },
                ),
              ),
              if (canRemove) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.danger,
                  ),
                  tooltip: 'Remove item',
                  onPressed: () {
                    final index = po.lines.indexOf(line);
                    po.removeLine(index);
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _fieldRow(
            context,
            AppTextField(
              controller: line.batchNoController,
              label: 'Batch No',
              hint: 'e.g. B-2026-118',
            ),
            AppTextField(
              controller: line.packSizeController,
              label: 'Pack Size',
              hint: 'e.g. 10 tablets',
              onChanged: (_) => po.bump(),
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => _dateRow(
              date: line.expiryDate.value,
              emptyLabel: 'Expiry date (optional)',
              onPicked: (picked) => line.expiryDate.value = picked,
              onClear: () => line.expiryDate.value = null,
            ),
          ),
          const SizedBox(height: 12),
          _fieldRow(
            context,
            AppTextField(
              controller: line.packsController,
              label: 'Packs',
              keyboardType: TextInputType.number,
              onChanged: (_) => po.bump(),
            ),
            AppTextField(
              controller: line.bonusController,
              label: 'Bonus (free packs)',
              keyboardType: TextInputType.number,
              onChanged: (_) => po.bump(),
            ),
          ),
          const SizedBox(height: 12),
          _fieldRow(
            context,
            PriceField(
              controller: line.packPriceController,
              label: 'Pack Price',
              onChanged: (_) => po.bump(),
            ),
            PriceField(
              controller: line.discountController,
              label: 'Discount',
              onChanged: (_) => po.bump(),
            ),
          ),
          const SizedBox(height: 12),
          _fieldRow(
            context,
            PriceField(
              controller: line.sTaxController,
              label: 'S.Tax',
              onChanged: (_) => po.bump(),
            ),
            PriceField(
              controller: line.aTaxController,
              label: 'A.Tax',
              onChanged: (_) => po.bump(),
            ),
          ),
          const SizedBox(height: 12),
          PriceField(
            controller: line.salePriceController,
            label: 'Sale price (MRP)',
            onChanged: (_) => po.bump(),
          ),
          const SizedBox(height: 12),
          // Computed from the typed fields: net packs, units,
          // per-pack rate, subtotal, per-unit purchase price
          // and profit % against the sale price.
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              border: Border.all(color: AppTheme.border),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Net Packs: ${computed.netPacks}  •  Units: ${computed.units}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rate: Rs ${computed.rate.toStringAsFixed(2)} / pack'
                  '  •  Subtotal: Rs ${computed.subtotal.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Purchase: Rs ${computed.purchasePrice.toStringAsFixed(2)} / unit'
                  '  •  Profit: ${computed.profitPercent.toStringAsFixed(1)}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final po = Get.find<PurchaseOrderController>();
    final inventory = Get.find<InventoryController>();
    final nav = Get.find<NavController>();
    return Obx(() {
      // Read every observable here first; the nested builders below
      // only get plain values (GetX gotcha).
      final productList = inventory.products.toList();
      final lineList = po.lines.toList();
      final pickedProducts =
          lineList.map((l) => l.productId.value).toList();
      final total = po.invoiceTotal;
      final error = po.errorMessage.value;
      final busy = po.isLoading.value;
      final draftSaved = po.isDraftSaved.value;
      final orderDate = po.orderDate.value;
      if (productList.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: FormCard(
            title: 'No medicines yet',
            icon: Icons.medication_outlined,
            accent: AppTheme.cardGreen,
            child: const Text(
              'Add a medicine first — a purchase order needs a product to order.',
              style: TextStyle(color: AppTheme.muted),
            ),
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'New Purchase Order',
          icon: Icons.shopping_bag,
          accent: AppTheme.cardGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _fieldRow(
                context,
                AppTextField(
                  controller: po.billNoController,
                  label: 'Bill No',
                ),
                AppTextField(
                  controller: po.supplierController,
                  label: 'Supplier',
                  hint: 'e.g. ABC Pharma',
                ),
              ),
              const SizedBox(height: 12),
              _dateRow(
                date: orderDate,
                emptyLabel: 'Date',
                onPicked: (picked) => po.orderDate.value = picked,
              ),
              const SizedBox(height: 16),
              const Text(
                'Items',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < lineList.length; i++)
                _lineCard(
                  context,
                  po,
                  lineList[i],
                  pickedProducts[i],
                  productList,
                  lineList.length > 1,
                ),
              AppButton(
                label: 'Add another item',
                icon: Icons.add,
                secondary: true,
                onPressed: () => po.addLine(),
              ),
              const SizedBox(height: 16),
              SummaryCard(
                label: 'Invoice Amount',
                amount: 'Rs ${total.toStringAsFixed(0)}',
                icon: Icons.receipt_long,
                accent: AppTheme.cardGreen,
              ),
              if (draftSaved) ...[
                const SizedBox(height: 12),
                const Text(
                  'Draft saved — confirm to add this stock to the store.',
                  style: TextStyle(
                    color: AppTheme.cardGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ],
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final saveButton = AppButton(
                    label: 'Save',
                    icon: Icons.save_outlined,
                    secondary: true,
                    onPressed: () {
                      final ok = po.saveDraft(products: productList);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Purchase order saved as a draft.'
                                : po.errorMessage.value ??
                                      'Could not save the order.',
                          ),
                        ),
                      );
                    },
                  );
                  final closeButton = AppButton(
                    label: 'Close',
                    icon: Icons.close,
                    secondary: true,
                    onPressed: () {
                      po.resetForm();
                      if (!nav.goBack()) nav.select(0);
                    },
                  );
                  final confirmButton = AppButton(
                    label: 'Confirm And Finalize',
                    icon: Icons.check,
                    isLoading: busy,
                    onPressed: () async {
                      final billNo = po.billNoController.text.trim();
                      final ok = await po.confirmAndFinalize(
                        products: productList,
                      );
                      if (!context.mounted) return;
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Stock added from PO $billNo.',
                            ),
                          ),
                        );
                        nav.select(3);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              po.errorMessage.value ??
                                  'Could not finalize the order.',
                            ),
                          ),
                        );
                      }
                    },
                  );
                  if (constraints.maxWidth < 600) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        saveButton,
                        const SizedBox(height: 12),
                        closeButton,
                        const SizedBox(height: 12),
                        confirmButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: saveButton),
                      const SizedBox(width: 12),
                      Expanded(child: closeButton),
                      const SizedBox(width: 12),
                      Expanded(child: confirmButton),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}
