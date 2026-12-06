import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_glass_card.dart';

/// Shown to a signed-in user whose signup is still waiting for
/// the admin — or was rejected. They cannot use the app until the
/// admin approves them. Styled like the owner's dark auth screens
/// (same night background, glass card and gradient button) so the
/// whole entry flow feels like one design.
class PendingApprovalScreen extends StatelessWidget {
  final bool rejected;

  const PendingApprovalScreen({super.key, this.rejected = false});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final accent = rejected ? AppTheme.danger : AppTheme.cardOrange;

    return Scaffold(
      backgroundColor: AppTheme.authDark,
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AuthGlassCard(
                padding: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.35),
                              blurRadius: 25,
                            ),
                          ],
                        ),
                        child: Icon(
                          rejected
                              ? Icons.cancel_outlined
                              : Icons.hourglass_top,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      rejected
                          ? 'Account not approved'
                          : 'Waiting for admin approval',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rejected
                          ? 'Your signup was not approved. Please contact the pharmacy admin.'
                          : 'Your account was created. The admin will approve it soon — please wait, then log in again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      label: 'Log out',
                      icon: Icons.logout,
                      gradientColors: const [
                        AppTheme.authGreen,
                        AppTheme.authCyan,
                      ],
                      foregroundColor: AppTheme.authInkOnGradient,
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
