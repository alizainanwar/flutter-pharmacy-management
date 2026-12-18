import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/nav_controller.dart';
import '../theme/app_theme.dart';

/// Light sidebar in the Teacher-app style: white background,
/// dark text, icon menu items grouped under small section
/// headers (MAIN / BUSINESS / INSIGHTS), and the active item
/// in a light purple tint with purple text — the same look as
/// the rest of the app. User + logout sit at the bottom.
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  /// Menu groups: section header + the NavController indices
  /// that belong to it. Transfers, Invoices, Suppliers and
  /// Purchase Order sit under BUSINESS; Approvals has its own
  /// ADMIN group and only shows for the admin.
  static const _groups = <({String title, List<int> items})>[
    (title: 'MAIN', items: [0, 1]),
    (title: 'BUSINESS', items: [2, 3, 4, 6, 7, 9, 10]),
    (title: 'INSIGHTS', items: [5]),
  ];

  static const _adminGroup = (
    title: 'ADMIN',
    items: [NavController.approvalsIndex],
  );

  Widget _menuItem(
    BuildContext context,
    NavController nav,
    int index,
    bool active,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          nav.select(index);
          // Close the drawer on narrow screens.
          if (Scaffold.of(context).hasDrawer) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: active
                ? AppTheme.sidebarActiveBg
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              Icon(
                NavController.icons[index],
                color: active
                    ? AppTheme.sidebarActiveText
                    : AppTheme.sidebarText,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  NavController.labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active
                        ? AppTheme.sidebarActiveText
                        : AppTheme.sidebarText,
                    fontSize: 15,
                    fontWeight: active
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    final auth = Get.find<AuthController>();
    return Container(
      color: AppTheme.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.border),
              ),
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(9),
                  child: const Icon(
                    Icons.local_pharmacy,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Pharmacy Manager',
                    style: TextStyle(
                      color: AppTheme.sidebarTitle,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              final selected = nav.selectedIndex.value;
              final isStaff = auth.isStaff;
              // Staff never see Transfers, Invoices, Reports,
              // Approvals or Purchase Order in the menu — the nav
              // guard redirects them even if they are asked for
              // programmatically.
              List<({String title, List<int> items})> visibleGroups(
                List<({String title, List<int> items})> all,
              ) {
                if (!isStaff) return all;
                return all
                    .map(
                      (g) => (
                        title: g.title,
                        items: g.items
                            .where(
                              (i) => !NavController.staffRestrictedIndices
                                  .contains(i),
                            )
                            .toList(),
                      ),
                    )
                    .where((g) => g.items.isNotEmpty)
                    .toList();
              }

              final groups = visibleGroups([
                ..._groups,
                if (auth.isAdmin) _adminGroup,
              ]);
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                children: [
                  for (var g = 0; g < groups.length; g++) ...[
                    if (g > 0) const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                      child: Text(
                        groups[g].title,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    for (final index in groups[g].items)
                      _menuItem(
                        context,
                        nav,
                        index,
                        index == selected,
                      ),
                  ],
                ],
              );
            }),
          ),
          const Divider(color: AppTheme.border, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(() {
              final name = auth.displayName.value;
              final role = auth.displayRole;
              final label = name == null || name.isEmpty
                  ? 'Logged in as $role'
                  : name;
              return Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.primary,
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          role.toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.logout,
                      color: AppTheme.muted,
                      size: 20,
                    ),
                    tooltip: 'Logout',
                    onPressed: () => auth.signOut(),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
