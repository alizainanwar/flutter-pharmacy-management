import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../screens/auth_gate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_tile.dart';

const _roles = ['manager', 'staff'];

/// The owner's light auth signup, matching the login screen: the
/// same animated light background, frosted white glass card,
/// deep-mint labels and gradient button, plus role cards for
/// Manager / Staff with a check badge on the selected one.
class SignUpScreen extends StatefulWidget {
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _roleLabel(String role) =>
      role[0].toUpperCase() + role.substring(1);

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.authLight,
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.border,
                        ),
                      ),
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AuthGlassCard(
                    padding: 28,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: AuthLogoTile(
                            icon: Icons.person_add_alt_1_rounded,
                            iconSize: 38,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'PHARMA CARE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.authGreenDeep,
                            fontSize: 12,
                            letterSpacing: 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Create Account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Join your pharmacy management team',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 30),
                        _label('FULL NAME'),
                        AppTextField(
                          controller: _nameController,
                          label: 'Enter your full name',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 17),
                        _label('EMAIL ADDRESS'),
                        AppTextField(
                          controller: _emailController,
                          label: 'Enter your email',
                          keyboardType: TextInputType.emailAddress,
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 17),
                        _label('PASSWORD'),
                        AppTextField(
                          controller: _passwordController,
                          label: 'Create a password',
                          obscureText: true,
                          icon: Icons.lock_outline,
                        ),
                        const SizedBox(height: 24),
                        _label('SELECT YOUR ROLE'),
                        Obx(
                          () => Row(
                            children: _roles.map((role) {
                              final selected =
                                  auth.selectedRole.value == role;

                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: role == 'manager' ? 10 : 0,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      auth.selectedRole.value = role;
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      padding:
                                          const EdgeInsets.symmetric(
                                        vertical: 17,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppTheme.authGreen
                                                .withValues(alpha: 0.12)
                                            : Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(16),
                                        border: Border.all(
                                          color: selected
                                              ? AppTheme.authGreen
                                              : AppTheme.border,
                                        ),
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Column(
                                            children: [
                                              Icon(
                                                role == 'manager'
                                                    ? Icons.manage_accounts
                                                    : Icons.badge_outlined,
                                                color: selected
                                                    ? AppTheme.authGreenDeep
                                                    : AppTheme.muted,
                                                size: 27,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _roleLabel(role),
                                                style: TextStyle(
                                                  color: selected
                                                      ? AppTheme.authGreenDeep
                                                      : AppTheme.muted,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (selected)
                                            const Positioned(
                                              top: -8,
                                              right: 8,
                                              child: _RoleCheckBadge(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Obx(() {
                          final error = auth.errorMessage.value;

                          if (error == null) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: 12),
                            child: Text(
                              error,
                              style: const TextStyle(
                                color: AppTheme.danger,
                              ),
                            ),
                          );
                        }),
                        Obx(
                          () => AppButton(
                            label: 'CREATE ACCOUNT',
                            icon: Icons.person_add_alt_1_rounded,
                            isLoading: auth.isLoading.value,
                            gradientColors: const [
                              AppTheme.authGreen,
                              AppTheme.authCyan,
                            ],
                            foregroundColor:
                                AppTheme.authInkOnGradient,
                            onPressed: () async {
                              final name = _nameController.text.trim();
                              final email = _emailController.text.trim();
                              final password = _passwordController.text;

                              if (name.isEmpty ||
                                  email.isEmpty ||
                                  password.isEmpty) {
                                Get.snackbar(
                                  'Missing details',
                                  'Please fill in all fields.',
                                );
                                return;
                              }

                              final ok = await auth.signUp(
                                fullName: name,
                                email: email,
                                password: password,
                                role: auth.selectedRole.value,
                              );

                              if (!ok) return;

                              if (auth.isLoggedIn) {
                                Get.offAll(
                                  () => const AuthGate(),
                                );
                              } else {
                                Get.back();
                                Get.snackbar(
                                  'Account created',
                                  'Confirm your email, then wait for the admin to approve your account.',
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Divider(
                          color: AppTheme.border,
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => Get.back(),
                            child: const Text(
                              'Already have an account? Login',
                              style: TextStyle(
                                color: AppTheme.authGreenDeep,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'SECURE PHARMACY MANAGEMENT',
                    style: TextStyle(
                      color: AppTheme.muted.withValues(alpha: 0.7),
                      fontSize: 9,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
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
          color: AppTheme.authGreenDeep,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

/// Small mint check badge on the selected role card.
class _RoleCheckBadge extends StatelessWidget {
  const _RoleCheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: AppTheme.authGreen,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check,
        size: 12,
        color: AppTheme.authInkOnGradient,
      ),
    );
  }
}
