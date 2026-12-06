import 'package:flutter/material.dart';
import 'package:flutter_pharmacy_management/theme/app_theme.dart';
import 'package:flutter_pharmacy_management/widgets/horizontal_card_row.dart';
import 'package:flutter_pharmacy_management/widgets/stat_card.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 6 compact Overview cards in the hero, with the same
/// titles, values and subtitles the dashboard builds: some
/// titles wrap to one line ("Medicines") and some to two
/// ("Today's Sales"), and the values differ in length.
List<StatCard> _overviewCards() => const [
  StatCard(
    title: 'Medicines',
    value: '2',
    icon: Icons.medication,
    accent: AppTheme.cardGreen,
    subtitle: 'Total products',
    compact: true,
  ),
  StatCard(
    title: "Today's Sales",
    value: 'Rs 0',
    icon: Icons.point_of_sale,
    accent: AppTheme.cardBlue,
    subtitle: '0 sales today',
    compact: true,
  ),
  StatCard(
    title: 'Sales Of Month',
    value: 'Rs 600',
    icon: Icons.bar_chart,
    accent: AppTheme.cardLightGreen,
    subtitle: 'This month',
    compact: true,
  ),
  StatCard(
    title: 'Stock Shortage',
    value: '1',
    icon: Icons.warning_amber_rounded,
    accent: AppTheme.cardOrange,
    subtitle: 'Low stock items',
    compact: true,
  ),
  StatCard(
    title: 'Stock Value',
    value: 'Rs 1300',
    icon: Icons.account_balance_wallet,
    accent: AppTheme.cardPurple,
    subtitle: 'At cost price',
    compact: true,
  ),
  StatCard(
    title: "Today's Movements",
    value: '2',
    icon: Icons.swap_horiz,
    accent: AppTheme.cardTeal,
    subtitle: 'Stock in + out today',
    compact: true,
  ),
];

void main() {
  testWidgets('all 6 compact Overview cards are exactly the same size',
      (tester) async {
    // Phone width: narrow cards (140 px), like the hero on a
    // phone where the owner saw the size difference.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: HorizontalCardRow(
              cardWidth: 140,
              children: _overviewCards(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final sizes = [
      for (final card in _overviewCards())
        tester.getSize(find.byWidget(card)),
    ];
    expect(sizes.length, 6);
    for (final size in sizes) {
      expect(size.width, 140);
      expect(size.height, StatCard.compactHeight);
    }
    // Every card identical to the first — no card may grow or
    // shrink with its own title, value or subtitle.
    for (final size in sizes.skip(1)) {
      expect(size, sizes.first);
    }
  });

  testWidgets('compact cards stay the same size on desktop width too',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1280,
            child: HorizontalCardRow(
              cardWidth: 200,
              children: _overviewCards(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final sizes = [
      for (final card in _overviewCards())
        tester.getSize(find.byWidget(card)),
    ];
    for (final size in sizes) {
      expect(size.width, 200);
      expect(size.height, StatCard.compactHeight);
    }
    for (final size in sizes.skip(1)) {
      expect(size, sizes.first);
    }
  });

  testWidgets('a very long value never changes a compact card size',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: HorizontalCardRow(
              cardWidth: 140,
              children: const [
                StatCard(
                  title: "Today's Sales",
                  value: 'Rs 123456789',
                  icon: Icons.point_of_sale,
                  accent: AppTheme.cardBlue,
                  subtitle: '999 sales today',
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(StatCard));
    expect(size.width, 140);
    expect(size.height, StatCard.compactHeight);
  });

  testWidgets('autoScroll row starts at offset 0 for the first 3 s',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: HorizontalCardRow(
              cardWidth: 150,
              autoScroll: true,
              children: const [Text('A'), Text('B'), Text('C')],
            ),
          ),
        ),
      ),
    );
    final scrollView = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
    final controller = scrollView.controller!;
    expect(controller.offset, 0);
    // The first card stays fully visible for 3 s after opening.
    for (var i = 0; i < 29; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(controller.offset, 0);
  });
}
