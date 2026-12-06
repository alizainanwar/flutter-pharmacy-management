import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_tile.dart';
import 'signup_screen.dart';

/// The owner's dark auth login: deep teal night background with
/// drifting mint/cyan glows and floating medical icons, the form
/// in a frosted dark glass card, mint-green labels and a
/// mint → cyan gradient button.
class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.authDark,
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AuthGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: AuthLogoTile(
                        icon: Icons.local_pharmacy_rounded,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'PHARMA CARE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.authGreen,
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to manage your pharmacy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 38),
                    _label('EMAIL ADDRESS'),
                    AppTextField(
                      controller: _emailController,
                      label: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                      icon: Icons.email_outlined,
                      dark: true,
                    ),
                    const SizedBox(height: 20),
                    _label('PASSWORD'),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Enter your password',
                      obscureText: true,
                      icon: Icons.lock_outline,
                      dark: true,
                    ),
                    const SizedBox(height: 15),
                    Obx(() {
                      final error = auth.errorMessage.value;

                      if (error == null) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          error,
                          style: const TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                      );
                    }),
                    Obx(
                      () => AppButton(
                        label: 'Login',
                        icon: Icons.login_rounded,
                        isLoading: auth.isLoading.value,
                        gradientColors: const [
                          AppTheme.authGreen,
                          AppTheme.authCyan,
                        ],
                        foregroundColor: AppTheme.authInkOnGradient,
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
                    const SizedBox(height: 25),
                    Divider(
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Get.to(() => SignUpScreen()),
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                color: AppTheme.authGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'SECURE PHARMACY MANAGEMENT',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 9,
                          letterSpacing: 1.5,
                        ),
                      ),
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

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.authGreen,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
