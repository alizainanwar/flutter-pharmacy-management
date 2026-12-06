import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/empty_state.dart';

/// Admin portal: signups waiting for approval. The admin picks a
/// role (Manager or Staff) to approve, or rejects the signup.
/// Only the admin ever opens this screen.
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = Get.find<AdminController>();
    return Obx(() {
      final users = admin.pendingUsers.toList();
      final loading = admin.isLoading.value;
      if (loading && users.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (users.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: EmptyState(
            icon: Icons.how_to_reg_outlined,
            title: 'No pending signups',
            subtitle: 'New Manager and Staff signups will show up here.',
            accent: AppTheme.cardTeal,
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.pastel(AppTheme.cardTeal),
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              boxShadow: [AppTheme.softShadow],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardTeal,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name.isEmpty ? user.email : user.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${user.email} • asked for ${user.role}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Three buttons side by side only fit on wider
                // screens — on a phone they stack vertically so
                // no label is ever squeezed or clipped.
                LayoutBuilder(
                  builder: (context, constraints) {
                    final approve = (String role) async {
                      final ok = await admin.approve(user, role);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? '${user.email} approved as ${role == 'manager' ? 'Manager' : 'Staff'}.'
                                : 'Could not approve. Try again.',
                          ),
                        ),
                      );
                    };
                    final reject = () async {
                      final ok = await admin.reject(user);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? '${user.email} rejected.'
                                : 'Could not reject. Try again.',
                          ),
                        ),
                      );
                    };
                    final buttons = <Widget>[
                      AppButton(
                        label: 'Manager',
                        onPressed: () => approve('manager'),
                      ),
                      AppButton(
                        label: 'Staff',
                        onPressed: () => approve('staff'),
                      ),
                      AppButton(
                        label: 'Reject',
                        secondary: true,
                        onPressed: reject,
                      ),
                    ];
                    if (constraints.maxWidth < 480) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < buttons.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            buttons[i],
                          ],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        for (var i = 0; i < buttons.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: buttons[i]),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
