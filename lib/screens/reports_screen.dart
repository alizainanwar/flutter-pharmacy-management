import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/reports_controller.dart';
import '../models/shop_report.dart';
import '../models/stock_movement.dart';
import '../models/supplier_summary.dart';
import '../theme/app_theme.dart';
import '../widgets/date_filter_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_panel.dart';
import 'shop_report_detail_screen.dart';

/// Reports: the key numbers from the real inventory data, plus
/// a per-shop view — for today, this month or this year, how
/// much stock went to each shop, how much they paid and how
/// much is still pending.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    final reports = Get.find<ReportsController>();
    return Obx(() {
      final total = inventory.totalProducts;
      final low = inventory.lowStockCount;
      final todaySales = inventory.todaysSalesAmount;
      final monthSales = inventory.monthSalesAmount;
      final stockValue = inventory.stockValue;
      final todayMoves = inventory.todaysMovements;
      // Read the observables first, then pass plain values down.
      final period = reports.period.value;
      final pickedDate = reports.selectedDate.value;
      final rows = reports.rows;
      final productNames = {
        for (final p in inventory.products.toList()) p.id: p.name,
      };
      final purchaseSummaries = reports.purchaseSummaries;
      final expandedSupplier = reports.expandedPurchaseSupplier.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionPanel(
            title: 'Stock Report',
            icon: Icons.bar_chart,
            headerColor: AppTheme.cardPurple,
            children: [
              PanelRow(
                label: 'Total medicines',
                amount: '$total',
                icon: Icons.medication,
              ),
              PanelRow(
                label: 'Low stock items',
                amount: '$low',
                icon: Icons.warning_amber_rounded,
              ),
              PanelRow(
                label: 'Stock value (cost)',
                amount: 'Rs ${stockValue.toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionPanel(
            title: 'Sales Report',
            icon: Icons.point_of_sale,
            headerColor: AppTheme.cardBlue,
            children: [
              PanelRow(
                label: "Today's sales",
                amount: 'Rs ${todaySales.toStringAsFixed(0)}',
                icon: Icons.attach_money,
              ),
              PanelRow(
                label: 'Sales this month',
                amount: 'Rs ${monthSales.toStringAsFixed(0)}',
                icon: Icons.bar_chart,
              ),
              PanelRow(
                label: "Today's movements",
                amount: '$todayMoves',
                icon: Icons.swap_horiz,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionPanel(
            title: 'Per-Shop Report',
            icon: Icons.store,
            headerColor: AppTheme.cardTeal,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  _periodChip(
                    label: 'Today',
                    selected: period == ReportPeriod.day,
                    onTap: () =>
                        reports.selectPeriod(ReportPeriod.day),
                  ),
                  _periodChip(
                    label: 'This month',
                    selected: period == ReportPeriod.month,
                    onTap: () =>
                        reports.selectPeriod(ReportPeriod.month),
                  ),
                  _periodChip(
                    label: 'This year',
                    selected: period == ReportPeriod.year,
                    onTap: () =>
                        reports.selectPeriod(ReportPeriod.year),
                  ),
                  DateFilterChip(
                    selectedDate: pickedDate,
                    selected: period == ReportPeriod.custom,
                    onDatePicked: (date) => reports.selectDate(date),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (period == ReportPeriod.custom && pickedDate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Showing ${formatDayLabel(pickedDate)} — tap Today, '
                    'This month or This year to go back.',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 13,
                    ),
                  ),
                ),
              if (rows.isEmpty)
                EmptyState(
                  icon: Icons.store_outlined,
                  title: period == ReportPeriod.custom
                      ? 'No transfers on this date'
                      : 'No transfers in this period',
                  subtitle: period == ReportPeriod.custom
                      ? 'Pick another date from the calendar, or go back '
                          'to Today, This month or This year.'
                      : 'Transfer stock to a shop and it shows up here.',
                  accent: AppTheme.cardTeal,
                )
              else
                for (final row in rows)
                  _shopRow(
                    row,
                    () => Get.to(
                      () => ShopReportDetailScreen(
                        shopId: row.shopId,
                        shopName: row.shopName,
                      ),
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 14),
          SectionPanel(
            title: 'Purchases Report',
            icon: Icons.shopping_bag,
            headerColor: AppTheme.cardGreen,
            emptyText: period == ReportPeriod.custom
                ? 'No purchases on this date'
                : 'No purchases in this period',
            children: [
              if (period == ReportPeriod.custom &&
                  pickedDate != null &&
                  purchaseSummaries.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Showing ${formatDayLabel(pickedDate)}.',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 13,
                    ),
                  ),
                ),
              for (final summary in purchaseSummaries)
                _supplierRow(
                  summary,
                  reports.purchasesFor(summary.name),
                  productNames,
                  expandedSupplier == summary.name,
                  () => reports.togglePurchaseSupplier(summary.name),
                ),
            ],
          ),
        ],
      );
    });
  }

  Widget _periodChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.pastel(AppTheme.primary),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primary : AppTheme.muted,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? AppTheme.primary : AppTheme.border,
      ),
      showCheckmark: false,
    );
  }

  /// One shop's numbers: stock sent (by value), paid and pending.
  /// Tapping the card opens what actually went to that shop in
  /// this period — product, quantity, date and amount per item.
  Widget _shopRow(ShopReportRow row, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: AppTheme.pastel(AppTheme.cardTeal),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.shopName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _amountLine(
                    'Stock sent',
                    'Rs ${row.stockValue.toStringAsFixed(0)}',
                    AppTheme.ink,
                  ),
                  const SizedBox(height: 4),
                  _amountLine(
                    'Paid',
                    'Rs ${row.paid.toStringAsFixed(0)}',
                    AppTheme.cardGreen,
                  ),
                  const SizedBox(height: 4),
                  _amountLine(
                    'Pending',
                    'Rs ${row.pending.toStringAsFixed(0)}',
                    AppTheme.amber,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One supplier's purchases in this period: tapping the row
  /// expands it to the items bought from that company —
  /// product, quantity, date and cost per item.
  Widget _supplierRow(
    SupplierSummary summary,
    List<StockMovement> items,
    Map<String, String> productNames,
    bool expanded,
    VoidCallback onToggle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                const Icon(
                  Icons.business,
                  size: 16,
                  color: AppTheme.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ink,
                        ),
                      ),
                      Text(
                        '${summary.purchaseCount} purchases'
                        ' • ${summary.totalQuantity} pcs',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Rs ${summary.totalSpent.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                    ),
                  ),
                ),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: AppTheme.muted,
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          ...items.map((m) {
            final parts = <String>[
              productNames[m.productId] ?? 'Medicine',
              '${m.quantity} pcs',
            ];
            final date = m.createdAt;
            if (date != null) parts.add(formatDayLabel(date));
            if (m.batchNo.isNotEmpty) parts.add('Batch ${m.batchNo}');
            return Padding(
              padding: const EdgeInsets.only(left: 24),
              child: PanelRow(
                label: parts.join(' • '),
                amount: 'Rs ${(m.price * m.quantity).toStringAsFixed(0)}',
                icon: Icons.add_circle_outline,
              ),
            );
          }),
      ],
    );
  }

  Widget _amountLine(String label, String amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.muted)),
        Flexible(
          child: Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
