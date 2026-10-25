import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';

/// Custom painter for the optical cross diagram.
/// Draws two perpendicular meridians with power labels,
/// showing both original and transposed forms.
class OpticalCrossPainter extends CustomPainter {
  final Prescription original;
  final Prescription? transposed;
  final bool animate;
  final double progress; // 0.0 = original, 1.0 = transposed

  const OpticalCrossPainter({
    required this.original,
    this.transposed,
    this.animate = false,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 24;

    _drawBackground(canvas, center, radius);
    _drawOriginalCross(canvas, center, radius, size);
    if (transposed != null && progress > 0) {
      _drawTransposedCross(canvas, center, radius, size);
    }
    _drawCenterPoint(canvas, center);
  }

  static Offset _polarOffset(double angleRad, double r) {
    // In Flutter canvas, Y points downwards, so negative Y points UP (superior / 90° in standard ophthalmic TABO)
    return Offset(math.cos(angleRad) * r, -math.sin(angleRad) * r);
  }

  void _drawBackground(Canvas canvas, Offset center, double radius) {
    // Faint guide circle
    final circlePaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, circlePaint);

    // Cardinal degree markers (0°, 45°, 90°, 135°, 180°)
    final markerPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.25)
      ..strokeWidth = 0.8;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 4;
      final start = center + _polarOffset(angle, radius - 8);
      final end = center + _polarOffset(angle, radius);
      canvas.drawLine(start, end, markerPaint);
      final oppStart = center + _polarOffset(angle + math.pi, radius - 8);
      final oppEnd = center + _polarOffset(angle + math.pi, radius);
      canvas.drawLine(oppStart, oppEnd, markerPaint);
    }
  }

  void _drawOriginalCross(Canvas canvas, Offset center, double radius, Size size) {
    final axisRad = original.axis * math.pi / 180;
    final spherePower = original.sphere;
    final cylPower = original.cylinder;
    final totalPower = spherePower + cylPower;

    // 1. Sphere meridian (along the cylinder axis direction: zero cylinder contribution)
    _drawMeridian(
      canvas: canvas,
      center: center,
      radius: radius,
      angleRad: axisRad,
      power: spherePower,
      color: AppColors.sphereMeridian,
      label: _fmtPower(spherePower),
      isOriginal: true,
    );

    // 2. Cylinder meridian (perpendicular to axis at axis + 90°: full cylinder power)
    _drawMeridian(
      canvas: canvas,
      center: center,
      radius: radius,
      angleRad: axisRad + math.pi / 2,
      power: totalPower,
      color: AppColors.cylinderMeridian,
      label: _fmtPower(totalPower),
      isOriginal: true,
    );

    // Axis angle label
    _drawAxisLabel(canvas, center, radius, original.axis, Colors.grey.shade600);
  }

  void _drawTransposedCross(Canvas canvas, Offset center, double radius, Size size) {
    final tx = transposed!;
    final axisRad = tx.axis * math.pi / 180;

    // Draw with slight transparency to show both:
    // Transposed sphere power along transposed axis
    _drawMeridian(
      canvas: canvas,
      center: center,
      radius: radius,
      angleRad: axisRad,
      power: tx.sphere,
      color: AppColors.sphereMeridian.withValues(alpha: 0.4),
      label: _fmtPower(tx.sphere),
      isOriginal: false,
    );

    // Transposed total power along transposed perpendicular meridian
    _drawMeridian(
      canvas: canvas,
      center: center,
      radius: radius,
      angleRad: axisRad + math.pi / 2,
      power: tx.sphere + tx.cylinder,
      color: AppColors.cylinderMeridian.withValues(alpha: 0.4),
      label: _fmtPower(tx.sphere + tx.cylinder),
      isOriginal: false,
    );
  }

  void _drawMeridian({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double angleRad,
    required double power,
    required Color color,
    required String label,
    required bool isOriginal,
  }) {
    // 1. Glowing outer meridian ray
    final glowPaint = Paint()
      ..color = color.withValues(alpha: isOriginal ? 0.35 : 0.15)
      ..strokeWidth = isOriginal ? 6.0 : 4.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);

    final start = center + _polarOffset(angleRad + math.pi, radius);
    final end = center + _polarOffset(angleRad, radius);
    canvas.drawLine(start, end, glowPaint);

    // 2. Core sharp meridian line
    final corePaint = Paint()
      ..color = color
      ..strokeWidth = isOriginal ? 3.0 : 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, corePaint);

    // 3. Power indicator lines (tick marks proportional to power)
    final powerNorm = (power.abs() / 15).clamp(0.0, 1.0);
    final tickRadius = radius * 0.15 * powerNorm;
    if (tickRadius > 2) {
      final perp = Offset(math.sin(angleRad), math.cos(angleRad));
      final midPt = center + _polarOffset(angleRad, radius * 0.6);
      canvas.drawLine(midPt - perp * tickRadius, midPt + perp * tickRadius, corePaint..strokeWidth = 1.8);
    }

    // 4. Power label with subtle pill background
    final labelOffset = center + _polarOffset(angleRad, radius + 18);
    _drawPowerBadge(canvas, label, labelOffset, color, isOriginal ? 12 : 10);
  }

  void _drawPowerBadge(Canvas canvas, String text, Offset position, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: position, width: tp.width + 12, height: tp.height + 6),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      bgRect,
      Paint()..color = color.withValues(alpha: 0.12),
    );
    canvas.drawRRect(
      bgRect,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    tp.paint(canvas, position - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawAxisLabel(Canvas canvas, Offset center, double radius, int axis, Color color) {
    final axisRad = axis * math.pi / 180;
    final labelPos = center + _polarOffset(axisRad, radius * 0.45);
    final tp = TextPainter(
      text: TextSpan(
        text: '$axis°',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: labelPos, width: tp.width + 10, height: tp.height + 4),
      const Radius.circular(6),
    );
    canvas.drawRRect(bgRect, Paint()..color = AppColors.primary.withValues(alpha: 0.85));
    tp.paint(canvas, labelPos - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawCenterPoint(Canvas canvas, Offset center) {
    // Glowing center hub
    canvas.drawCircle(center, 7, Paint()..color = AppColors.primary.withValues(alpha: 0.25));
    canvas.drawCircle(center, 4, Paint()..color = AppColors.primary);
    canvas.drawCircle(center, 2, Paint()..color = Colors.white);
  }

  String _fmtPower(double v) {
    final r = (v * 4).round() / 4;
    return r >= 0 ? '+${r.toStringAsFixed(2)} D' : '${r.toStringAsFixed(2)} D';
  }

  @override
  bool shouldRepaint(OpticalCrossPainter old) =>
      old.original != original || old.transposed != transposed || old.progress != progress;
}

class OpticalCrossWidget extends StatelessWidget {
  final Prescription prescription;
  final Prescription? transposed;
  final double size;

  const OpticalCrossWidget({
    super.key,
    required this.prescription,
    this.transposed,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: OpticalCrossPainter(
        original: prescription,
        transposed: transposed,
      ),
    );
  }
}
