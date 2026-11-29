import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../../domain/entities/astigmatism_analysis.dart';
import '../../../presentation/widgets/interactive_optical_cross.dart';
import '../../../presentation/widgets/conoid_sturm_painter.dart';
import '../../widgets/bouncing_tap_widget.dart';

enum Eye {
  od,
  os,
}

enum CalculatorEyeMode {
  both,
  odOnly,
  osOnly,
}

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  TranspositionType _selectedMode = TranspositionType.simple;
  CalculatorEyeMode _eyeMode = CalculatorEyeMode.both;
  Eye _activeEyeTab = Eye.od;

  // OD (Right Eye) state
  double _odSphere = 0.0;
  double _odCylinder = 0.0;
  int _odAxis = 90;

  // OS (Left Eye) state
  double _osSphere = 0.0;
  double _osCylinder = 0.0;
  int _osAxis = 90;

  double _vertexMm = 12.0;

  TranspositionResult? _odResult;
  TranspositionResult? _osResult;

  bool _showSteps = true;
  bool _showCross = false;
  bool _showConoid = false;
  bool _showMeridianProbe = false;
  double _probeAngle = 45.0;

  late TabController _modeTabController;

  static const _modes = [
    (TranspositionType.simple, 'Simple', Icons.swap_horiz),
    (TranspositionType.sphericalEquivalent, 'SE', Icons.radio_button_unchecked),
    (TranspositionType.toric, 'Toric', Icons.lens_outlined),
    (TranspositionType.vertex, 'Vertex', Icons.straighten),
  ];

  @override
  void initState() {
    super.initState();
    _modeTabController = TabController(length: _modes.length, vsync: this);
    _modeTabController.addListener(() {
      if (!_modeTabController.indexIsChanging) {
        setState(() {
          _selectedMode = _modes[_modeTabController.index].$1;
          _odResult = null;
          _osResult = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _modeTabController.dispose();
    super.dispose();
  }

  // Active eye getters and setters
  double get _currentSphere => _activeEyeTab == Eye.od ? _odSphere : _osSphere;
  double get _currentCylinder => _activeEyeTab == Eye.od ? _odCylinder : _osCylinder;
  int get _currentAxis => _activeEyeTab == Eye.od ? _odAxis : _osAxis;

  void _updateSphere(double val) {
    final snapped = (val * 4).round() / 4.0;
    final clamped = snapped.clamp(-30.0, 30.0);
    setState(() {
      if (_activeEyeTab == Eye.od) {
        _odSphere = clamped;
      } else {
        _osSphere = clamped;
      }
    });
  }

  void _updateCylinder(double val) {
    final snapped = (val * 4).round() / 4.0;
    final clamped = snapped.clamp(-12.0, 12.0);
    setState(() {
      if (_activeEyeTab == Eye.od) {
        _odCylinder = clamped;
      } else {
        _osCylinder = clamped;
      }
    });
  }

  void _updateAxis(int val) {
    final clamped = val.clamp(1, 180);
    setState(() {
      if (_activeEyeTab == Eye.od) {
        _odAxis = clamped;
      } else {
        _osAxis = clamped;
      }
    });
  }

  TranspositionResult? get _activeDetailResult {
    if (_activeEyeTab == Eye.od) {
      return _odResult ?? _osResult;
    } else {
      return _osResult ?? _odResult;
    }
  }

  bool get _hasResults => _odResult != null || _osResult != null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transposition Calculator',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 19),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Rx Guide & Optical Glossary',
            onPressed: () => context.push('/tools/optical-glossary'),
          ),
          IconButton(
            icon: const Icon(Icons.quiz_outlined),
            tooltip: 'Practice Quiz',
            onPressed: () => context.push('/quiz'),
          ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMaterial3SegmentedSelector(isDark),
            const SizedBox(height: 12),
            _buildEyeModeSelector(isDark),
            const SizedBox(height: 10),
            _buildQuickActionsToolbar(isDark),
            const SizedBox(height: 14),
            _buildInputCard(isDark),
            if (_selectedMode == TranspositionType.vertex) ...[
              const SizedBox(height: 16),
              _buildVertexInput(isDark),
            ],
            const SizedBox(height: 16),
            _buildTransposeButton(),
            if (_hasResults) ...[
              const SizedBox(height: 20),
              _buildResultCard(isDark),
              const SizedBox(height: 14),
              if (_showSteps && _activeDetailResult != null) _buildStepsCard(isDark),
              const SizedBox(height: 14),
              if (_showCross && _activeDetailResult?.transposed != null)
                _buildOpticalCrossCard(isDark),
              if (_showConoid && _activeDetailResult != null && _activeDetailResult!.original.cylinder.abs() > 0.001) ...[
                const SizedBox(height: 14),
                _buildConoidSturmCard(isDark),
              ],
              if (_showMeridianProbe && _activeDetailResult?.transposed != null) ...[
                const SizedBox(height: 14),
                _buildMeridianProbeCard(isDark),
              ],
            ],
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterial3SegmentedSelector(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: SegmentedButton<TranspositionType>(
        segments: const [
          ButtonSegment(
            value: TranspositionType.simple,
            label: Text('Simple', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
            icon: Icon(Icons.swap_horiz, size: 18),
          ),
          ButtonSegment(
            value: TranspositionType.sphericalEquivalent,
            label: Text('SE', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
            icon: Icon(Icons.radio_button_unchecked, size: 18),
          ),
          ButtonSegment(
            value: TranspositionType.toric,
            label: Text('Toric', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
            icon: Icon(Icons.lens_outlined, size: 18),
          ),
          ButtonSegment(
            value: TranspositionType.vertex,
            label: Text('Vertex', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
            icon: Icon(Icons.straighten, size: 18),
          ),
        ],
        selected: {_selectedMode},
        onSelectionChanged: (Set<TranspositionType> newSelection) {
          if (newSelection.isNotEmpty && newSelection.first != _selectedMode) {
            HapticFeedback.selectionClick();
            setState(() {
              _selectedMode = newSelection.first;
              _odResult = null;
              _osResult = null;
            });
            final idx = _modes.indexWhere((m) => m.$1 == _selectedMode);
            if (idx != -1) _modeTabController.animateTo(idx);
          }
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
      ),
    );
  }

  Widget _buildEyeModeSelector(bool isDark) {
    return SegmentedButton<CalculatorEyeMode>(
      segments: const [
        ButtonSegment(
          value: CalculatorEyeMode.both,
          label: Text('Dual Eye (OD & OS)', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
          icon: Icon(Icons.remove_red_eye, size: 16),
        ),
        ButtonSegment(
          value: CalculatorEyeMode.odOnly,
          label: Text('Right (OD)', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        ButtonSegment(
          value: CalculatorEyeMode.osOnly,
          label: Text('Left (OS)', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
      selected: {_eyeMode},
      onSelectionChanged: (Set<CalculatorEyeMode> newSelection) {
        if (newSelection.isNotEmpty && newSelection.first != _eyeMode) {
          HapticFeedback.selectionClick();
          setState(() {
            _eyeMode = newSelection.first;
            if (_eyeMode == CalculatorEyeMode.odOnly) _activeEyeTab = Eye.od;
            if (_eyeMode == CalculatorEyeMode.osOnly) _activeEyeTab = Eye.os;
            _odResult = null;
            _osResult = null;
          });
        }
      },
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    );
  }

  Widget _buildQuickActionsToolbar(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          if (_eyeMode == CalculatorEyeMode.both) ...[
            _quickActionChip(
              icon: Icons.copy_rounded,
              label: 'Copy OD ➔ OS',
              color: const Color(0xFF0284C7),
              onTap: _copyOdToOs,
              isDark: isDark,
            ),
            const SizedBox(width: 8),
            _quickActionChip(
              icon: Icons.swap_horiz_rounded,
              label: 'Swap OD ⇄ OS',
              color: const Color(0xFF7C3AED),
              onTap: _swapEyes,
              isDark: isDark,
            ),
            const SizedBox(width: 8),
          ],
          _quickActionChip(
            icon: Icons.casino_outlined,
            label: '🎲 Random Rx (Self-Quiz)',
            color: Colors.amber.shade700,
            onTap: _generateRandomRx,
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _quickActionChip(
            icon: Icons.quiz_outlined,
            label: '🎯 Practice Quiz',
            color: AppColors.success,
            onTap: () => context.push('/quiz'),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _quickActionChip(
            icon: Icons.menu_book_outlined,
            label: '📖 Rx Guide',
            color: AppColors.primary,
            onTap: () => context.push('/tools/optical-glossary'),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _quickActionChip(
            icon: Icons.restart_alt_rounded,
            label: '🧹 Plano Reset',
            color: Colors.grey.shade600,
            onTap: _resetPlano,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _quickActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return BouncingTapWidget(
      hapticType: HapticFeedbackType.light,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isDark ? color.withValues(alpha: 0.15) : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? color.withValues(alpha: 0.9) : color,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(bool isDark) {
    final activeColor = _activeEyeTab == Eye.od ? const Color(0xFF0284C7) : const Color(0xFF7C3AED);

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_eyeMode == CalculatorEyeMode.both) ...[
              // Dual-Eye Switcher Header
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: BouncingTapWidget(
                        hapticType: HapticFeedbackType.selection,
                        onTap: () => setState(() => _activeEyeTab = Eye.od),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _activeEyeTab == Eye.od
                                ? const Color(0xFF0284C7)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _activeEyeTab == Eye.od
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF0284C7).withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.remove_red_eye_rounded,
                                    size: 15,
                                    color: _activeEyeTab == Eye.od ? Colors.white : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Right Eye (OD)',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: _activeEyeTab == Eye.od ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_odSphere >= 0 ? "+" : ""}${_odSphere.toStringAsFixed(2)} / ${_odCylinder >= 0 ? "+" : ""}${_odCylinder.toStringAsFixed(2)} × $_odAxis°',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: _activeEyeTab == Eye.od ? Colors.white.withValues(alpha: 0.9) : Colors.grey,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: BouncingTapWidget(
                        hapticType: HapticFeedbackType.selection,
                        onTap: () => setState(() => _activeEyeTab = Eye.os),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _activeEyeTab == Eye.os
                                ? const Color(0xFF7C3AED)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _activeEyeTab == Eye.os
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.visibility_rounded,
                                    size: 15,
                                    color: _activeEyeTab == Eye.os ? Colors.white : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Left Eye (OS)',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: _activeEyeTab == Eye.os ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_osSphere >= 0 ? "+" : ""}${_osSphere.toStringAsFixed(2)} / ${_osCylinder >= 0 ? "+" : ""}${_osCylinder.toStringAsFixed(2)} × $_osAxis°',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: _activeEyeTab == Eye.os ? Colors.white.withValues(alpha: 0.9) : Colors.grey,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _eyeMode == CalculatorEyeMode.odOnly ? 'Right Eye (OD) Prescription' : 'Left Eye (OS) Prescription',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tune, size: 14, color: activeColor),
                        const SizedBox(width: 4),
                        Text(
                          'Step: 0.25 D',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: activeColor,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            _buildSpherePicker(isDark, activeColor),
            const SizedBox(height: 20),
            _buildCylinderPicker(isDark),
            const SizedBox(height: 20),
            _buildAxisSlider(isDark),
          ],
        ),
      ),
    );
  }

  Future<void> _showDirectInputDialog({
    required String title,
    required String subtitle,
    required double initialValue,
    required double min,
    required double max,
    required bool isInt,
    required ValueChanged<double> onConfirmed,
    List<double>? presets,
  }) async {
    final controller = TextEditingController(
      text: isInt ? initialValue.round().toString() : initialValue.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Poppins'),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.primary, width: 2),
                      ),
                      suffixText: isInt ? '°' : 'D',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a value';
                      }
                      final parsed = double.tryParse(val.trim());
                      if (parsed == null) {
                        return 'Invalid number format';
                      }
                      if (parsed < min || parsed > max) {
                        return 'Out of range ($min to $max)';
                      }
                      return null;
                    },
                  ),
                  if (presets != null && presets.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Common Clinical Presets',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey, fontFamily: 'Poppins'),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presets.map((p) {
                        final label = isInt
                            ? '${p.round()}°'
                            : (p >= 0 ? '+${p.toStringAsFixed(2)} D' : '${p.toStringAsFixed(2)} D');
                        return ActionChip(
                          label: Text(label, style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
                          onPressed: () {
                            controller.text = isInt ? p.round().toString() : p.toStringAsFixed(2);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Cancel', style: TextStyle(fontFamily: 'Poppins')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final parsed = double.parse(controller.text.trim());
                              onConfirmed(parsed);
                              Navigator.pop(ctx);
                              HapticFeedback.lightImpact();
                            }
                          },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Confirm', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpherePicker(bool isDark, Color eyeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.lens, size: 14, color: eyeColor),
                const SizedBox(width: 6),
                const Text(
                  'Sphere (Ds)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Decrement 0.25 D',
                  onPressed: () => _updateSphere(_currentSphere - 0.25),
                ),
                const SizedBox(width: 4),
                BouncingTapWidget(
                  hapticType: HapticFeedbackType.light,
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Enter Sphere Power',
                      subtitle: 'Clinical range: -30.00 to +30.00 D (0.25 D step)',
                      initialValue: _currentSphere,
                      min: -30.0,
                      max: 30.0,
                      isInt: false,
                      presets: [-6.00, -3.00, -1.00, 0.00, 1.00, 3.00, 6.00],
                      onConfirmed: (val) => _updateSphere(val),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: eyeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: eyeColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentSphere >= 0 ? '+${_currentSphere.toStringAsFixed(2)} D' : '${_currentSphere.toStringAsFixed(2)} D',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: eyeColor,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit_note_rounded, size: 16, color: eyeColor),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Increment 0.25 D',
                  onPressed: () => _updateSphere(_currentSphere + 0.25),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: eyeColor,
            thumbColor: eyeColor,
          ),
          child: Slider(
            value: _currentSphere.clamp(-20.0, 20.0),
            min: -20.0,
            max: 20.0,
            divisions: 160,
            onChanged: (v) {
              final newSph = (v * 4).round() / 4.0;
              if (newSph != _currentSphere) {
                HapticFeedback.selectionClick();
                _updateSphere(newSph);
              }
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateSphere(_currentSphere - 1.00),
                child: _stepperPill('−1.00', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateSphere(_currentSphere - 0.25),
                child: _stepperPill('−0.25', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateSphere(0),
                child: _stepperPill('Plano', isDark, isSelected: _currentSphere == 0),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateSphere(_currentSphere + 0.25),
                child: _stepperPill('+0.25', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateSphere(_currentSphere + 1.00),
                child: _stepperPill('+1.00', isDark),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCylinderPicker(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.radio_button_checked, size: 14, color: AppColors.error),
                SizedBox(width: 6),
                Text(
                  'Cylinder (Dc)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Decrement 0.25 D',
                  onPressed: () => _updateCylinder(_currentCylinder - 0.25),
                ),
                const SizedBox(width: 4),
                BouncingTapWidget(
                  hapticType: HapticFeedbackType.light,
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Enter Cylinder Power',
                      subtitle: 'Clinical range: -12.00 to +12.00 D (0.25 D step)',
                      initialValue: _currentCylinder,
                      min: -12.0,
                      max: 12.0,
                      isInt: false,
                      presets: [-3.00, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00],
                      onConfirmed: (val) => _updateCylinder(val),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentCylinder >= 0 ? '+${_currentCylinder.toStringAsFixed(2)} D' : '${_currentCylinder.toStringAsFixed(2)} D',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_note_rounded, size: 16, color: AppColors.error),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Increment 0.25 D',
                  onPressed: () => _updateCylinder(_currentCylinder + 0.25),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: AppColors.error,
            thumbColor: AppColors.error,
          ),
          child: Slider(
            value: _currentCylinder.clamp(-10.0, 10.0),
            min: -10.0,
            max: 10.0,
            divisions: 80,
            onChanged: (v) {
              final newCyl = (v * 4).round() / 4.0;
              if (newCyl != _currentCylinder) {
                HapticFeedback.selectionClick();
                _updateCylinder(newCyl);
              }
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateCylinder(_currentCylinder - 1.00),
                child: _stepperPill('−1.00', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateCylinder(_currentCylinder - 0.25),
                child: _stepperPill('−0.25', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateCylinder(0),
                child: _stepperPill('Zero (0.00)', isDark, isSelected: _currentCylinder == 0),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateCylinder(_currentCylinder + 0.25),
                child: _stepperPill('+0.25', isDark),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => _updateCylinder(_currentCylinder + 1.00),
                child: _stepperPill('+1.00', isDark),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAxisSlider(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.explore_outlined, size: 14, color: AppColors.success),
                SizedBox(width: 6),
                Text(
                  'Axis (θ)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Decrement 1°',
                  onPressed: () => _updateAxis(_currentAxis <= 1 ? 180 : _currentAxis - 1),
                ),
                const SizedBox(width: 4),
                BouncingTapWidget(
                  hapticType: HapticFeedbackType.light,
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Enter Cylinder Axis',
                      subtitle: 'Clinical range: 1° to 180°',
                      initialValue: _currentAxis.toDouble(),
                      min: 1.0,
                      max: 180.0,
                      isInt: true,
                      presets: [15, 30, 45, 90, 135, 165, 180],
                      onConfirmed: (val) => _updateAxis(val.round()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_currentAxis°',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_note_rounded, size: 16, color: AppColors.success),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add, size: 16),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Increment 1°',
                  onPressed: () => _updateAxis(_currentAxis >= 180 ? 1 : _currentAxis + 1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: AppColors.success,
            thumbColor: AppColors.success,
          ),
          child: Slider(
            value: _currentAxis.toDouble().clamp(1.0, 180.0),
            min: 1.0,
            max: 180.0,
            divisions: 179,
            onChanged: (v) {
              final newAxis = v.round();
              if (newAxis != _currentAxis) {
                HapticFeedback.selectionClick();
                _updateAxis(newAxis);
              }
            },
          ),
        ),
        Row(
          children: [
            for (final a in [45, 90, 135, 180]) ...[
              Expanded(
                child: BouncingTapWidget(
                  hapticType: HapticFeedbackType.light,
                  onTap: () => _updateAxis(a),
                  child: _stepperPill('$a°', isDark, isSelected: _currentAxis == a, activeColor: AppColors.success),
                ),
              ),
              const SizedBox(width: 6),
            ],
            // Optometry Quick ±90° Orthogonal Flip Button
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.medium,
                onTap: () {
                  final newAxis = _currentAxis > 90 ? _currentAxis - 90 : _currentAxis + 90;
                  _updateAxis(newAxis);
                },
                child: _stepperPill('±90°', isDark, isSelected: true, activeColor: AppColors.warning),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stepperPill(
    String label,
    bool isDark, {
    bool isSelected = false,
    Color? activeColor,
  }) {
    final effectiveColor = activeColor ?? AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected
            ? effectiveColor.withValues(alpha: 0.15)
            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? effectiveColor.withValues(alpha: 0.4)
              : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade300),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? effectiveColor
              : (isDark ? Colors.white70 : Colors.black87),
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  Widget _buildVertexInput(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vertex Distance (d)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                ),
                BouncingTapWidget(
                  hapticType: HapticFeedbackType.light,
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Enter Vertex Distance',
                      subtitle: 'Back vertex distance: 0.0 to 30.0 mm',
                      initialValue: _vertexMm,
                      min: 0.0,
                      max: 30.0,
                      isInt: false,
                      presets: [0.0, 10.0, 12.0, 13.5, 14.0],
                      onConfirmed: (val) => setState(() => _vertexMm = val),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_vertexMm.toStringAsFixed(1)} mm',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_note_rounded, size: 16, color: AppColors.accent),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: _vertexMm,
              min: 0.0,
              max: 25.0,
              divisions: 50,
              activeColor: AppColors.accent,
              onChanged: (v) => setState(() => _vertexMm = (v * 2).round() / 2),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final d in [0.0, 10.0, 12.0, 14.0])
                  BouncingTapWidget(
                    hapticType: HapticFeedbackType.light,
                    onTap: () => setState(() => _vertexMm = d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _vertexMm == d
                            ? AppColors.accent.withValues(alpha: 0.15)
                            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _vertexMm == d ? AppColors.accent : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        d == 0 ? 'CL (0mm)' : '${d.toInt()} mm',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: _vertexMm == d ? FontWeight.bold : FontWeight.normal,
                          color: _vertexMm == d
                              ? AppColors.accent
                              : (isDark ? Colors.white70 : Colors.black87),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransposeButton() {
    return BouncingTapWidget(
      hapticType: HapticFeedbackType.medium,
      onTap: _calculate,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.swap_horiz, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              _getModeLabel(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getModeLabel() {
    final suffix = _eyeMode == CalculatorEyeMode.both
        ? 'Both Eyes (OD & OS)'
        : (_eyeMode == CalculatorEyeMode.odOnly ? 'Right Eye (OD)' : 'Left Eye (OS)');

    switch (_selectedMode) {
      case TranspositionType.simple:
        return 'Transpose $suffix';
      case TranspositionType.sphericalEquivalent:
        return 'Calculate Spherical Equivalent ($suffix)';
      case TranspositionType.toric:
        return 'Calculate Toric Form ($suffix)';
      case TranspositionType.vertex:
        return 'Convert Vertex Distance ($suffix)';
      default:
        return 'Calculate $suffix';
    }
  }

  TranspositionResult _computeSingle(Prescription rx) {
    switch (_selectedMode) {
      case TranspositionType.simple:
        return TranspositionCalculator.simple(rx);
      case TranspositionType.sphericalEquivalent:
        return TranspositionCalculator.sphericalEquivalent(rx);
      case TranspositionType.toric:
        return TranspositionCalculator.toric(rx);
      case TranspositionType.vertex:
        return TranspositionCalculator.vertexDistance(rx, _vertexMm);
      default:
        return TranspositionCalculator.simple(rx);
    }
  }

  void _calculate() {
    final odRx = Prescription(sphere: _odSphere, cylinder: _odCylinder, axis: _odAxis);
    final osRx = Prescription(sphere: _osSphere, cylinder: _osCylinder, axis: _osAxis);

    setState(() {
      if (_eyeMode == CalculatorEyeMode.both) {
        _odResult = _computeSingle(odRx);
        _osResult = _computeSingle(osRx);
      } else if (_eyeMode == CalculatorEyeMode.odOnly) {
        _odResult = _computeSingle(odRx);
        _osResult = null;
      } else {
        _osResult = _computeSingle(osRx);
        _odResult = null;
      }
      _showCross = false;
    });

    HapticFeedback.mediumImpact();
  }

  void _copyOdToOs() {
    setState(() {
      _osSphere = _odSphere;
      _osCylinder = _odCylinder;
      _osAxis = _odAxis;
    });
    if (_hasResults) _calculate();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.copy_rounded, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Copied OD (Right Eye) prescription to OS (Left Eye)', style: TextStyle(fontFamily: 'Poppins')),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _swapEyes() {
    setState(() {
      final s = _odSphere;
      final c = _odCylinder;
      final a = _odAxis;
      _odSphere = _osSphere;
      _odCylinder = _osCylinder;
      _odAxis = _osAxis;
      _osSphere = s;
      _osCylinder = c;
      _osAxis = a;
    });
    if (_hasResults) _calculate();
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Swapped OD ⇄ OS prescriptions', style: TextStyle(fontFamily: 'Poppins')),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _resetPlano() {
    setState(() {
      _odSphere = 0.0;
      _odCylinder = 0.0;
      _odAxis = 90;
      _osSphere = 0.0;
      _osCylinder = 0.0;
      _osAxis = 90;
      _odResult = null;
      _osResult = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Prescriptions reset to Plano (0.00 DS) × 90°', style: TextStyle(fontFamily: 'Poppins')),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _generateRandomRx() {
    final rng = math.Random();
    // Sphere: -6.00 to +5.00 D in 0.25 D steps
    final odSph = ((rng.nextInt(45) - 24) * 0.25).clamp(-12.0, 12.0);
    // Cylinder: non-zero in 0.25 D steps
    final odCylSteps = (rng.nextInt(12) + 1) * (rng.nextBool() ? 1 : -1);
    final odCyl = (odCylSteps * 0.25).clamp(-6.0, 6.0);
    // Axis: 5 to 180 in 5° steps
    final odAxis = (rng.nextInt(36) + 1) * 5;

    // Plausible OS Rx
    final osSph = (odSph + (rng.nextInt(5) - 2) * 0.25).clamp(-12.0, 12.0);
    var osCyl = (odCyl + (rng.nextInt(3) - 1) * 0.25).clamp(-6.0, 6.0);
    if (osCyl == 0.0) osCyl = -0.75;
    final osAxis = ((odAxis + (rng.nextInt(5) - 2) * 5 - 1) % 180) + 1;

    setState(() {
      _odSphere = odSph;
      _odCylinder = odCyl;
      _odAxis = odAxis;
      _osSphere = osSph;
      _osCylinder = osCyl;
      _osAxis = osAxis;
    });
    _calculate();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Text('🎲', style: TextStyle(fontSize: 16)),
            SizedBox(width: 8),
            Text('Random practice prescription generated & calculated!', style: TextStyle(fontFamily: 'Poppins')),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildResultCard(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 3,
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? AppColors.primary.withValues(alpha: 0.3) : AppColors.success.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 22),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Transposed Prescription',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  tooltip: 'Copy Prescription Output',
                  onPressed: _copyResult,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_odResult != null) ...[
              _buildSingleEyeResultTile(
                eyeTitle: 'Right Eye (OD)',
                eyeIcon: Icons.remove_red_eye_rounded,
                accentColor: const Color(0xFF0284C7),
                result: _odResult!,
                isDark: isDark,
              ),
            ],
            if (_odResult != null && _osResult != null) const SizedBox(height: 10),
            if (_osResult != null) ...[
              _buildSingleEyeResultTile(
                eyeTitle: 'Left Eye (OS)',
                eyeIcon: Icons.visibility_rounded,
                accentColor: const Color(0xFF7C3AED),
                result: _osResult!,
                isDark: isDark,
              ),
            ],
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _resultToggle(
                    Icons.format_list_numbered,
                    _showSteps ? 'Hide Steps' : 'Steps',
                    () => setState(() => _showSteps = !_showSteps),
                    isDark,
                  ),
                  const SizedBox(width: 8),
                  if (_activeDetailResult?.transposed != null) ...[
                    _resultToggle(
                      Icons.radio_button_unchecked,
                      _showCross ? 'Hide Cross' : 'Cross',
                      () => setState(() => _showCross = !_showCross),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_activeDetailResult != null && _activeDetailResult!.original.cylinder.abs() > 0.001) ...[
                    _resultToggle(
                      Icons.blur_linear,
                      _showConoid ? 'Hide Sturm' : 'Sturm Ray',
                      () => setState(() => _showConoid = !_showConoid),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_activeDetailResult?.transposed != null) ...[
                    _resultToggle(
                      Icons.explore_outlined,
                      _showMeridianProbe ? 'Hide Probe' : 'Probe θ',
                      () => setState(() => _showMeridianProbe = !_showMeridianProbe),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                  ],
                  _resultToggle(
                    Icons.copy_rounded,
                    'Copy All',
                    _copyResult,
                    isDark,
                  ),
                  const SizedBox(width: 8),
                  _resultToggle(
                    Icons.auto_awesome_rounded,
                    'Ask OptiBot',
                    () {
                      final summaryStr = _combineSummary();
                      context.push(
                        '/optibot',
                        extra: {
                          'initialPrompt': 'Explain this transposed prescription in clinical terms: $summaryStr',
                        },
                      );
                    },
                    isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleEyeResultTile({
    required String eyeTitle,
    required IconData eyeIcon,
    required Color accentColor,
    required TranspositionResult result,
    required bool isDark,
  }) {
    final se = result.original.sphere + (result.original.cylinder / 2.0);
    final seFormatted = se >= 0 ? '+${se.toStringAsFixed(2)} D' : '${se.toStringAsFixed(2)} D';

    AstigmatismAnalysis? astig;
    if (result.original.cylinder.abs() > 0.001) {
      astig = AstigmatismAnalysis.analyze(result.original);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withValues(alpha: 0.25) : accentColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(eyeIcon, size: 15, color: accentColor),
                  const SizedBox(width: 6),
                  Text(
                    eyeTitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'SE: $seFormatted',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Copy $eyeTitle',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: '$eyeTitle: ${result.summary} (Original: ${result.original.formatted})'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Copied $eyeTitle result to clipboard'),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            result.summary,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: accentColor,
              fontFamily: 'Poppins',
              letterSpacing: 0.2,
            ),
          ),
          if (astig != null) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _miniBadge(astig.typeName, isDark),
                _miniBadge(astig.axisTypeName, isDark),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniBadge(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : Colors.black87,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  Widget _resultToggle(IconData icon, String label, VoidCallback onTap, bool isDark) {
    return BouncingTapWidget(
      hapticType: HapticFeedbackType.light,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsCard(bool isDark) {
    final activeResult = _activeDetailResult!;
    final steps = activeResult.steps;

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_stories_outlined, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Step-by-Step Breakdown',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                if (_odResult != null && _osResult != null) ...[
                  SegmentedButton<Eye>(
                    segments: const [
                      ButtonSegment(value: Eye.od, label: Text('OD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                      ButtonSegment(value: Eye.os, label: Text('OS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    ],
                    selected: {_activeEyeTab},
                    onSelectionChanged: (val) => setState(() => _activeEyeTab = val.first),
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            // The 3 Golden Rules Educational Study Guide Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.school_rounded, size: 16, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text(
                        'THE 3 GOLDEN RULES OF TRANSPOSITION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 0.3,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ruleBullet('1. ADD', 'New Sphere = Sphere + Cylinder (Algebraic Sum)', isDark),
                  _ruleBullet('2. FLIP', 'New Cylinder = Invert Sign (+ ⇄ −, magnitude unchanged)', isDark),
                  _ruleBullet('3. ROTATE', 'New Axis = Rotate orthogonal meridian by ±90° (Range 1°–180°)', isDark),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...steps.asMap().entries.map((e) => _buildStepItem(e.key + 1, e.value, isDark)),
          ],
        ),
      ),
    );
  }

  Widget _ruleBullet(String tag, String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tag,
              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : Colors.black87, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(int num, TranspositionStep step, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$num',
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  step.rule,
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey[600], fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black.withValues(alpha: 0.25) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${step.calculation}  =  ',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                      ),
                      Text(
                        step.result,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontFamily: 'Poppins',
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                if (step.hint != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline, size: 15, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            step.hint!,
                            style: const TextStyle(fontSize: 11, color: AppColors.accent, fontFamily: 'Poppins'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpticalCrossCard(bool isDark) {
    final activeResult = _activeDetailResult!;
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Interactive Optical Cross',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                if (_odResult != null && _osResult != null) ...[
                  SegmentedButton<Eye>(
                    segments: const [
                      ButtonSegment(value: Eye.od, label: Text('OD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                      ButtonSegment(value: Eye.os, label: Text('OS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    ],
                    selected: {_activeEyeTab},
                    onSelectionChanged: (val) => setState(() => _activeEyeTab = val.first),
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            InteractiveOpticalCross(
              original: activeResult.original,
              transposed: activeResult.transposed,
              height: 220,
              enableRotation: true,
              showControls: true,
              onAxisChanged: (newAxis) {
                _updateAxis(newAxis);
                _calculate();
              },
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: AppColors.sphereMeridian, label: 'Sphere meridian'),
                SizedBox(width: 20),
                _LegendDot(color: AppColors.cylinderMeridian, label: 'Cylinder meridian'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConoidSturmCard(bool isDark) {
    final activeResult = _activeDetailResult!;
    final originalRx = activeResult.original;

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.blur_linear, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Conoid of Sturm & Focal Planes',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                if (_odResult != null && _osResult != null) ...[
                  SegmentedButton<Eye>(
                    segments: const [
                      ButtonSegment(value: Eye.od, label: Text('OD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                      ButtonSegment(value: Eye.os, label: Text('OS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    ],
                    selected: {_activeEyeTab},
                    onSelectionChanged: (val) => setState(() => _activeEyeTab = val.first),
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            ConoidSturmWidget(
              prescription: originalRx,
              height: 220,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeridianProbeCard(bool isDark) {
    final activeResult = _activeDetailResult!;
    final originalRx = activeResult.original;
    final probePower = AstigmatismAnalysis.calculatePowerAtMeridian(
      rx: originalRx,
      angleDegrees: _probeAngle,
    );

    final angleDiff = (_probeAngle - originalRx.axis).abs() % 180;
    final acuteDiff = angleDiff > 90 ? 180 - angleDiff : angleDiff;

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.explore_outlined, color: AppColors.accent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Arbitrary Meridian Probe (${_activeEyeTab == Eye.od ? "OD" : "OS"})',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Euler's Law",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent, fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'F_θ = F_sph + F_cyl · sin²(θ - α)',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Courier',
                color: isDark ? Colors.white60 : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        'Target Meridian (θ)',
                        style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade600, fontFamily: 'Poppins'),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_probeAngle.toInt()}°',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                  Container(height: 36, width: 1, color: isDark ? Colors.white24 : Colors.black12),
                  Column(
                    children: [
                      Text(
                        'Effective Power (F_θ)',
                        style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade600, fontFamily: 'Poppins'),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${probePower >= 0 ? "+" : ""}${probePower.toStringAsFixed(2)} D',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                thumbColor: AppColors.accent,
                activeTrackColor: AppColors.accent,
                inactiveTrackColor: AppColors.accent.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: _probeAngle,
                min: 1,
                max: 180,
                divisions: 179,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _probeAngle = v);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Meridian is ${acuteDiff.toStringAsFixed(0)}° from cylinder axis (${originalRx.axis}°). Contributing ${(probePower - originalRx.sphere >= 0 ? "+" : "")}${(probePower - originalRx.sphere).toStringAsFixed(2)} D cylinder power.',
                style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white54 : Colors.grey.shade600, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _combineSummary() {
    final buffer = StringBuffer();
    if (_odResult != null) {
      buffer.write('OD: ${_odResult!.summary} [Original: ${_odResult!.original.formatted}]');
    }
    if (_osResult != null) {
      if (buffer.isNotEmpty) buffer.write(' | ');
      buffer.write('OS: ${_osResult!.summary} [Original: ${_osResult!.original.formatted}]');
    }
    return buffer.toString();
  }

  void _copyResult() {
    final summary = _combineSummary();
    if (summary.isEmpty) return;

    Clipboard.setData(ClipboardData(text: summary));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text('Copied: $summary', style: const TextStyle(fontFamily: 'Poppins'))),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins')),
      ],
    );
  }
}
