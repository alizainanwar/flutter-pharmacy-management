import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../models/stock_movement.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_card.dart';
import '../widgets/price_field.dart';

String _dateLabel(DateTime? date) {
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// Edit an existing stock-in entry. Prefilled with the entry's
/// current values — a wrong quantity, cost, supplier, batch
/// number, expiry date or pack size can be corrected here.
/// Stock on hand is NOT edited directly: it is derived from
/// stock movements, so saving recomputes it automatically.
class EditStockScreen extends StatelessWidget {
  final StockMovement movement;

  final _quantityController = TextEditingController();
  final _supplierController = TextEditingController();
  final _batchController = TextEditingController();
  final _packSizeController = TextEditingController();
  late final TextEditingController _costController;

  /// Expiry date picked with the date picker; null means the
  /// stock has no expiry recorded.
  final _expiryDate = Rxn<DateTime>();

  EditStockScreen({super.key, required this.movement}) {
    _quantityController.text = movement.quantity.toString();
    _costController = TextEditingController(
      text: movement.price == movement.price.roundToDouble()
          ? movement.price.toInt().toString()
          : movement.price.toString(),
    );
    _supplierController.text = movement.supplier;
    _batchController.text = movement.batchNo;
    _packSizeController.text = movement.packSize;
    _expiryDate.value = movement.expiryDate;
  }

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Stock')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormCard(
          title: 'Edit Stock Entry',
          icon: Icons.edit,
          accent: AppTheme.cardTeal,
          child: Column(
            children: [
              AppTextField(
                controller: _quantityController,
                label: 'Quantity',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _supplierController,
                label: 'Supplier name',
                hint: 'e.g. ABC Pharma',
              ),
              const SizedBox(height: 12),
              PriceField(controller: _costController, label: 'Cost per unit'),
              const SizedBox(height: 12),
              AppTextField(
                controller: _batchController,
                label: 'Serial / Batch No',
                hint: 'e.g. B-2026-118',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _packSizeController,
                label: 'Pack Size',
                hint: 'e.g. 10 tablets',
              ),
              const SizedBox(height: 12),
              Obx(() {
                final expiry = _expiryDate.value;
                return InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: expiry ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) _expiryDate.value = picked;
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
                            expiry == null
                                ? 'Expiry date (optional)'
                                : 'Expiry: ${_dateLabel(expiry)}',
                            style: TextStyle(
                              color: expiry == null
                                  ? AppTheme.muted
                                  : AppTheme.ink,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (expiry != null)
                          IconButton(
                            icon: const Icon(
                              Icons.clear,
                              size: 18,
                              color: AppTheme.muted,
                            ),
                            tooltip: 'Clear expiry date',
                            onPressed: () => _expiryDate.value = null,
                          ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save Changes',
                icon: Icons.check,
                onPressed: () async {
                  final quantity =
                      int.tryParse(_quantityController.text.trim()) ?? 0;
                  if (quantity <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a quantity above 0.'),
                      ),
                    );
                    return;
                  }
                  final cost =
                      double.tryParse(_costController.text.trim()) ?? 0;
                  if (cost < 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cost cannot be negative.'),
                      ),
                    );
                    return;
                  }
                  final ok = await inventory.updateMovement(
                    movement,
                    quantity: quantity,
                    cost: cost,
                    supplier: _supplierController.text,
                    batchNo: _batchController.text,
                    expiryDate: _expiryDate.value,
                    packSize: _packSizeController.text,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    Get.back();
                    Get.snackbar('Saved', 'Stock updated.');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update stock. Try again.'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
