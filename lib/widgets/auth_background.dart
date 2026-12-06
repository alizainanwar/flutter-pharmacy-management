import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The owner's dark auth backdrop: deep teal night background with
/// two slowly drifting glow circles (mint green + cyan) and faint
/// floating medical icons. Owns its own animation, so login,
/// signup and the pending screen all share the exact same living
/// background without duplicating the animation plumbing.
class AuthBackground extends StatefulWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  State<AuthBackground> createState() => _AuthBackgroundState();
}

class _AuthBackgroundState extends State<AuthBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animation;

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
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
                    AppTheme.authDark,
                    AppTheme.authDarkMid,
                    Color(0xFF07151D),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -100 + v * 65,
              right: -80,
              child: _glow(270, AppTheme.authGreen),
            ),
            Positioned(
              bottom: -100 + v * 60,
              left: -100,
              child: _glow(300, AppTheme.authCyan),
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
            Positioned(
              top: 170 + v * 28,
              right: 28,
              child: _floatingIcon(Icons.local_pharmacy_outlined, 40),
            ),
            Positioned(
              bottom: 240 + v * 32,
              left: 28,
              child: _floatingIcon(Icons.vaccines_outlined, 38),
            ),
            SafeArea(child: widget.child),
          ],
        );
      },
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
            color: color.withValues(alpha: 0.18),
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
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}
