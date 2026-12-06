import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pharmacy-shelf wallpaper for the login / sign up pages: rows of
/// medicine bottles, syrup bottles and jars standing on shelves,
/// with a few pills and capsules floating between them. Flat solid
/// pastel colours only (no gradients), kept soft and low-alpha so
/// the glass card and form on top stay perfectly readable. The
/// layout is seeded, so it looks the same on every paint.
class MedicineBottlesBackground extends StatelessWidget {
  const MedicineBottlesBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _MedicineBottlesPainter(),
      size: Size.infinite,
    );
  }
}

class _MedicineBottlesPainter extends CustomPainter {
  const _MedicineBottlesPainter();

  static const _tints = [
    AppTheme.cardPurple,
    AppTheme.cardTeal,
    AppTheme.cardGreen,
    AppTheme.cardOrange,
    AppTheme.cardBlue,
    AppTheme.cardPink,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed seed: the same bottles appear in the same places
    // on every paint, never reshuffled.
    final random = math.Random(20261206);
    final shelfRows = [0.07, 0.27, 0.48, 0.70, 0.90];

    for (final row in shelfRows) {
      final shelfY = size.height * row;
      _drawShelf(canvas, size, shelfY);
      var x = 28.0 + random.nextDouble() * 24;
      while (x < size.width - 20) {
        final kind = random.nextInt(4);
        final tint = _tints[random.nextInt(_tints.length)];
        final height = 52.0 + random.nextDouble() * 56;
        final width = kind == 1 ? 58.0 : 36.0 + random.nextDouble() * 14;
        _drawBottle(canvas, x, shelfY, width, height, kind, tint);
        x += width + 26 + random.nextDouble() * 42;
      }
    }

    // A few pills and capsules floating between the shelves.
    for (var i = 0; i < 8; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final tint = _tints[random.nextInt(_tints.length)];
      if (random.nextBool()) {
        _drawCapsule(canvas, x, y, tint, random.nextDouble() * math.pi);
      } else {
        _drawPill(canvas, x, y, tint);
      }
    }
  }

  void _drawShelf(Canvas canvas, Size size, double y) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, y, size.width - 32, 10),
        const Radius.circular(5),
      ),
      paint,
    );
  }

  /// A medicine bottle standing on [shelfY]. [kind]: 0 syrup bottle
  /// (tall, neck + cap), 1 wide jar (lid across the top), 2 pill
  /// bottle (cap on top), 3 small dropper bottle (thin neck).
  void _drawBottle(
    Canvas canvas,
    double x,
    double shelfY,
    double width,
    double height,
    int kind,
    Color tint,
  ) {
    final bodyPaint = Paint()..color = tint.withValues(alpha: 0.45);
    final capPaint = Paint()..color = tint.withValues(alpha: 0.65);
    final labelPaint = Paint()..color = Colors.white.withValues(alpha: 0.75);
    final linePaint = Paint()
      ..color = AppTheme.ink.withValues(alpha: 0.22)
      ..strokeWidth = 2;

    final bodyTop = shelfY - height;
    if (kind == 0 || kind == 3) {
      // Neck + cap.
      final neckWidth = kind == 0 ? width * 0.4 : width * 0.3;
      canvas.drawRect(
        Rect.fromLTWH(x + (width - neckWidth) / 2, bodyTop - 12, neckWidth, 12),
        bodyPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + (width - neckWidth - 6) / 2, bodyTop - 22, neckWidth + 6, 11),
          const Radius.circular(3),
        ),
        capPaint,
      );
    } else {
      // Wide lid across the top.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 2, bodyTop - 10, width + 4, 11),
          const Radius.circular(4),
        ),
        capPaint,
      );
    }

    // Body.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, bodyTop, width, height),
        const Radius.circular(8),
      ),
      bodyPaint,
    );

    // Label with two fake text lines.
    final labelWidth = width * 0.68;
    final labelHeight = height * 0.38;
    final labelTop = bodyTop + height * 0.3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + (width - labelWidth) / 2, labelTop, labelWidth, labelHeight),
        const Radius.circular(4),
      ),
      labelPaint,
    );
    final lineY1 = labelTop + labelHeight * 0.35;
    final lineY2 = labelTop + labelHeight * 0.65;
    canvas.drawLine(
      Offset(x + width * 0.24, lineY1),
      Offset(x + width * 0.76, lineY1),
      linePaint,
    );
    canvas.drawLine(
      Offset(x + width * 0.24, lineY2),
      Offset(x + width * 0.62, lineY2),
      linePaint,
    );
  }

  /// A two-tone capsule lying at an angle.
  void _drawCapsule(
    Canvas canvas,
    double x,
    double y,
    Color tint,
    double angle,
  ) {
    const width = 46.0;
    const height = 18.0;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);
    final rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-width / 2, -height / 2, width, height),
      const Radius.circular(9),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      const Rect.fromLTWH(-width / 2, -height / 2, width / 2, height),
      Paint()..color = tint.withValues(alpha: 0.5),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, -height / 2, width / 2, height),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();
    canvas.restore();
  }

  /// A round tablet with a score line.
  void _drawPill(Canvas canvas, double x, double y, Color tint) {
    canvas.drawCircle(
      Offset(x, y),
      11,
      Paint()..color = tint.withValues(alpha: 0.4),
    );
    canvas.drawLine(
      Offset(x - 7, y),
      Offset(x + 7, y),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
