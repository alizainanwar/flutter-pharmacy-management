
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../screens/auth_gate.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

const _roles = ['manager', 'staff'];

class SignUpScreen extends StatefulWidget {
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late AnimationController _animation;

  static const green = Color(0xFF00D6A0);
  static const cyan = Color(0xFF20C9E8);

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animation.dispose();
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
      backgroundColor: const Color(0xFF06151C),
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final v = _animation.value;

          return Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF06151C),
                      Color(0xFF102B32),
                      Color(0xFF07151D),
                    ],
                  ),
                ),
              ),

              Positioned(
                top: -100 + v * 65,
                right: -80,
                child: _glow(270, green),
              ),
              Positioned(
                bottom: -100 + v * 60,
                left: -100,
                child: _glow(300, cyan),
              ),

              Positioned(
                top: 100 + v * 35,
                left: 35,
                child: _floatingIcon(
                  Icons.medication_outlined,
                  45,
                ),
              ),
              Positioned(
                bottom: 130 + v * 30,
                right: 30,
                child: _floatingIcon(
                  Icons.medical_services_outlined,
                  42,
                ),
              ),
              Positioned(
                top: 250,
                right: 55 + v * 25,
                child: _floatingIcon(Icons.add, 55),
              ),

              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 470),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () => Get.back(),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 22,
                                sigmaY: 22,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF183038)
                                      .withOpacity(0.72),
                                  borderRadius:
                                      BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.17),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: green.withOpacity(0.12),
                                      blurRadius: 40,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Center(
                                      child: Container(
                                        padding: const EdgeInsets.all(17),
                                        decoration: BoxDecoration(
                                          gradient:
                                              const LinearGradient(
                                            colors: [green, cyan],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  green.withOpacity(0.3),
                                              blurRadius: 25,
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.person_add_alt_1_rounded,
                                          size: 38,
                                          color: Color(0xFF06201D),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 22),

                                    const Text(
                                      'PHARMA CARE',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: green,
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
                                        color: Colors.white,
                                        fontSize: 27,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      'Join your pharmacy management team',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withOpacity(0.55),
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
                                      keyboardType:
                                          TextInputType.emailAddress,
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
                                              auth.selectedRole.value ==
                                                  role;

                                          return Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                right: role == 'manager'
                                                    ? 10
                                                    : 0,
                                              ),
                                              child: GestureDetector(
                                                onTap: () {
                                                  auth.selectedRole
                                                      .value = role;
                                                },
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 250,
                                                  ),
                                                  padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                    vertical: 17,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: selected
                                                        ? green.withOpacity(
                                                            0.15)
                                                        : Colors.white
                                                            .withOpacity(
                                                                0.04),
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(16),
                                                    border: Border.all(
                                                      color: selected
                                                          ? green
                                                          : Colors.white
                                                              .withOpacity(
                                                                  0.13),
                                                    ),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Icon(
                                                        role == 'manager'
                                                            ? Icons
                                                                .manage_accounts
                                                            : Icons
                                                                .badge_outlined,
                                                        color: selected
                                                            ? green
                                                            : Colors
                                                                .white54,
                                                        size: 27,
                                                      ),
                                                      const SizedBox(
                                                          height: 8),
                                                      Text(
                                                        _roleLabel(role),
                                                        style: TextStyle(
                                                          color: selected
                                                              ? green
                                                              : Colors
                                                                  .white70,
                                                          fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                        ),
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
                                      final error =
                                          auth.errorMessage.value;

                                      if (error == null) {
                                        return const SizedBox.shrink();
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 12),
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
                                        label: 'CREATE ACCOUNT',
                                        icon: Icons
                                            .person_add_alt_1_rounded,
                                        isLoading:
                                            auth.isLoading.value,
                                        onPressed: () async {
                                          final name =
                                              _nameController.text.trim();
                                          final email =
                                              _emailController.text.trim();
                                          final password =
                                              _passwordController.text;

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
                                      color:
                                          Colors.white.withOpacity(0.15),
                                    ),

                                    const SizedBox(height: 8),

                                    Center(
                                      child: TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text(
                                          'Already have an account? Login',
                                          style: TextStyle(
                                            color: green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          Text(
                            'SECURE PHARMACY MANAGEMENT',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.35),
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
            ],
          );
        },
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.18),
            blurRadius: 100,
            spreadRadius: 25,
          ),
        ],
      ),
    );
  }

  Widget _floatingIcon(IconData icon, double size) {
    return Icon(
      icon,
      size: size,
      color: Colors.white.withOpacity(0.07),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: green,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

