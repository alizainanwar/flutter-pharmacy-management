import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/quick_access_card.dart';
import '../widgets/section_panel.dart';
import '../widgets/stat_card.dart';

/// Dashboard in the Teacher-app style the owner asked for:
/// greeting header (avatar + Good Morning + real name + bell),
/// a solid purple welcome hero card, pastel Quick Access cards,
/// then the real stat numbers and the Today's Sell / Purchase /
/// Low Stock panels. All colors are FLAT solid — no gradients.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final inventory = Get.find<InventoryController>();
    final nav = Get.find<NavController>();

    return Obx(() {
      // Read the observables first, then pass plain values down.
      final products = inventory.products.toList();
      final total = inventory.totalProducts;
      final lowCount = inventory.lowStockCount;
      final lowProducts = inventory.lowStockProducts;
      final todayMoves = inventory.todaysMovementsList;
      final todaySales = inventory.todaysSalesAmount;
      final monthSales = inventory.monthSalesAmount;
      final stockValue = inventory.stockValue;
      final name = auth.displayName.value;
      final displayName =
          (name != null && name.isNotEmpty) ? name : auth.sellerName;
      final names = {for (final p in products) p.id: p.name};
      final todayOut =
          todayMoves.where((m) => m.type == 'out').toList();
      final todayIn = todayMoves.where((m) => m.type == 'in').toList();

      final quickAccess = <Widget>[
        QuickAccessCard(
          title: 'Medicines',
          subtitle: 'View & manage',
          icon: Icons.medication,
          accent: AppTheme.primary,
          onTap: () => nav.select(1),
        ),
        QuickAccessCard(
          title: 'Add Stock',
          subtitle: 'New stock arrivals',
          icon: Icons.inventory_2,
          accent: AppTheme.cardTeal,
          onTap: () => nav.select(2),
        ),
        QuickAccessCard(
          title: 'Sell',
          subtitle: 'Sell a medicine',
          icon: Icons.point_of_sale,
          accent: AppTheme.cardBlue,
          onTap: () => nav.select(1),
        ),
        QuickAccessCard(
          title: 'Shops',
          subtitle: 'Your stores',
          icon: Icons.store,
          accent: AppTheme.cardOrange,
          onTap: () => nav.select(5),
        ),
        QuickAccessCard(
          title: 'Sales',
          subtitle: "Today's sales",
          icon: Icons.receipt_long,
          accent: AppTheme.cardPink,
          onTap: () => nav.select(3),
        ),
        QuickAccessCard(
          title: 'Reports',
          subtitle: 'Stats & insights',
          icon: Icons.bar_chart,
          accent: AppTheme.cardGreen,
          onTap: () => nav.select(6),
        ),
      ];

      final stats = <Widget>[
        StatCard(
          title: 'Medicines',
          value: '$total',
          icon: Icons.medication,
          accent: AppTheme.cardGreen,
          subtitle: 'Total products',
          onTap: () => nav.select(1),
          index: 0,
        ),
        StatCard(
          title: "Today's Sales",
          value: 'Rs ${todaySales.toStringAsFixed(0)}',
          icon: Icons.point_of_sale,
          accent: AppTheme.cardBlue,
          subtitle: '${todayOut.length} sales today',
          index: 1,
        ),
        StatCard(
          title: 'Sales Of Month',
          value: 'Rs ${monthSales.toStringAsFixed(0)}',
          icon: Icons.bar_chart,
          accent: AppTheme.cardLightGreen,
          subtitle: 'This month',
          index: 2,
        ),
        StatCard(
          title: 'Stock Shortage',
          value: '$lowCount',
          icon: Icons.warning_amber_rounded,
          accent: AppTheme.cardOrange,
          subtitle: 'Low stock items',
          onTap: () => nav.select(2),
          index: 3,
        ),
        StatCard(
          title: 'Stock Value',
          value: 'Rs ${stockValue.toStringAsFixed(0)}',
          icon: Icons.account_balance_wallet,
          accent: AppTheme.cardPurple,
          subtitle: 'At cost price',
          index: 4,
        ),
        StatCard(
          title: "Today's Movements",
          value: '${todayMoves.length}',
          icon: Icons.swap_horiz,
          accent: AppTheme.cardTeal,
          subtitle: 'Stock in + out today',
          index: 5,
        ),
      ];

      final sellPanel = SectionPanel(
        title: "Today's Sell",
        icon: Icons.point_of_sale,
        headerColor: AppTheme.cardBlue,
        emptyText: 'No sales today yet.',
        children: todayOut
            .map(
              (m) => PanelRow(
                label: names[m.productId] ?? 'Medicine',
                amount:
                    '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                icon: Icons.remove_circle_outline,
              ),
            )
            .toList(),
      );
      final buyPanel = SectionPanel(
        title: "Today's Purchase",
        icon: Icons.shopping_cart,
        headerColor: AppTheme.cardGreen,
        emptyText: 'No stock arrived today yet.',
        children: todayIn
            .map(
              (m) => PanelRow(
                label: names[m.productId] ?? 'Medicine',
                amount:
                    '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                icon: Icons.add_circle_outline,
              ),
            )
            .toList(),
      );

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Quick Access: 2 columns on phones, 3 on desktop.
          final qaCols = width >= 900 ? 3 : 2;
          // Stat cards: 1 per row on phones, 2 on tablets, 3 desktop.
          final statCols = width >= 900 ? 3 : width >= 560 ? 2 : 1;
          final panelsWide = width >= 700;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GreetingHeader(name: displayName),
              const SizedBox(height: 16),
              const _WelcomeHeroCard(),
              const SizedBox(height: 22),
              const _SectionTitle('Quick Access'),
              const SizedBox(height: 12),
              ..._cardRows(quickAccess, qaCols),
              const SizedBox(height: 22),
              const _SectionTitle('Overview'),
              const SizedBox(height: 12),
              ..._cardRows(stats, statCols),
              const SizedBox(height: 22),
              const _SectionTitle("Today's Activity"),
              const SizedBox(height: 12),
              if (panelsWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: sellPanel),
                    const SizedBox(width: 16),
                    Expanded(child: buyPanel),
                  ],
                )
              else
                Column(
                  children: [
                    sellPanel,
                    const SizedBox(height: 16),
                    buyPanel,
                  ],
                ),
              const SizedBox(height: 16),
              SectionPanel(
                title: 'Low Stock Medicines',
                icon: Icons.warning_amber_rounded,
                headerColor: AppTheme.amber,
                emptyText:
                    'All medicines are stocked above their threshold.',
                children: lowProducts
                    .map(
                      (p) => PanelRow(
                        label: p.name,
                        amount:
                            '${p.stockQuantity} / ${p.minStock} ${p.unit}',
                        icon: Icons.medication,
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      );
    });
  }
}

