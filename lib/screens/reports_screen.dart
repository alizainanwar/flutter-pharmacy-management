import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/reports_controller.dart';
import '../models/shop_report.dart';
import '../theme/app_theme.dart';
import '../widgets/date_filter_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_panel.dart';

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
                  _shopRow(row),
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
  Widget _shopRow(ShopReportRow row) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.pastel(AppTheme.cardTeal),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.shopName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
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
