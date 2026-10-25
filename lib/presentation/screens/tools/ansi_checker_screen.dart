import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/ansi_tolerance.dart';

class AnsiCheckerScreen extends StatefulWidget {
  const AnsiCheckerScreen({super.key});

  @override
  State<AnsiCheckerScreen> createState() => _AnsiCheckerScreenState();
}

class _AnsiCheckerScreenState extends State<AnsiCheckerScreen> {
  // Ordered Rx
  double _ordSphere = -2.50;
  double _ordCyl = -1.25;
  int _ordAxis = 90;

  // Measured Rx from Lensmeter
  double _measSphere = -2.62;
  double _measCyl = -1.37;
  int _measAxis = 92;

  late AnsiToleranceReport _report;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    final ord = Prescription(sphere: _ordSphere, cylinder: _ordCyl, axis: _ordAxis);
    final meas = Prescription(sphere: _measSphere, cylinder: _measCyl, axis: _measAxis);
    _report = AnsiToleranceReport.evaluate(ordered: ord, measured: meas);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ANSI Z80.1 Lab Checker',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner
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
                Text('🔬', style: TextStyle(fontSize: 24)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ANSI Z80.1 Ophthalmic Lens Standard',
                        style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Verify whether fabricated spectacles comply with legal clinical tolerance standards before dispensing to the patient.',
                        style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Preset Lab Cases
          _buildPresetChips(isDark),
          const SizedBox(height: 16),

          // 1. Ordered Prescription Card
          _buildRxCard(
            title: '1. Ordered Prescription (Doctor’s Rx)',
            sphere: _ordSphere,
            cylinder: _ordCyl,
            axis: _ordAxis,
            onSphereChanged: (v) => setState(() {
              _ordSphere = v;
              _recompute();
            }),
            onCylChanged: (v) => setState(() {
              _ordCyl = v;
              _recompute();
            }),
            onAxisChanged: (v) => setState(() {
              _ordAxis = v;
              _recompute();
            }),
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),

          // 2. Measured Lensmeter Card
          _buildRxCard(
            title: '2. Measured Prescription (Lensmeter)',
            sphere: _measSphere,
            cylinder: _measCyl,
            axis: _measAxis,
            onSphereChanged: (v) => setState(() {
              _measSphere = v;
              _recompute();
            }),
            onCylChanged: (v) => setState(() {
              _measCyl = v;
              _recompute();
            }),
            onAxisChanged: (v) => setState(() {
              _measAxis = v;
              _recompute();
            }),
            color: AppColors.accent,
          ),
          const SizedBox(height: 20),

          // 3. Compliance Overall Result
          _buildVerdictBanner(isDark),
          const SizedBox(height: 16),

          // 4. Itemized Audit Table
          _buildAuditTable(isDark),
          const SizedBox(height: 60),
        ],
      ),
    ),
  );
}

  Widget _buildVerdictBanner(bool isDark) {
    final pass = _report.overallPass;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (pass ? AppColors.success : AppColors.error).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pass ? AppColors.success : AppColors.error, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            pass ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 44,
            color: pass ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pass ? 'PASS — APPROVED FOR DISPENSING' : 'FAIL — LAB REMAKE REQUIRED',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: pass ? AppColors.success : AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pass
                      ? 'All power and meridian parameters fall strictly within ANSI Z80.1 tolerances.'
                      : 'One or more parameters exceed legal tolerance limits. Do not dispense.',
                  style: const TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditTable(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detailed Parameter Audit',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 15),
            ),
            const SizedBox(height: 14),
            ..._report.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.02),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isPass ? Colors.transparent : AppColors.error.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.parameter,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (item.isPass ? AppColors.success : AppColors.error).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.isPass ? 'PASS' : 'FAIL',
                              style: TextStyle(
                                color: item.isPass ? AppColors.success : AppColors.error,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ordered: ${item.orderedValue}', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
                          Text('Measured: ${item.measuredValue}', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Actual Difference: ${item.variance.toStringAsFixed(2)}${item.unit} · Allowable: ±${item.allowableTolerance.toStringAsFixed(2)}${item.unit}',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Poppins',
                          color: item.isPass ? Colors.grey : AppColors.error,
                          fontWeight: item.isPass ? FontWeight.normal : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.standardRule,
                        style: const TextStyle(fontSize: 10, color: Colors.grey, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChips(bool isDark) {
    final presets = [
      (
        'Valid Pass',
        -2.50, -1.25, 90,
        -2.50, -1.25, 92,
      ),
      (
        'Sphere Fail',
        -3.00, -1.00, 180,
        -3.37, -1.00, 180,
      ),
      (
        'Cylinder Fail',
        1.50, -1.00, 45,
        1.50, -1.37, 45,
      ),
      (
        'Axis Fail',
        0.00, -2.50, 120,
        0.00, -2.50, 126,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Preset Audit Cases:',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: presets.map((preset) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  avatar: const Icon(Icons.bolt_rounded, size: 16, color: AppColors.primary),
                  label: Text(preset.$1, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _ordSphere = preset.$2;
                      _ordCyl = preset.$3;
                      _ordAxis = preset.$4;
                      _measSphere = preset.$5;
                      _measCyl = preset.$6;
                      _measAxis = preset.$7;
                      _recompute();
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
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
                      suffixText: isInt ? '°' : 'D',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter a value';
                      final numVal = OptiNumberParser.tryParseDouble(val);
                      if (numVal == null) return 'Enter a valid number';
                      if (numVal < min || numVal > max) {
                        return 'Range: ${isInt ? min.toInt() : min} to ${isInt ? max.toInt() : max}';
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
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: presets.map((p) {
                        final label = isInt ? '${p.toInt()}°' : (p == 0 ? 'Plano (0.00)' : (p > 0 ? '+${p.toStringAsFixed(2)}' : p.toStringAsFixed(2)));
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

  Widget _buildRxCard({
    required String title,
    required double sphere,
    required double cylinder,
    required int axis,
    required ValueChanged<double> onSphereChanged,
    required ValueChanged<double> onCylChanged,
    required ValueChanged<int> onAxisChanged,
    required Color color,
  }) {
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
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14, color: color)),
                const Icon(Icons.touch_app_outlined, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _stepper(
                    label: 'Sphere',
                    value: sphere,
                    step: 0.12, // 1/8th D step for fine lab verification
                    onChanged: onSphereChanged,
                    onTapValue: () {
                      _showDirectInputDialog(
                        title: 'Enter Sphere Power',
                        initialValue: sphere,
                        min: -30.0,
                        max: 30.0,
                        isInt: false,
                        presets: [-3.00, -2.50, -1.00, 0.00, 1.00, 2.50],
                        onConfirmed: onSphereChanged,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stepper(
                    label: 'Cylinder',
                    value: cylinder,
                    step: 0.12,
                    onChanged: onCylChanged,
                    onTapValue: () {
                      _showDirectInputDialog(
                        title: 'Enter Cylinder Power',
                        initialValue: cylinder,
                        min: -10.0,
                        max: 10.0,
                        isInt: false,
                        presets: [-2.00, -1.25, -1.00, -0.50, 0.00],
                        onConfirmed: onCylChanged,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _axisStepper(
                    value: axis,
                    onChanged: onAxisChanged,
                    onTapValue: () {
                      _showDirectInputDialog(
                        title: 'Enter Cylinder Axis',
                        initialValue: axis.toDouble(),
                        min: 1,
                        max: 180,
                        isInt: true,
                        presets: [45, 90, 135, 180],
                        onConfirmed: (v) => onAxisChanged(v.round().clamp(1, 180)),
                      );
                    },
                  ),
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

  Widget _axisStepper({
    required int value,
    required ValueChanged<int> onChanged,
    required VoidCallback onTapValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Axis', style: TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins')),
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
                  onChanged(value <= 1 ? 180 : value - 1);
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
                            '$value°',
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
                  onChanged(value >= 180 ? 1 : value + 1);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
