import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_mark.dart';
import '../widgets/medicine_bottles_background.dart';
import 'signup_screen.dart';

/// Login in the Teacher-app style: the form sits in a frosted glass
/// card over a medicine-bottles background, so it is clear at a
/// glance that this is a pharmacy app.
class LoginScreen extends StatelessWidget {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: MedicineBottlesBackground(),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: AuthGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: AuthLogoMark()),
                        const SizedBox(height: 16),
                        const Text(
                          'Pharmacy Management',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ink,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Central store • Shops • Stock • Invoices',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 28),
                        AppTextField(
                          controller: _emailController,
                          label: 'Email',
                          keyboardType: TextInputType.emailAddress,
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _passwordController,
                          label: 'Password',
                          obscureText: true,
                          icon: Icons.lock_outline,
                        ),
                        const SizedBox(height: 8),
                        Obx(() {
                          final error = auth.errorMessage.value;
                          if (error == null) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              error,
                              style: const TextStyle(color: AppTheme.danger),
                            ),
                          );
                        }),
                        Obx(
                          () => AppButton(
                            label: 'Login',
                            icon: Icons.login,
                            isLoading: auth.isLoading.value,
                            onPressed: () async {
                              final ok = await auth.signIn(
                                email: _emailController.text.trim(),
                                password: _passwordController.text,
                              );
                              if (!ok && auth.errorMessage.value == null) {
                                Get.snackbar(
                                  'Login failed',
                                  'Please check your email and password.',
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Get.to(() => SignUpScreen()),
                          child: const Text(
                            "Don't have an account? Sign up",
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
