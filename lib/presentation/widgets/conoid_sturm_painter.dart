import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../domain/entities/astigmatism_analysis.dart';
import '../../domain/entities/prescription.dart';

class ConoidSturmPainter extends CustomPainter {
  final AstigmatismAnalysis analysis;
  final bool isDark;

  const ConoidSturmPainter({
    required this.analysis,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h / 2;

    // Draw Optical Axis (horizontal centerline)
    final axisPaint = Paint()
      ..color = (isDark ? Colors.white24 : Colors.black26)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(10, midY), Offset(w - 10, midY), axisPaint);

    // Lens position on left
    const lensX = 30.0;
    final lensHeight = h * 0.75;
    final lensPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.8)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(lensX, midY - lensHeight / 2), Offset(lensX, midY + lensHeight / 2), lensPaint);

    // Retinal plane position on right (representing 0.00 D plane)
    final retinaX = w * 0.72;
    final retinaPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.8)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    // Dashed or solid retina line
    canvas.drawLine(Offset(retinaX, midY - lensHeight / 2), Offset(retinaX, midY + lensHeight / 2), retinaPaint);
    _drawText(canvas, 'Retina (0.00 D)', Offset(retinaX, midY - lensHeight / 2 - 12), AppColors.accent, 10);

    // Calculate focal positions relative to retina
    // If power < 0 (myopic eye correction), focal line is in front of retina (between lens and retina).
    // If power > 0 (hyperopic eye correction), focal line is behind retina.
    // If power == 0, focal line is on retina.
    final p1 = analysis.meridian1Power;
    final p2 = analysis.meridian2Power;

    // Normalize scale: map -6.00 D to +6.00 D into pixels relative to retinaX
    // Scale factor: pixels per diopter
    const pxPerDiopter = 14.0;
    // Note: in myopia (e.g. -3.00 D), focal line is anterior to retina (left of retinaX)
    // In hyperopia (e.g. +3.00 D), focal line is posterior to retina (right of retinaX)
    final f1X = (retinaX + (p1 * pxPerDiopter)).clamp(lensX + 25.0, w - 25.0);
    final f2X = (retinaX + (p2 * pxPerDiopter)).clamp(lensX + 25.0, w - 25.0);
    final clcX = (retinaX + (analysis.circleOfLeastConfusion * pxPerDiopter)).clamp(lensX + 25.0, w - 25.0);

    final anteriorX = math.min(f1X, f2X);
    final posteriorX = math.max(f1X, f2X);

    // 1. Shaded Interval of Sturm between anterior and posterior focal lines with gradient
    final intervalRect = Rect.fromLTRB(anteriorX, midY - 26, posteriorX, midY + 26);
    final intervalPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.cylinderMeridian.withValues(alpha: isDark ? 0.22 : 0.15),
          AppColors.xpGold.withValues(alpha: isDark ? 0.25 : 0.18),
          AppColors.sphereMeridian.withValues(alpha: isDark ? 0.22 : 0.15),
        ],
      ).createShader(intervalRect);
    canvas.drawRRect(RRect.fromRectAndRadius(intervalRect, const Radius.circular(10)), intervalPaint);

    // 2. Converging Light Rays from lens with soft glow
    final rayGlow = Paint()
      ..color = AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.12)
      ..strokeWidth = 3.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final rayPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: isDark ? 0.45 : 0.35)
      ..strokeWidth = 1.4;

    // Outer ray envelope
    for (final p in [rayGlow, rayPaint]) {
      canvas.drawLine(Offset(lensX, midY - lensHeight / 2), Offset(anteriorX, midY), p);
      canvas.drawLine(Offset(lensX, midY + lensHeight / 2), Offset(anteriorX, midY), p);
      canvas.drawLine(Offset(anteriorX, midY), Offset(posteriorX, midY), p);
      canvas.drawLine(Offset(lensX, midY - lensHeight / 4), Offset(clcX, midY - 14), p);
      canvas.drawLine(Offset(lensX, midY + lensHeight / 4), Offset(clcX, midY + 14), p);
    }

    // 3. Anterior Focal Line (Vertical elliptical line)
    final f1Glow = Paint()
      ..color = AppColors.cylinderMeridian.withValues(alpha: 0.3)
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final f1Paint = Paint()
      ..color = AppColors.cylinderMeridian
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(anteriorX, midY - 28), Offset(anteriorX, midY + 28), f1Glow);
    canvas.drawLine(Offset(anteriorX, midY - 28), Offset(anteriorX, midY + 28), f1Paint);
    _drawBadge(
      canvas,
      'F₁ (${_fmt(math.min(p1, p2))} D)',
      Offset(anteriorX, midY + 36),
      AppColors.cylinderMeridian,
      9.5,
    );

    // 4. Posterior Focal Line (Horizontal elliptical line)
    final f2Glow = Paint()
      ..color = AppColors.sphereMeridian.withValues(alpha: 0.3)
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final f2Paint = Paint()
      ..color = AppColors.sphereMeridian
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(posteriorX, midY - 28), Offset(posteriorX, midY + 28), f2Glow);
    canvas.drawLine(Offset(posteriorX, midY - 28), Offset(posteriorX, midY + 28), f2Paint);
    _drawBadge(
      canvas,
      'F₂ (${_fmt(math.max(p1, p2))} D)',
      Offset(posteriorX, midY - 36),
      AppColors.sphereMeridian,
      9.5,
    );

    // 5. Circle of Least Confusion (CLC / Spherical Equivalent) with radiant glow
    final clcGlow = Paint()
      ..color = AppColors.xpGold.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final clcPaint = Paint()
      ..color = AppColors.xpGold
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(clcX, midY), 13, clcGlow);
    canvas.drawCircle(Offset(clcX, midY), 13, clcPaint);
    _drawText(canvas, 'CLC', Offset(clcX, midY), AppColors.xpGold, 9);
    _drawBadge(
      canvas,
      'SE: ${_fmt(analysis.circleOfLeastConfusion)} D',
      Offset(clcX, midY + 50),
      AppColors.xpGold,
      9.0,
    );
  }

  void _drawBadge(Canvas canvas, String text, Offset position, Color color, double fontSize) {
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
      Rect.fromCenter(center: position, width: tp.width + 10, height: tp.height + 4),
      const Radius.circular(6),
    );
    canvas.drawRRect(bgRect, Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawRRect(bgRect, Paint()..color = color.withValues(alpha: 0.3)..style = PaintingStyle.stroke..strokeWidth = 0.8);
    tp.paint(canvas, position - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawText(Canvas canvas, String text, Offset position, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, position - Offset(tp.width / 2, tp.height / 2));
  }

  String _fmt(double v) => v >= 0 ? '+${v.toStringAsFixed(2)}' : v.toStringAsFixed(2);

  @override
  bool shouldRepaint(ConoidSturmPainter old) =>
      old.analysis != analysis || old.isDark != isDark;
}

class ConoidSturmWidget extends StatelessWidget {
  final Prescription prescription;
  final double height;

  const ConoidSturmWidget({
    super.key,
    required this.prescription,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final analysis = AstigmatismAnalysis.analyze(prescription);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161928) : const Color(0xFFF0F4F8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white12 : AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: CustomPaint(
            painter: ConoidSturmPainter(analysis: analysis, isDark: isDark),
          ),
        ),
        const SizedBox(height: 12),
        // Diagnosis Summary Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Text('🔬', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysis.type.title,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '${analysis.axisType.title} · Interval of Sturm: ${analysis.intervalOfSturmDiopters.toStringAsFixed(2)} D',
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
