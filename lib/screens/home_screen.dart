import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/transfer_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_section.dart';
import '../widgets/horizontal_card_row.dart';
import '../widgets/notifications_panel.dart';
import '../widgets/quick_access_card.dart';
import '../widgets/section_panel.dart';
import '../widgets/stat_card.dart';

/// Dashboard in the Teacher-app style the owner asked for:
/// greeting header (avatar + Good Morning + real name + bell),
/// the purple Welcome Back hero card holding the Welcome Back
/// text and the compact Overview row side by side in one row,
/// Quick Access cards, then the Today's Sell / Purchase /
/// Low Stock panels. The Overview lives only inside the hero
/// card now — the separate Overview section below Quick Access
/// was removed.
/// All colors are FLAT solid — no gradients.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final inventory = Get.find<InventoryController>();
    final transfer = Get.find<TransferController>();
    final admin = Get.find<AdminController>();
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
      // Bell badge: low stock + invoices awaiting payment +
      // signups waiting for approval (admin only).
      final notificationCount =
          lowProducts.length +
          transfer.pendingInvoices.length +
          (auth.isAdmin ? admin.pendingUsers.length : 0);
      final name = auth.displayName.value;
      final displayName = (name != null && name.isNotEmpty)
          ? name
          : auth.sellerName;
      final names = {for (final p in products) p.id: p.name};
      final todayOut = todayMoves.where((m) => m.type == 'out').toList();
      final todayIn = todayMoves.where((m) => m.type == 'in').toList();

      final isStaff = auth.isStaff;

      // Quick Access: no open sell any more — the owner only
      // transfers stock to shops, so the Sell card is gone and
      // a Transfer card takes its place. Staff only see the
      // cards they may open (no Transfer, no Add Stock, no
      // Reports).
      final quickAccess = <Widget>[
        QuickAccessCard(
          title: 'Medicines',
          subtitle: 'View & manage',
          icon: Icons.medication,
          accent: AppTheme.primary,
          onTap: () => nav.select(1),
        ),
        if (!isStaff)
          QuickAccessCard(
            title: 'Add Stock',
            subtitle: 'New stock arrivals',
            icon: Icons.inventory_2,
            accent: AppTheme.cardTeal,
            // There is one Medicines list now — picking a
            // product there opens its detail with Add Stock.
            onTap: () => nav.select(1),
          ),
        if (!isStaff)
          QuickAccessCard(
            title: 'Transfer',
            subtitle: 'Send stock to a shop',
            icon: Icons.swap_horiz,
            accent: AppTheme.cardBlue,
            onTap: () => nav.select(6),
          ),
        QuickAccessCard(
          title: 'Shops',
          subtitle: 'Your stores',
          icon: Icons.store,
          accent: AppTheme.cardOrange,
          onTap: () => nav.select(4),
        ),
        QuickAccessCard(
          title: 'Sales',
          subtitle: "Today's sales",
          icon: Icons.receipt_long,
          accent: AppTheme.cardPink,
          onTap: () => nav.select(2),
        ),
        if (!isStaff)
          QuickAccessCard(
            title: 'Reports',
            subtitle: 'Stats & insights',
            icon: Icons.bar_chart,
            accent: AppTheme.cardGreen,
            onTap: () => nav.select(5),
          ),
      ];

      // The 6 stat cards, compact, for the small row inside
      // the Welcome Back hero card.
      List<Widget> buildStats() => <Widget>[
        StatCard(
          title: 'Medicines',
          value: '$total',
          icon: Icons.medication,
          accent: AppTheme.cardGreen,
          subtitle: 'Total products',
          onTap: () => nav.select(1),
          index: 0,
          compact: true,
        ),
        StatCard(
          title: "Today's Sales",
          value: 'Rs ${todaySales.toStringAsFixed(0)}',
          icon: Icons.point_of_sale,
          accent: AppTheme.cardBlue,
          subtitle: '${todayOut.length} sales today',
          index: 1,
          compact: true,
        ),
        StatCard(
          title: 'Sales Of Month',
          value: 'Rs ${monthSales.toStringAsFixed(0)}',
          icon: Icons.bar_chart,
          accent: AppTheme.cardLightGreen,
          subtitle: 'This month',
          index: 2,
          compact: true,
        ),
        StatCard(
          title: 'Stock Shortage',
          value: '$lowCount',
          icon: Icons.warning_amber_rounded,
          accent: AppTheme.cardOrange,
          subtitle: 'Low stock items',
          onTap: () => nav.select(1),
          index: 3,
          compact: true,
        ),
        StatCard(
          title: 'Stock Value',
          value: 'Rs ${stockValue.toStringAsFixed(0)}',
          icon: Icons.account_balance_wallet,
          accent: AppTheme.cardPurple,
          subtitle: 'At cost price',
          index: 4,
          compact: true,
        ),
        StatCard(
          title: "Today's Movements",
          value: '${todayMoves.length}',
          icon: Icons.swap_horiz,
          accent: AppTheme.cardTeal,
          subtitle: 'Stock in + out today',
          index: 5,
          compact: true,
        ),
      ];

      final compactStats = buildStats();

      final sellPanel = SectionPanel(
        title: "Today's Sell",
        icon: Icons.point_of_sale,
        headerColor: AppTheme.cardBlue,
        emptyText: 'No sales today yet.',
        children: todayOut
            .map(
              (m) => PanelRow(
                label: names[m.productId] ?? 'Medicine',
                amount: '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                icon: Icons.remove_circle_outline,
                amountColor: AppTheme.cardBlue,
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
                amount: '${m.quantity} x Rs ${m.price.toStringAsFixed(0)}',
                icon: Icons.add_circle_outline,
                amountColor: AppTheme.cardGreen,
              ),
            )
            .toList(),
      );

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Quick Access is a plain 2-column grid, like it was
          // before the horizontal-scroll change. The compact
          // Overview row inside the hero stays horizontal and
          // drifts on its own, using narrower cards.
          final compactStatCardWidth = width >= 900 ? 200.0 : 140.0;
          final panelsWide = width >= 700;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GreetingHeader(
                name: displayName,
                notificationCount: notificationCount,
                onBellTap: () => showNotificationsPanel(context),
              ),
              const SizedBox(height: 16),
              // The hero holds one row: the Welcome Back text,
              // then the compact Overview cards scrolling on
              // the right, all inside the purple container.
              _WelcomeHeroCard(
                compactStats: compactStats,
                compactStatCardWidth: compactStatCardWidth,
              ),
              const SizedBox(height: 24),
              DashboardSection(
                title: 'Quick Access',
                color: Colors.white,
                children: [
                  // Content-sized rows instead of a GridView with
                  // a fixed mainAxisExtent: each row is as tall as
                  // its tallest card (IntrinsicHeight), so a
                  // subtitle wrapping to two lines on a narrow
                  // phone can never overflow the card bottom.
                  // 3 cards per row on desktop, 2 on phones.
                  _QuickAccessGrid(cards: quickAccess, columns: width >= 900 ? 3 : 2),
                ],
              ),
              const SizedBox(height: 24),
              DashboardSection(
                title: "Today's Activity",
                color: Colors.white,
                children: [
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
                            amountColor: AppTheme.amber,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ],
          );
        },
      );
    });
  }
}