/// Chunk [cards] into rows of [cols] cards each, so every card
/// sizes to its content — no fixed aspect ratio, so nothing can
/// be clipped on a phone (the old 3.4 aspect cut the stat-card
/// numbers off at the bottom).
List<Widget> _cardRows(List<Widget> cards, int cols) {
  final rows = <Widget>[];
  for (var i = 0; i < cards.length; i += cols) {
    final end = (i + cols).clamp(0, cards.length);
    final chunk = cards.sublist(i, end);
    rows.add(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var j = 0; j < chunk.length; j++) ...[
            if (j > 0) const SizedBox(width: 16),
            Expanded(child: chunk[j]),
          ],
          // Fill a short last row so its cards keep their width.
          for (var k = chunk.length; k < cols; k++) ...[
            const SizedBox(width: 16),
            const Expanded(child: SizedBox()),
          ],
        ],
      ),
    );
    if (end < cards.length) rows.add(const SizedBox(height: 16));
  }
  return rows;
}

/// Section header: a small purple vertical bar + bold black text,
/// like the "Quick Access" header in the reference.
class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

/// Greeting header: circular avatar with a purple ring, the
/// time-of-day greeting above the real user name, and a bell
/// in a white rounded square with a red dot.
class _GreetingHeader extends StatelessWidget {
  final String name;

  const _GreetingHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primary, width: 2),
          ),
          padding: const EdgeInsets.all(2),
          child: const CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.primary,
            child: Icon(Icons.person, color: Colors.white, size: 26),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting 👋',
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
                boxShadow: [AppTheme.softShadow],
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppTheme.ink,
                size: 24,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppTheme.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Solid purple welcome hero card, like the reference:
/// a translucent date pill, big "Welcome Back!", a subtitle,
/// and a medication icon in a translucent white rounded square.
/// Large translucent circles decorate the flat purple background.
class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.heroPurple,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [AppTheme.glowShadow(AppTheme.heroPurple)],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 70,
            bottom: -80,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _heroDateLabel(),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ready for a productive day?',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: const Icon(
                    Icons.medication,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _heroDateLabel() {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final now = DateTime.now();
  return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
}
