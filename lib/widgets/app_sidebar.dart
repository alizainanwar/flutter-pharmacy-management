import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/nav_controller.dart';
import '../theme/app_theme.dart';

/// Dark navy sidebar, like the reference dashboards:
/// app title at the top, icon menu items, the active item in a
/// purple pill, and the user + logout at the bottom.
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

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
            color: AppTheme.sidebarBgDeep,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.sidebarActive,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(8),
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
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              final selected = nav.selectedIndex.value;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: NavController.labels.length,
                itemBuilder: (context, index) {
                  final active = index == selected;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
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
                              ? AppTheme.sidebarActive
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: AppTheme.sidebarActive
                                        .withValues(alpha: 0.45),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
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
                                  ? Colors.white
                                  : AppTheme.sidebarText,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              NavController.labels[index],
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : AppTheme.sidebarText,
                                fontSize: 15,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          const Divider(color: Colors.white12, height: 1),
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
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.sidebarActive,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 20,
                      ),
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
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          role.toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.sidebarText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.logout,
                      color: AppTheme.sidebarText,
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
