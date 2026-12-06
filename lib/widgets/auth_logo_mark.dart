import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo mark for the login / sign up pages: a white circular badge
/// holding a flat pill-blister-pack mark in the app's purple.
/// Light inspiration from the owner's MediCare reference pin — its
/// white circle + blister-pack logo — kept subtle: no copy of the
/// pin's split layout, wording, social buttons or podium scene.
class AuthLogoMark extends StatelessWidget {
  const AuthLogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Center(
        child: CustomPaint(
          size: Size(40, 28),
          painter: _BlisterPackPainter(),
        ),
      ),
    );
  }
}

/// A flat blister pack: a rounded purple card with six pill cells.
class _BlisterPackPainter extends CustomPainter {
  const _BlisterPackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cardPaint = Paint()..color = AppTheme.primary;
    final pillPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(6),
      ),
      cardPaint,
    );
    const cols = 3;
    const rows = 2;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = size.width * (c + 0.5) / cols;
        final cy = size.height * (r + 0.5) / rows;
        canvas.drawCircle(Offset(cx, cy), 4.5, pillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
