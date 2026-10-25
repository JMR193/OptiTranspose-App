import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../../domain/entities/astigmatism_analysis.dart';
import '../../../presentation/widgets/interactive_optical_cross.dart';
import '../../../presentation/widgets/conoid_sturm_painter.dart';
import '../../widgets/bouncing_tap_widget.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  TranspositionType _selectedMode = TranspositionType.simple;
  double _sphere = 0.0;
  double _cylinder = 0.0;
  int _axis = 90;
  double _vertexMm = 12.0;

  TranspositionResult? _result;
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
          _result = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _modeTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transposition Calculator',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 19),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMaterial3SegmentedSelector(isDark),
            const SizedBox(height: 16),
            _buildInputCard(isDark),
            if (_selectedMode == TranspositionType.vertex) ...[
              const SizedBox(height: 16),
              _buildVertexInput(isDark),
            ],
            const SizedBox(height: 16),
            _buildTransposeButton(),
            if (_result != null) ...[
              const SizedBox(height: 20),
              _buildResultCard(isDark),
              const SizedBox(height: 14),
              if (_showSteps) _buildStepsCard(isDark),
              const SizedBox(height: 14),
              if (_showCross && _result!.transposed != null)
                _buildOpticalCrossCard(isDark),
              if (_showConoid && _cylinder.abs() > 0.001) ...[
                const SizedBox(height: 14),
                _buildConoidSturmCard(isDark),
              ],
              if (_showMeridianProbe && _result!.transposed != null) ...[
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
              _result = null;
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

  Widget _buildInputCard(bool isDark) {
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
                  'Prescription Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune, size: 14, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Step: 0.25 D',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSpherePicker(isDark),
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
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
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
                      prefixIcon: !isInt
                          ? IconButton(
                              icon: const Icon(Icons.exposure, color: AppColors.primary),
                              tooltip: 'Toggle sign (±)',
                              onPressed: () {
                                final v = OptiNumberParser.parseDoubleOrDefault(controller.text, 0.0);
                                controller.text = (-v).toStringAsFixed(2);
                              },
                            )
                          : null,
                      suffixText: isInt ? '°' : 'D',
                      suffixStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter a value';
                      final numVal = OptiNumberParser.tryParseDouble(val);
                      if (numVal == null) return 'Enter a valid number';
                      if (numVal < min || numVal > max) {
                        return 'Range must be ${isInt ? min.toInt() : min} to ${isInt ? max.toInt() : max}';
                      }
                      return null;
                    },
                    onFieldSubmitted: (val) {
                      if (formKey.currentState?.validate() ?? false) {
                        final parsed = OptiNumberParser.parseDoubleOrDefault(val, initialValue);
                        onConfirmed(parsed);
                        Navigator.pop(ctx);
                        HapticFeedback.mediumImpact();
                      }
                    },
                  ),
                  if (presets != null && presets.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Quick Presets:',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presets.map((preset) {
                        final label = isInt
                            ? '${preset.toInt()}°'
                            : (preset == 0 ? 'Plano (0.00)' : (preset > 0 ? '+${preset.toStringAsFixed(2)}' : preset.toStringAsFixed(2)));
                        return ActionChip(
                          label: Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
                          onPressed: () {
                            controller.text = isInt ? preset.round().toString() : preset.toStringAsFixed(2);
                            HapticFeedback.selectionClick();
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (formKey.currentState?.validate() ?? false) {
                        final parsed = OptiNumberParser.parseDoubleOrDefault(controller.text, initialValue);
                        onConfirmed(parsed);
                        Navigator.pop(ctx);
                        HapticFeedback.mediumImpact();
                      }
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text(
                      'Apply Value',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpherePicker(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sphere (Ds)',
              style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
            ),
            BouncingTapWidget(
              hapticType: HapticFeedbackType.light,
              onTap: () {
                _showDirectInputDialog(
                  title: 'Enter Sphere Power',
                  subtitle: 'Clinical range: -30.00 to +30.00 D',
                  initialValue: _sphere,
                  min: -30.0,
                  max: 30.0,
                  isInt: false,
                  presets: [-4.00, -2.50, -1.00, 0.00, 1.00, 2.50, 4.00],
                  onConfirmed: (val) => setState(() => _sphere = (val * 100).round() / 100.0),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _sphere >= 0 ? '+${_sphere.toStringAsFixed(2)} D' : '${_sphere.toStringAsFixed(2)} D',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit_note_rounded, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: AppColors.primary,
            thumbColor: AppColors.primary,
          ),
          child: Slider(
            value: _sphere.clamp(-30.0, 30.0),
            min: -30.0,
            max: 30.0,
            divisions: 240,
            onChanged: (v) {
              final newSphere = (v * 4).round() / 4;
              if (newSphere != _sphere) {
                HapticFeedback.selectionClick();
                setState(() => _sphere = newSphere);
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
                onTap: () => setState(() => _sphere = (_sphere - 0.25).clamp(-30.0, 30.0)),
                child: _stepperPill('−0.25', isDark),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => setState(() => _sphere = 0),
                child: _stepperPill('Plano (0.00)', isDark, isSelected: _sphere == 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => setState(() => _sphere = (_sphere + 0.25).clamp(-30.0, 30.0)),
                child: _stepperPill('+0.25', isDark),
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
            const Text(
              'Cylinder (Dc)',
              style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
            ),
            BouncingTapWidget(
              hapticType: HapticFeedbackType.light,
              onTap: () {
                _showDirectInputDialog(
                  title: 'Enter Cylinder Power',
                  subtitle: 'Clinical range: -10.00 to +10.00 D',
                  initialValue: _cylinder,
                  min: -10.0,
                  max: 10.0,
                  isInt: false,
                  presets: [-2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50],
                  onConfirmed: (val) => setState(() => _cylinder = (val * 100).round() / 100.0),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _cylinder >= 0 ? '+${_cylinder.toStringAsFixed(2)} D' : '${_cylinder.toStringAsFixed(2)} D',
                      style: const TextStyle(
                        fontSize: 16,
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
            value: _cylinder.clamp(-10.0, 10.0),
            min: -10.0,
            max: 10.0,
            divisions: 80,
            onChanged: (v) {
              final newCyl = (v * 4).round() / 4;
              if (newCyl != _cylinder) {
                HapticFeedback.selectionClick();
                setState(() => _cylinder = newCyl);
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
                onTap: () => setState(() => _cylinder = (_cylinder - 0.25).clamp(-10.0, 10.0)),
                child: _stepperPill('−0.25', isDark),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => setState(() => _cylinder = 0),
                child: _stepperPill('Zero (0.00)', isDark, isSelected: _cylinder == 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.light,
                onTap: () => setState(() => _cylinder = (_cylinder + 0.25).clamp(-10.0, 10.0)),
                child: _stepperPill('+0.25', isDark),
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
            const Text(
              'Axis (θ)',
              style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
            ),
            BouncingTapWidget(
              hapticType: HapticFeedbackType.light,
              onTap: () {
                _showDirectInputDialog(
                  title: 'Enter Cylinder Axis',
                  subtitle: 'Standard ophthalmic axis: 1° to 180°',
                  initialValue: _axis.toDouble(),
                  min: 1,
                  max: 180,
                  isInt: true,
                  presets: [30, 45, 60, 90, 120, 135, 150, 180],
                  onConfirmed: (val) => setState(() => _axis = val.round().clamp(1, 180)),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$_axis°',
                      style: const TextStyle(
                        fontSize: 16,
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
            value: _axis.toDouble(),
            min: 1,
            max: 180,
            divisions: 179,
            onChanged: (v) {
              final newAxis = v.round();
              if (newAxis != _axis) {
                HapticFeedback.selectionClick();
                setState(() => _axis = newAxis);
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
                  onTap: () => setState(() => _axis = a),
                  child: _stepperPill('$a°', isDark, isSelected: _axis == a, activeColor: AppColors.success),
                ),
              ),
              const SizedBox(width: 6),
            ],
            // Optometry Quick ±90° Flip Button
            Expanded(
              child: BouncingTapWidget(
                hapticType: HapticFeedbackType.medium,
                onTap: () {
                  setState(() {
                    _axis = _axis > 90 ? _axis - 90 : _axis + 90;
                  });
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
          fontSize: 12,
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
        padding: const EdgeInsets.all(18),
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
    switch (_selectedMode) {
      case TranspositionType.simple:
        return 'Transpose Prescription';
      case TranspositionType.sphericalEquivalent:
        return 'Calculate Spherical Equivalent';
      case TranspositionType.toric:
        return 'Calculate Toric Form';
      case TranspositionType.vertex:
        return 'Convert Vertex Distance';
      default:
        return 'Calculate';
    }
  }

  void _calculate() {
    final rx = Prescription(sphere: _sphere, cylinder: _cylinder, axis: _axis);
    TranspositionResult result;

    switch (_selectedMode) {
      case TranspositionType.simple:
        result = TranspositionCalculator.simple(rx);
        break;
      case TranspositionType.sphericalEquivalent:
        result = TranspositionCalculator.sphericalEquivalent(rx);
        break;
      case TranspositionType.toric:
        result = TranspositionCalculator.toric(rx);
        break;
      case TranspositionType.vertex:
        result = TranspositionCalculator.vertexDistance(rx, _vertexMm);
        break;
      default:
        result = TranspositionCalculator.simple(rx);
    }

    setState(() {
      _result = result;
      _showCross = false;
    });

    HapticFeedback.mediumImpact();
  }

  Widget _buildResultCard(bool isDark) {
    final result = _result!;
    return Card(
      elevation: isDark ? 0 : 3,
      color: isDark ? AppColors.primary.withValues(alpha: 0.12) : const Color(0xFFF0FDF4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? AppColors.primary.withValues(alpha: 0.4) : AppColors.success.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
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
                      child: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 24),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Transposed Prescription',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  tooltip: 'Copy Transposed Rx',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: result.summary));
                    HapticFeedback.mediumImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Copied: ${result.summary}', style: const TextStyle(fontFamily: 'Poppins'))),
                          ],
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withValues(alpha: 0.25) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                ),
              ),
              child: Text(
                result.summary,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontFamily: 'Poppins',
                  letterSpacing: 0.2,
                ),
              ),
            ),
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
                  if (result.transposed != null) ...[
                    _resultToggle(
                      Icons.radio_button_unchecked,
                      _showCross ? 'Hide Cross' : 'Cross',
                      () => setState(() => _showCross = !_showCross),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_cylinder.abs() > 0.001) ...[
                    _resultToggle(
                      Icons.blur_linear,
                      _showConoid ? 'Hide Sturm' : 'Sturm Ray',
                      () => setState(() => _showConoid = !_showConoid),
                      isDark,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (result.transposed != null) ...[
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
                    'Copy Rx',
                    _copyResult,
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
    final steps = _result!.steps;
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
            const SizedBox(height: 18),
            ...steps.asMap().entries.map((e) => _buildStepItem(e.key + 1, e.value, isDark)),
          ],
        ),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Live Rotation',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InteractiveOpticalCross(
              original: _result!.original,
              transposed: _result!.transposed,
              height: 220,
              enableRotation: true,
              showControls: true,
              onAxisChanged: (newAxis) {
                setState(() {
                  _axis = newAxis;
                  _calculate();
                });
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
    final originalRx = _result!.original;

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
    final originalRx = _result!.original;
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
                const Row(
                  children: [
                    Icon(Icons.explore_outlined, color: AppColors.accent, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Arbitrary Meridian Probe',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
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

  void _copyResult() {
    if (_result == null) return;
    Clipboard.setData(ClipboardData(text: _result!.summary));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Result copied to clipboard!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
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

