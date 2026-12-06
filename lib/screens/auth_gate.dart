import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'main_screen.dart';
import 'pending_approval_screen.dart';

/// Shows the main shell once a session exists AND the role has
/// loaded. While the role is loading a spinner shows instead of
/// the app — so the header never flashes the wrong 'staff' role.
/// Pending or rejected signups see the waiting screen, not the app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      if (!auth.isLoggedIn) return LoginScreen();
      if (!auth.roleLoaded.value) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      if (auth.isPending) return const PendingApprovalScreen();
      if (auth.isRejected) {
        return const PendingApprovalScreen(rejected: true);
      }
      return const MainScreen();
    });
  }
}
