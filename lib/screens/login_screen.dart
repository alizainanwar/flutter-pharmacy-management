
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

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
                child: _floatingIcon(Icons.medication_outlined, 45),
              ),
              Positioned(
                bottom: 130 + v * 30,
                right: 30,
                child: _floatingIcon(Icons.medical_services_outlined, 42),
              ),
              Positioned(
                top: 250,
                right: 55 + v * 25,
                child: _floatingIcon(Icons.add, 55),
              ),

              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 22,
                            sigmaY: 22,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              color: const Color(0xFF183038)
                                  .withOpacity(0.72),
                              borderRadius: BorderRadius.circular(30),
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
                                    padding: const EdgeInsets.all(19),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [green, cyan],
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(22),
                                      boxShadow: [
                                        BoxShadow(
                                          color: green.withOpacity(0.3),
                                          blurRadius: 25,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.local_pharmacy_rounded,
                                      size: 42,
                                      color: Color(0xFF06201D),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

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
                                  'Welcome Back',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 29,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  'Sign in to manage your pharmacy',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.55),
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 38),

                                _label('EMAIL ADDRESS'),

                                AppTextField(
                                  controller: _emailController,
                                  label: 'Enter your email',
                                  keyboardType:
                                      TextInputType.emailAddress,
                                  icon: Icons.email_outlined,
                                ),

                                const SizedBox(height: 20),

                                _label('PASSWORD'),

                                AppTextField(
                                  controller: _passwordController,
                                  label: 'Enter your password',
                                  obscureText: true,
                                  icon: Icons.lock_outline,
                                ),

                                const SizedBox(height: 15),

                                Obx(() {
                                  final error =
                                      auth.errorMessage.value;

                                  if (error == null) {
                                    return const SizedBox.shrink();
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10),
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
                                    isLoading:
                                        auth.isLoading.value,
                                    onPressed: () async {
                                      final ok = await auth.signIn(
                                        email: _emailController.text
                                            .trim(),
                                        password:
                                            _passwordController.text,
                                      );

                                      if (!ok &&
                                          auth.errorMessage.value ==
                                              null) {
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
                                  color: Colors.white.withOpacity(0.15),
                                ),

                                const SizedBox(height: 12),

                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        "Don't have an account?",
                                        style: TextStyle(
                                          color: Colors.white
                                              .withOpacity(0.65),
                                          fontSize: 13,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Get.to(() => SignUpScreen()),
                                        child: const Text(
                                          'Sign Up',
                                          style: TextStyle(
                                            color: green,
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
                                      color: Colors.white.withOpacity(0.35),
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

