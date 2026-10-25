import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/astigmatism_analysis.dart';
import 'optical_cross_painter.dart';
import 'bouncing_tap_widget.dart';

/// Highly responsive, interactive, and animated Optical Cross component.
/// Supports smooth spring rotation animations, tactile touch-to-rotate gestures,
/// Euler's meridian power calculations on drag, and comparison morphing.
class InteractiveOpticalCross extends StatefulWidget {
  final Prescription original;
  final Prescription? transposed;
  final ValueChanged<int>? onAxisChanged;
  final double height;
  final bool enableRotation;
  final bool showControls;

  const InteractiveOpticalCross({
    super.key,
    required this.original,
    this.transposed,
    this.onAxisChanged,
    this.height = 240,
    this.enableRotation = true,
    this.showControls = true,
  });

  @override
  State<InteractiveOpticalCross> createState() => _InteractiveOpticalCrossState();
}

class _InteractiveOpticalCrossState extends State<InteractiveOpticalCross>
    with SingleTickerProviderStateMixin {
  late int _currentAxis;
  double _morphProgress = 0.0; // 0.0 = original, 1.0 = transposed
  bool _showComparison = false;
  double? _touchedAngleDeg;
  double? _touchedPowerD;

  @override
  void initState() {
    super.initState();
    _currentAxis = widget.original.axis;
  }

  @override
  void didUpdateWidget(covariant InteractiveOpticalCross oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.original.axis != oldWidget.original.axis) {
      _currentAxis = widget.original.axis;
    }
  }

  void _handlePan(Offset localPos, Size size) {
    if (!widget.enableRotation) return;

    final center = Offset(size.width / 2, size.height / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;

    // Convert cartesian to polar angle in degrees (0..360)
    // In Flutter canvas, Y increases downwards. In ophthalmic TABO notation, 90° is UP (superior).
    // Inverting dy (-dy) aligns Cartesian angle with the optometric standard axis scale.
    double rad = math.atan2(-dy, dx);
    if (rad < 0) rad += 2 * math.pi;
    double deg = rad * 180 / math.pi;

    // Normalize to ophthalmic 1..180 tabo scale
    int axis = deg.round() % 180;
    if (axis == 0) axis = 180;

    if (axis != _currentAxis) {
      // Haptic tick when passing cardinal meridians (90, 180, 45, 135)
      if (axis % 45 == 0 || axis == 90 || axis == 180) {
        HapticFeedback.selectionClick();
      }

      setState(() {
        _currentAxis = axis;
        _touchedAngleDeg = deg;
        final probeRx = widget.original.copyWith(axis: _currentAxis);
        _touchedPowerD = AstigmatismAnalysis.calculatePowerAtMeridian(
          rx: probeRx,
          angleDegrees: (deg.round() % 180 == 0 ? 180 : deg.round() % 180).toDouble(),
        );
      });

      widget.onAxisChanged?.call(_currentAxis);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentRx = widget.original.copyWith(axis: _currentAxis);
    final activeTransposed = widget.transposed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Gesture Area for Smooth Spring Cross Rotation
        LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, widget.height);
            return GestureDetector(
              onPanStart: (details) => _handlePan(details.localPosition, size),
              onPanUpdate: (details) => _handlePan(details.localPosition, size),
              onPanEnd: (_) => setState(() {
                _touchedAngleDeg = null;
                _touchedPowerD = null;
              }),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Animated Rotated Cross
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: _currentAxis.toDouble(), end: _currentAxis.toDouble()),
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedAxis, child) {
                      final animatedRx = currentRx.copyWith(axis: animatedAxis.round());
                      return SizedBox(
                        height: widget.height,
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, widget.height),
                          painter: OpticalCrossPainter(
                            original: animatedRx,
                            transposed: _showComparison ? activeTransposed : null,
                            animate: _showComparison,
                            progress: _morphProgress,
                          ),
                        ),
                      );
                    },
                  ),

                  // Dynamic Touch Meridian Probe Badge
                  if (_touchedPowerD != null && _touchedAngleDeg != null)
                    Positioned(
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '${_touchedAngleDeg!.toStringAsFixed(0)}° Meridian: ${_touchedPowerD! >= 0 ? '+' : ''}${_touchedPowerD!.toStringAsFixed(2)} D',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),

                  // Rotation hint overlay if enabled
                  if (widget.enableRotation && _touchedPowerD == null)
                    Positioned(
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.touch_app_outlined, size: 13, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              'Drag cross to rotate axis',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'Poppins',
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // Interactive Controls & Presets
        if (widget.showControls) ...[
          // Axis Presets Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAxisChip('180° (WTR)', 180),
              const SizedBox(width: 6),
              _buildAxisChip('90° (ATR)', 90),
              const SizedBox(width: 6),
              _buildAxisChip('45°', 45),
              const SizedBox(width: 6),
              _buildAxisChip('135°', 135),
            ],
          ),

          if (widget.transposed != null) ...[
            const SizedBox(height: 10),
            // Comparison Toggle
            BouncingTapWidget(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _showComparison = !_showComparison;
                  _morphProgress = _showComparison ? 1.0 : 0.0;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _showComparison
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : (isDark ? Colors.white10 : Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _showComparison
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showComparison ? Icons.layers_rounded : Icons.layers_outlined,
                      size: 16,
                      color: _showComparison ? AppColors.primary : Colors.grey.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _showComparison ? 'Overlay: Original + Transposed' : 'Compare Transposed Cross',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _showComparison ? AppColors.primary : Colors.grey.shade700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildAxisChip(String label, int axis) {
    final isSelected = _currentAxis == axis;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins')),
      selected: isSelected,
      visualDensity: VisualDensity.compact,
      onSelected: (val) {
        if (val) {
          HapticFeedback.selectionClick();
          setState(() => _currentAxis = axis);
          widget.onAxisChanged?.call(axis);
        }
      },
    );
  }
}
