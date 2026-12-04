import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../screens/auth_gate.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

const _roles = ['admin', 'manager', 'staff'];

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
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                  fontWeight: FontWeight.w600,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  children: _roles.map((role) {
                    return ChoiceChip(
                      label: Text(_roleLabel(role)),
                      selected: auth.selectedRole.value == role,
                      selectedColor: AppTheme.tealSoft,
                      onSelected: (_) => auth.selectedRole.value = role,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final error = auth.errorMessage.value;
                if (error == null) return const SizedBox.shrink();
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
                  isLoading: auth.isLoading.value,
                  onPressed: () async {
                    final name = _nameController.text.trim();
                    final email = _emailController.text.trim();
                    final password = _passwordController.text;
                    if (name.isEmpty || email.isEmpty || password.isEmpty) {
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
                      Get.offAll(() => const AuthGate());
                    } else {
                      Get.back();
                      Get.snackbar(
                        'Account created',
                        'Please log in with your new account.',
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