/// Greeting header: circular avatar with a purple ring, the
/// time-of-day greeting above the real user name, and a bell
/// in a white rounded square. Tapping the bell opens the
/// notifications panel; the red badge shows how many alerts
/// there are, and is hidden when there are none.
class _GreetingHeader extends StatelessWidget {
  final String name;
  final int notificationCount;
  final VoidCallback onBellTap;

  const _GreetingHeader({
    required this.name,
    required this.notificationCount,
    required this.onBellTap,
  });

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
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBellTap,
            borderRadius: BorderRadius.circular(14),
            child: Stack(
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
                if (notificationCount > 0)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.danger,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        notificationCount > 9
                            ? '9+'
                            : '$notificationCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Solid purple welcome hero card, like the reference:
/// a translucent date pill, big "Welcome Back!", a subtitle,
/// and the compact Overview row scrolling in the empty purple
/// space, with a small quiet "Overview" label above the cards.
/// Large translucent circles decorate the flat purple background.
/// On wide screens the Welcome Back text and the Overview row
/// sit side by side in one row; on narrow phones (<600px) the
/// card STACKS vertically — Welcome Back on top, Overview below
/// — so the date pill and the heading are never cut off.
class _WelcomeHeroCard extends StatelessWidget {
  final List<Widget> compactStats;
  final double compactStatCardWidth;

  const _WelcomeHeroCard({
    required this.compactStats,
    required this.compactStatCardWidth,
  });

  /// The Welcome Back text block: date pill, heading, subtitle.
  /// [narrow] shrinks the heading so it fits one line on phones.
  Widget _welcomeBlock(bool narrow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
        Text(
          'Welcome Back!',
          style: TextStyle(
            color: Colors.white,
            fontSize: narrow ? 24 : 28,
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
    );
  }

  /// The compact Overview row: quiet label above the scrolling
  /// stat cards. The row scrolls horizontally, so it never
  /// overflows no matter how narrow the card gets.
  Widget _overviewBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Overview',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        HorizontalCardRow(
          cardWidth: compactStatCardWidth,
          autoScroll: true,
          children: compactStats,
        ),
      ],
    );
  }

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 600;
                if (narrow) {
                  // Phones: stack — Welcome Back on top, the
                  // Overview row below, same purple container.
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _welcomeBlock(true),
                      const SizedBox(height: 18),
                      _overviewBlock(),
                    ],
                  );
                }
                // Wide: one row — Welcome Back left, Overview
                // scrolling on the right.
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 1, child: _welcomeBlock(false)),
                    const SizedBox(width: 18),
                    Expanded(flex: 2, child: _overviewBlock()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _heroDateLabel() {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final now = DateTime.now();
  return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
}

/// Quick Access cards in content-sized rows: each row is as
/// tall as its tallest card, so no card ever clips its content
/// the way a fixed-height grid cell did ("BOTTOM OVERFLOWED BY
/// 6.0 PIXELS" on a narrow phone when a subtitle wrapped).
class _QuickAccessGrid extends StatelessWidget {
  final List<Widget> cards;
  final int columns;

  const _QuickAccessGrid({required this.cards, required this.columns});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final rowCards = cards.sublist(
        i,
        (i + columns).clamp(0, cards.length),
      );
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < rowCards.length; j++) ...[
                if (j > 0) const SizedBox(width: 12),
                Expanded(child: rowCards[j]),
              ],
            ],
          ),
        ),
      );
      if (i + columns < cards.length) {
        rows.add(const SizedBox(height: 12));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
