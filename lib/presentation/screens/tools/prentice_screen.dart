import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/prentice_result.dart';

class PrenticeScreen extends StatefulWidget {
  const PrenticeScreen({super.key});

  @override
  State<PrenticeScreen> createState() => _PrenticeScreenState();
}

class _PrenticeScreenState extends State<PrenticeScreen> {
  bool _isRightEye = true;
  double _sphere = -4.00;
  double _cylinder = -1.50;
  int _axis = 180;

  double _horizontalDecentrationMm = 3.0; // +3mm Out (Temporal)
  double _verticalDecentrationMm = 2.0; // +2mm Up (Superior)

  late PrenticeResult _result;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    final rx = Prescription(sphere: _sphere, cylinder: _cylinder, axis: _axis);
    _result = PrenticeResult.calculate(
      prescription: rx,
      horizontalDecentrationMm: _horizontalDecentrationMm,
      verticalDecentrationMm: _verticalDecentrationMm,
      isRightEye: _isRightEye,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Prentice's Rule Calculator",
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clinical Context Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📐', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prentice’s Rule: Δ = c × F',
                          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Calculates induced prismatic deviation when a lens optical center is decentered away from the patient’s pupil line of sight.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Material 3 Eye Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('OD (Right Eye)', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13)),
                    icon: Icon(Icons.remove_red_eye_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('OS (Left Eye)', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13)),
                    icon: Icon(Icons.remove_red_eye_outlined, size: 18),
                  ),
                ],
                selected: {_isRightEye},
                onSelectionChanged: (set) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _isRightEye = set.first;
                    _recompute();
                  });
                },
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Prescription Input Card
            _buildPrescriptionCard(isDark),
            const SizedBox(height: 16),

            // Decentration Controls Card
            _buildDecentrationControlsCard(isDark),
            const SizedBox(height: 18),

            // Induced Prism Results Card
            _buildResultsCard(isDark),
            const SizedBox(height: 16),

            // 2D Vector Visualizer Card
            _buildPrismDiagramCard(isDark),
            const SizedBox(height: 16),

            // Clinical Pearl Card
            _buildClinicalPearlCard(isDark),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Future<void> _showDirectInputDialog({
    required String title,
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
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                      Text(
                        title,
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 17, fontWeight: FontWeight.bold),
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
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      suffixText: isInt ? '°' : '',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter a value';
                      final numVal = isInt
                          ? OptiNumberParser.tryParseInt(val)?.toDouble()
                          : OptiNumberParser.tryParseDouble(val);
                      if (numVal == null) return 'Enter a valid number';
                      if (numVal < min || numVal > max) {
                        return 'Range: ${isInt ? min.toInt() : min} to ${isInt ? max.toInt() : max}';
                      }
                      return null;
                    },
                    onFieldSubmitted: (val) {
                      if (formKey.currentState?.validate() ?? false) {
                        final parsed = isInt
                            ? (OptiNumberParser.tryParseInt(val) ?? min.toInt()).toDouble()
                            : (OptiNumberParser.tryParseDouble(val) ?? min);
                        onConfirmed(parsed);
                        Navigator.pop(ctx);
                        HapticFeedback.mediumImpact();
                      }
                    },
                  ),
                  if (presets != null && presets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: presets.map((p) {
                        final label = isInt ? '${p.toInt()}°' : (p > 0 ? '+${p.toStringAsFixed(2)}' : p.toStringAsFixed(2));
                        return ActionChip(
                          label: Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
                          onPressed: () {
                            controller.text = isInt ? p.round().toString() : p.toStringAsFixed(2);
                            HapticFeedback.selectionClick();
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () {
                      if (formKey.currentState?.validate() ?? false) {
                        final parsed = isInt
                            ? (OptiNumberParser.tryParseInt(controller.text) ?? min.toInt()).toDouble()
                            : (OptiNumberParser.tryParseDouble(controller.text) ?? min);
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
                    child: const Text('Set Value', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrescriptionCard(bool isDark) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lens Prescription (${_isRightEye ? "OD / Right Eye" : "OS / Left Eye"})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                ),
                const Icon(Icons.touch_app_outlined, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _stepper(
                    label: 'Sphere (D)',
                    value: _sphere,
                    step: 0.25,
                    onChanged: (v) {
                      setState(() {
                        _sphere = v;
                        _recompute();
                      });
                    },
                    onTapValue: () {
                      _showDirectInputDialog(
                        title: 'Enter Sphere Power',
                        initialValue: _sphere,
                        min: -30.0,
                        max: 30.0,
                        isInt: false,
                        presets: [-6.00, -4.00, -2.00, 0.00, 2.00, 4.00],
                        onConfirmed: (v) => setState(() {
                          _sphere = (v * 100).round() / 100.0;
                          _recompute();
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stepper(
                    label: 'Cylinder (D)',
                    value: _cylinder,
                    step: 0.25,
                    onChanged: (v) {
                      setState(() {
                        _cylinder = v;
                        _recompute();
                      });
                    },
                    onTapValue: () {
                      _showDirectInputDialog(
                        title: 'Enter Cylinder Power',
                        initialValue: _cylinder,
                        min: -10.0,
                        max: 10.0,
                        isInt: false,
                        presets: [-3.00, -2.00, -1.50, -1.00, 0.00],
                        onConfirmed: (v) => setState(() {
                          _cylinder = (v * 100).round() / 100.0;
                          _recompute();
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _axisStepper(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepper({
    required String label,
    required double value,
    required double step,
    required ValueChanged<double> onChanged,
    required VoidCallback onTapValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins')),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.remove, size: 16, color: AppColors.primary),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onChanged(((value - step) * 100).round() / 100.0);
                },
              ),
              Expanded(
                child: InkWell(
                  onTap: onTapValue,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            value >= 0 ? '+${value.toStringAsFixed(2)}' : value.toStringAsFixed(2),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.edit_note_rounded, size: 13, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onChanged(((value + step) * 100).round() / 100.0);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _axisStepper() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Axis (°)', style: TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins')),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.remove, size: 16, color: AppColors.primary),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _axis = _axis <= 1 ? 180 : _axis - 1;
                    _recompute();
                  });
                },
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Enter Cylinder Axis',
                      initialValue: _axis.toDouble(),
                      min: 1,
                      max: 180,
                      isInt: true,
                      presets: [45, 90, 135, 180],
                      onConfirmed: (v) => setState(() {
                        _axis = v.round().clamp(1, 180);
                        _recompute();
                      }),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '$_axis°',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.edit_note_rounded, size: 13, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _axis = _axis >= 180 ? 1 : _axis + 1;
                    _recompute();
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDecentrationControlsCard(bool isDark) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pupil Decentration Distance (mm)',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            const SizedBox(height: 14),

            // Horizontal Decentration
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Horizontal Decentration:', style: TextStyle(fontSize: 13, fontFamily: 'Poppins')),
                InkWell(
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Horizontal Decentration (mm)',
                      initialValue: _horizontalDecentrationMm,
                      min: -15.0,
                      max: 15.0,
                      isInt: false,
                      presets: [-5.0, -3.0, 0.0, 3.0, 5.0],
                      onConfirmed: (v) => setState(() {
                        _horizontalDecentrationMm = (v * 10).round() / 10.0;
                        _recompute();
                      }),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _horizontalDecentrationMm >= 0
                              ? '${_horizontalDecentrationMm.toStringAsFixed(1)} mm Temporal (Out)'
                              : '${_horizontalDecentrationMm.abs().toStringAsFixed(1)} mm Nasal (In)',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins', fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_note_rounded, size: 14, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _horizontalDecentrationMm.clamp(-8.0, 8.0),
              min: -8.0,
              max: 8.0,
              divisions: 32,
              label: '${_horizontalDecentrationMm.toStringAsFixed(1)} mm',
              onChanged: (v) {
                setState(() {
                  _horizontalDecentrationMm = (v * 2).round() / 2;
                  _recompute();
                });
              },
            ),
            const SizedBox(height: 10),

            // Vertical Decentration
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Vertical Decentration:', style: TextStyle(fontSize: 13, fontFamily: 'Poppins')),
                InkWell(
                  onTap: () {
                    _showDirectInputDialog(
                      title: 'Vertical Decentration (mm)',
                      initialValue: _verticalDecentrationMm,
                      min: -15.0,
                      max: 15.0,
                      isInt: false,
                      presets: [-4.0, -2.0, 0.0, 2.0, 4.0],
                      onConfirmed: (v) => setState(() {
                        _verticalDecentrationMm = (v * 10).round() / 10.0;
                        _recompute();
                      }),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _verticalDecentrationMm >= 0
                              ? '${_verticalDecentrationMm.toStringAsFixed(1)} mm Up (Superior)'
                              : '${_verticalDecentrationMm.abs().toStringAsFixed(1)} mm Down (Inferior)',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontFamily: 'Poppins', fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_note_rounded, size: 14, color: AppColors.accent),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _verticalDecentrationMm.clamp(-8.0, 8.0),
              min: -8.0,
              max: 8.0,
              divisions: 32,
              activeColor: AppColors.accent,
              label: '${_verticalDecentrationMm.toStringAsFixed(1)} mm',
              onChanged: (v) {
                setState(() {
                  _verticalDecentrationMm = (v * 2).round() / 2;
                  _recompute();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard(bool isDark) {
    return Card(
      color: AppColors.primary.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.visibility_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Induced Prismatic Effect',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Poppins'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Horizontal Result
            _prismRow(
              title: 'Horizontal Prism:',
              value: _result.horizontalFormatted,
              passesAnsi: _result.meetsAnsiHorizontal,
              ansiLimit: 'ANSI Z80.1: ≤ 0.67Δ',
            ),
            const Divider(height: 24),

            // Vertical Result
            _prismRow(
              title: 'Vertical Prism:',
              value: _result.verticalFormatted,
              passesAnsi: _result.meetsAnsiVertical,
              ansiLimit: 'ANSI Z80.1: ≤ 0.33Δ',
            ),
            const Divider(height: 24),

            // Resultant Vector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resultant Oblique Vector:',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${_result.resultantPrismDelta.toStringAsFixed(2)}Δ at ${_result.resultantAngleDegrees.toStringAsFixed(0)}°',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
                label: const Text('Consult OptiBot on Induced Prism', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () {
                  final prompt = 'Explain Prentice\'s rule for ${_isRightEye ? "OD" : "OS"}: Rx ${_result.prescription.formatted} decentered ${_horizontalDecentrationMm >= 0 ? "+" : ""}${_horizontalDecentrationMm.toStringAsFixed(1)}mm H, ${_verticalDecentrationMm >= 0 ? "+" : ""}${_verticalDecentrationMm.toStringAsFixed(1)}mm V. Induced: ${_result.horizontalFormatted}, ${_result.verticalFormatted}. Does it pass ANSI Z80.1?';
                  context.push('/optibot', extra: {'initialPrompt': prompt});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _prismRow({
    required String title,
    required String value,
    required bool passesAnsi,
    required String ansiLimit,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 13)),
            Text(ansiLimit, style: const TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins')),
          ],
        ),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (passesAnsi ? AppColors.success : AppColors.error).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                passesAnsi ? 'PASS' : 'EXCEEDS',
                style: TextStyle(
                  color: passesAnsi ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClinicalPearlCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💡', style: TextStyle(fontSize: 22)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clinical Dispensing Rule:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Human eyes tolerate horizontal prismatic imbalance (BI/BO) much better than vertical imbalance (BU/BD). An unprescribed vertical prism of just 0.50Δ can cause intractable asthenopia and diplopia!',
                  style: TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrismDiagramCard(bool isDark) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.hub_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  '2D Decentration & Prism Vector',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Blue center = Optical Center (OC) · Amber dot = Pupil · Red vector = Induced Prism Base direction',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: isDark ? Colors.white60 : Colors.black54),
            ),
            const SizedBox(height: 14),
            Center(
              child: SizedBox(
                width: 260,
                height: 220,
                child: CustomPaint(
                  painter: _PrismVectorPainter(
                    horizontalMm: _horizontalDecentrationMm,
                    verticalMm: _verticalDecentrationMm,
                    prismDelta: _result.resultantPrismDelta,
                    prismAngleDeg: _result.resultantAngleDegrees,
                    isRightEye: _isRightEye,
                    isDark: isDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrismVectorPainter extends CustomPainter {
  final double horizontalMm;
  final double verticalMm;
  final double prismDelta;
  final double prismAngleDeg;
  final bool isRightEye;
  final bool isDark;

  _PrismVectorPainter({
    required this.horizontalMm,
    required this.verticalMm,
    required this.prismDelta,
    required this.prismAngleDeg,
    required this.isRightEye,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 22.0;

    final ringPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final r in [2.0, 4.0, 6.0, 8.0]) {
      canvas.drawCircle(center, r * scale, ringPaint);
    }

    final lensPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, 10.0 * scale, lensPaint);

    final crossPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.25)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(center.dx - 10 * scale, center.dy), Offset(center.dx + 10 * scale, center.dy), crossPaint);
    canvas.drawLine(Offset(center.dx, center.dy - 10 * scale), Offset(center.dx, center.dy + 10 * scale), crossPaint);

    final ocPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(center, 4, ocPaint);

    final pupilX = center.dx + (isRightEye ? horizontalMm : -horizontalMm) * scale;
    final pupilY = center.dy - verticalMm * scale;
    final pupilPos = Offset(pupilX, pupilY);

    final pupilPaint = Paint()..color = Colors.amber.shade700;
    canvas.drawCircle(pupilPos, 6, pupilPaint);
    final pupilGlow = Paint()
      ..color = Colors.amber.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(pupilPos, 9, pupilGlow);

    if (prismDelta > 0.05) {
      final rad = prismAngleDeg * (math.pi / 180.0);
      final arrowLen = (prismDelta * 8.0).clamp(15.0, 55.0);
      final endX = pupilPos.dx + arrowLen * math.cos(rad);
      final endY = pupilPos.dy - arrowLen * math.sin(rad);
      final endPos = Offset(endX, endY);

      final vectorPaint = Paint()
        ..color = AppColors.error
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(pupilPos, endPos, vectorPaint);

      const headLen = 8.0;
      final angle = math.atan2(pupilPos.dy - endPos.dy, pupilPos.dx - endPos.dx);
      const headAngle = math.pi / 6;
      final p1 = Offset(endPos.dx + headLen * math.cos(angle + headAngle), endPos.dy + headLen * math.sin(angle + headAngle));
      final p2 = Offset(endPos.dx + headLen * math.cos(angle - headAngle), endPos.dy + headLen * math.sin(angle - headAngle));

      final path = Path()
        ..moveTo(endPos.dx, endPos.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = AppColors.error);
    }

    final textStyle = TextStyle(
      fontSize: 10,
      fontFamily: 'Poppins',
      fontWeight: FontWeight.bold,
      color: isDark ? Colors.white54 : Colors.black45,
    );
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    void drawText(String text, Offset pos) {
      textPainter.text = TextSpan(text: text, style: textStyle);
      textPainter.layout();
      textPainter.paint(canvas, Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2));
    }

    final tLabel = isRightEye ? 'T (Out)' : 'N (In)';
    final nLabel = isRightEye ? 'N (In)' : 'T (Out)';
    drawText('Sup', Offset(center.dx, center.dy - 10 * scale - 10));
    drawText('Inf', Offset(center.dx, center.dy + 10 * scale + 10));
    drawText(tLabel, Offset(center.dx + 10 * scale + 16, center.dy));
    drawText(nLabel, Offset(center.dx - 10 * scale - 16, center.dy));
  }

  @override
  bool shouldRepaint(covariant _PrismVectorPainter oldDelegate) {
    return oldDelegate.horizontalMm != horizontalMm ||
        oldDelegate.verticalMm != verticalMm ||
        oldDelegate.prismDelta != prismDelta ||
        oldDelegate.isRightEye != isRightEye ||
        oldDelegate.isDark != isDark;
  }
}
