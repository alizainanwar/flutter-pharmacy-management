import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The light auth backdrop: a very light lavender base with three
/// soft pastel blobs (mint, cyan, soft purple) drifting slowly
/// and faint floating medical icons. Owns its own animation, so
/// login, signup and the pending screen all share the exact same
/// living background without duplicating the animation plumbing.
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
            Container(color: AppTheme.authLight),
            Positioned(
              top: -100 + v * 65,
              right: -80,
              child: _blob(270, AppTheme.authBlobMint),
            ),
            Positioned(
              bottom: -100 + v * 60,
              left: -100,
              child: _blob(300, AppTheme.authBlobCyan),
            ),
            Positioned(
              top: 340 + v * 40,
              right: -70,
              child: _blob(220, AppTheme.authBlobPurple),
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

  /// A soft pastel blob: a circle of solid pastel colour, blurred
  /// out with a big soft shadow so it melts into the light base.
  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.55),
            blurRadius: 90,
            spreadRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _floatingIcon(IconData icon, double size) {
    return Icon(
      icon,
      size: size,
      color: AppTheme.ink.withValues(alpha: 0.07),
    );
  }
}
