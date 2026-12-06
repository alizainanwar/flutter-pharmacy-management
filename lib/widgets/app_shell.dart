import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../theme/app_theme.dart';
import 'app_sidebar.dart';

/// App shell: light sidebar + light lavender content area,
/// in the Teacher-app style. Wide screens (>=900px) show the
/// sidebar docked on the left. Narrow screens (phone) show a
/// top bar with a menu button that opens the same sidebar
/// as a drawer.
///
/// The top bar is premium Teacher style on both: white with a
/// soft shadow, a purple accent bar + bold title, a pastel date
/// pill, a circular refresh button, and a glowing purple
/// "Add New" button.
class AppShell extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const AppShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    if (wide) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Obx(() {
          final nav = Get.find<NavController>();
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (nav.sidebarVisible.value)
                const SizedBox(width: 250, child: AppSidebar()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(title: title, actions: actions),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      );
    }
    // Narrow screens: the AppBar leading is the back arrow
    // whenever there is a previous section, and the drawer
    // hamburger (automatic) on Dashboard. The back button
    // takes priority — the drawer is one back tap away.
    return Obx(() {
      final nav = Get.find<NavController>();
      final canGoBack = nav.canGoBack;
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: 4,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.06),
          leading: canGoBack
              ? IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppTheme.primary,
                  ),
                  tooltip: 'Back',
                  onPressed: nav.goBack,
                )
              : null,
          title: _TitleBlock(title: title, fontSize: 20),
          actions: [
            const _RefreshButton(),
            const SizedBox(width: 6),
            ...?actions,
            const SizedBox(width: 8),
          ],
        ),
        drawer: const Drawer(
          backgroundColor: AppTheme.sidebarBg,
          child: AppSidebar(),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );
    });
  }
}

/// White top bar above the content on wide screens: bold title
/// with a purple accent bar on the left, a pastel date pill,
/// a circular refresh button and actions (e.g. Add New) on the
/// right. Soft shadow underneath, like the cards below it.
class _TopBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;

  const _TopBar({required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const _BackButton(),
          const _SidebarToggleButton(),
          const SizedBox(width: 10),
          Expanded(
            child: _TitleBlock(title: title, fontSize: 22),
          ),
          const _DatePill(),
          const SizedBox(width: 10),
          const _RefreshButton(),
          const SizedBox(width: 10),
          ...?actions,
        ],
      ),
    );
  }
}

/// Back arrow in the top bar on wide screens: shown only when
/// the nav history has a previous section (hidden on Dashboard).
/// Same circular pastel button as the sidebar toggle. Tapping
/// it goes back to the previous section instead of closing the
/// app. Renders nothing when there is nowhere to go back to.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return Obx(() {
      if (!nav.canGoBack) return const SizedBox.shrink();
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: AppTheme.pastel(AppTheme.primary),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: nav.goBack,
              customBorder: const CircleBorder(),
              child: Tooltip(
                message: 'Back',
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      );
    });
  }
}

/// Sidebar toggle in the top bar on wide screens: a clear
/// circular pastel button with a sidebar icon. Tapping it
/// hides the docked sidebar so the content takes the full
/// width; tapping again brings it back. The icon flips with
/// the state (menu_open = sidebar shown, menu = hidden).
class _SidebarToggleButton extends StatelessWidget {
  const _SidebarToggleButton();

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return Obx(() {
      final visible = nav.sidebarVisible.value;
      return Material(
        color: AppTheme.pastel(AppTheme.primary),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: nav.toggleSidebar,
          customBorder: const CircleBorder(),
          child: Tooltip(
            message: visible ? 'Hide sidebar' : 'Show sidebar',
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              child: Icon(
                visible ? Icons.menu_open : Icons.menu,
                size: 20,
                color: AppTheme.primary,
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Page title with a small purple vertical bar, like the
/// "Quick Access" / "Overview" section headers. The text
/// ellipsises instead of overflowing on narrow screens.
class _TitleBlock extends StatelessWidget {
  final String title;
  final double fontSize;

  const _TitleBlock({required this.title, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}

String _todayLabel() {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final now = DateTime.now();
  return '${days[now.weekday - 1]}, ${now.day} '
      '${months[now.month - 1]} ${now.year}';
}

/// Soft pastel-purple pill with a calendar icon and today's date.
class _DatePill extends StatelessWidget {
  const _DatePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.pastel(AppTheme.primary),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_today,
            size: 14,
            color: AppTheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            _todayLabel(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Refresh as a clean circular button in a light pastel tint,
/// instead of a bare icon.
class _RefreshButton extends StatelessWidget {
  const _RefreshButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.pastel(AppTheme.primary),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // One refresh reloads everything the dashboard shows:
          // products + movements, shops, invoices and (for the
          // admin) pending signups. Each load is a no-op
          // without a Supabase client.
          Get.find<InventoryController>().refreshAll();
          Get.find<ShopController>().loadShops();
          Get.find<TransferController>().loadInvoices();
          Get.find<AdminController>().loadPending();
        },
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: 'Refresh',
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            child: const Icon(
              Icons.refresh,
              size: 20,
              color: AppTheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Purple pill "Add New" button for the top bar, with a + icon
/// and a soft purple glow. On narrow phones it shrinks to just
/// a purple + circle so the page title is not squeezed and
/// truncated in the AppBar.
class AddNewButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const AddNewButton({
    super.key,
    required this.onPressed,
    this.label = 'Add New',
  });

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 600;
    if (narrow) {
      return IconButton(
        onPressed: onPressed,
        tooltip: label,
        icon: Container(
          decoration: BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.45),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.add, size: 20, color: Colors.white),
        ),
      );
    }
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: AppTheme.primary.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    );
  }
}
