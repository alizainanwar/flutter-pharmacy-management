import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Shown to a signed-in user whose signup is still waiting for
/// the admin — or was rejected. They cannot use the app until the
/// admin approves them.
class PendingApprovalScreen extends StatelessWidget {
  final bool rejected;

  const PendingApprovalScreen({super.key, this.rejected = false});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardRadius),
                  boxShadow: [AppTheme.softShadow],
                ),
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.pastel(
                            rejected
                                ? AppTheme.danger
                                : AppTheme.cardOrange,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Icon(
                          rejected
                              ? Icons.cancel_outlined
                              : Icons.hourglass_top,
                          size: 36,
                          color: rejected
                              ? AppTheme.danger
                              : AppTheme.cardOrange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      rejected
                          ? 'Account not approved'
                          : 'Waiting for admin approval',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rejected
                          ? 'Your signup was not approved. Please contact the pharmacy admin.'
                          : 'Your account was created. The admin will approve it soon — please wait, then log in again.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Log out',
                      icon: Icons.logout,
                      onPressed: () => auth.signOut(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
