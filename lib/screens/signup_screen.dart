import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../screens/auth_gate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_mark.dart';
import '../widgets/medicine_bottles_background.dart';

/// Only Manager and Staff can sign up — no new signup may become
/// admin. A new account stays pending until the admin approves it.
const _roles = ['manager', 'staff'];

/// Sign up in the Teacher-app style: the form sits in a frosted
/// glass card over a medicine-bottles background, so it is clear
/// at a glance that this is a pharmacy app.
class SignUpScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  SignUpScreen({super.key});

  String _roleLabel(String role) {
    return role[0].toUpperCase() + role.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppTheme.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Create account'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.ink,
      ),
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
                        const SizedBox(height: 14),
                        const Text(
                          'Create your account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ink,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Join your pharmacy team',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          controller: _nameController,
                          label: 'Full name',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 12),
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
                        const SizedBox(height: 20),
                        const Text(
                          'Your role',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Obx(
                          () => Wrap(
                            spacing: 8,
                            children: _roles.map((role) {
                              final selected =
                                  auth.selectedRole.value == role;
                              return ChoiceChip(
                                label: Text(_roleLabel(role)),
                                selected: selected,
                                selectedColor: AppTheme.sidebarActiveBg,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppTheme.primary
                                      : AppTheme.muted,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                                onSelected: (_) =>
                                    auth.selectedRole.value = role,
                              );
                            }).toList(),
                          ),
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
                            label: 'Sign up',
                            icon: Icons.person_add,
                            isLoading: auth.isLoading.value,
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
                                // Signed straight in: AuthGate shows the
                                // waiting screen until the admin approves.
                                Get.offAll(() => const AuthGate());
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
