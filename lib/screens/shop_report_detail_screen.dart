import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/inventory_controller.dart';
import '../controllers/reports_controller.dart';
import '../models/shop_report.dart';
import '../theme/app_theme.dart';
import '../widgets/date_filter_chip.dart';
import '../widgets/section_panel.dart';
import '../widgets/summary_card.dart';

/// What the report covers, in words: "today", "this month",
/// "this year", or the picked day ("6 Dec 2025").
String reportPeriodLabel(ReportPeriod period, DateTime? selectedDate) {
  switch (period) {
    case ReportPeriod.day:
      return 'today';
    case ReportPeriod.month:
      return 'this month';
    case ReportPeriod.year:
      return 'this year';
    case ReportPeriod.custom:
      final picked = selectedDate;
      return picked == null ? 'the picked day' : formatDayLabel(picked);
  }
}

/// What went to one shop in the report's current period: every
/// item sent to them, newest first, with the quantity, date and
/// amount. Opened by tapping the shop's card in Reports — the
/// period (Today / This month / This year / picked day) is the
/// one showing on Reports, so the detail always matches it.
class ShopReportDetailScreen extends StatelessWidget {
  final String shopId;
  final String shopName;

  const ShopReportDetailScreen({
    super.key,
    required this.shopId,
    required this.shopName,
  });

  @override
  Widget build(BuildContext context) {
    final reports = Get.find<ReportsController>();
    final inventory = Get.find<InventoryController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(shopName, overflow: TextOverflow.ellipsis),
      ),
      body: Obx(() {
        // Read every observable here first; the builders below
        // only get plain values (GetX gotcha).
        final products = inventory.products.toList();
        final names = {for (final p in products) p.id: p.name};
        final period = reports.period.value;
        final pickedDate = reports.selectedDate.value;
        final items = reports.sentItemsFor(shopId);
        final label = reportPeriodLabel(period, pickedDate);
        var totalValue = 0.0;
        var totalQty = 0;
        for (final m in items) {
          totalValue += m.price * m.quantity;
          totalQty += m.quantity;
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SummaryCard(
                label: 'Stock sent to $shopName ($label)',
                amount: 'Rs ${totalValue.toStringAsFixed(0)}',
                icon: Icons.store,
                accent: AppTheme.cardTeal,
              ),
              const SizedBox(height: 12),
              SummaryCard(
                label: 'Items sent',
                amount: '$totalQty pcs • ${items.length} lines',
                icon: Icons.local_shipping,
                accent: AppTheme.cardBlue,
              ),
              const SizedBox(height: 16),
              SectionPanel(
                title: 'Items sent $label',
                icon: Icons.history,
                headerColor: AppTheme.cardTeal,
                emptyText: 'Nothing sent to this shop $label.',
                children: items.map((m) {
                  final parts = <String>[
                    names[m.productId] ?? 'Medicine',
                    '${m.quantity} pcs',
                  ];
                  final date = m.createdAt;
                  if (date != null) parts.add(formatDayLabel(date));
                  if (m.batchNo.isNotEmpty) {
                    parts.add('Batch ${m.batchNo}');
                  }
                  return PanelRow(
                    label: parts.join(' • '),
                    amount: 'Rs ${(m.price * m.quantity).toStringAsFixed(0)}',
                    icon: Icons.arrow_upward,
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }),
    );
  }
}
