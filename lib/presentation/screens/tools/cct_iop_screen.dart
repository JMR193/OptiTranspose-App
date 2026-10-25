import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/cct_iop_result.dart';
import '../../widgets/bouncing_tap_widget.dart';

class CctIopScreen extends StatefulWidget {
  const CctIopScreen({super.key});

  @override
  State<CctIopScreen> createState() => _CctIopScreenState();
}

class _CctIopScreenState extends State<CctIopScreen> {
  double _measuredIop = 21.0;
  int _cctMicrons = 545;

  late CctIopResult _result;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    _result = CctIopResult.calculate(
      measuredIop: _measuredIop,
      cctMicrons: _cctMicrons,
    );
  }

  void _showDirectInputDialog({
    required String title,
    required double initialValue,
    required double min,
    required double max,
    required ValueChanged<double> onSubmitted,
  }) {
    final controller = TextEditingController(text: initialValue.toStringAsFixed(initialValue == initialValue.roundToDouble() ? 0 : 1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            labelText: 'Value ($min - $max)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = OptiNumberParser.tryParseDouble(controller.text);
              if (parsed != null && parsed >= min && parsed <= max) {
                onSubmitted(parsed);
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter a valid number between $min and $max')),
                );
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'IOP & Corneal Thickness (CCT)',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clinical Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('👁️', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Goldmann Tonometry & Corneal Biomechanics',
                          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Goldmann Applanation Tonometry (GAT) presumes an average central corneal thickness (CCT) of 520–545 µm. Thinner corneas artificially underestimate true IOP, while thicker corneas overestimate it.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Input Card
            _buildInputCard(isDark),
            const SizedBox(height: 16),

            // Presets Row
            _buildPresetsCard(isDark),
            const SizedBox(height: 16),

            // Nomograms Comparison Cards
            _buildNomogramsCard(isDark),
            const SizedBox(height: 16),

            // Landmark Clinical Trials Card (OHTS & EMGT)
            _buildLandmarkTrialsCard(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(bool isDark) {
    return Card(
      elevation: 0,
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Patient Measurements',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Measured IOP Slider & Input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Measured IOP (GAT):', style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                BouncingTapWidget(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _showDirectInputDialog(
                      title: 'Enter Measured IOP (mmHg)',
                      initialValue: _measuredIop,
                      min: 5.0,
                      max: 55.0,
                      onSubmitted: (v) {
                        setState(() {
                          _measuredIop = v;
                          _recompute();
                        });
                      },
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_measuredIop.toStringAsFixed(1)} mmHg',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins'),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 14, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _measuredIop,
              min: 5.0,
              max: 50.0,
              divisions: 90,
              label: '${_measuredIop.toStringAsFixed(1)} mmHg',
              onChanged: (val) {
                HapticFeedback.selectionClick();
                setState(() {
                  _measuredIop = (val * 2).round() / 2.0;
                  _recompute();
                });
              },
            ),
            const SizedBox(height: 12),

            // CCT Slider & Input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Central Corneal Thickness:', style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                BouncingTapWidget(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _showDirectInputDialog(
                      title: 'Enter CCT (µm)',
                      initialValue: _cctMicrons.toDouble(),
                      min: 400.0,
                      max: 700.0,
                      onSubmitted: (v) {
                        setState(() {
                          _cctMicrons = v.round();
                          _recompute();
                        });
                      },
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_cctMicrons µm',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontFamily: 'Poppins'),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 14, color: AppColors.accent),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _cctMicrons.toDouble(),
              min: 400.0,
              max: 700.0,
              divisions: 60,
              label: '$_cctMicrons µm',
              onChanged: (val) {
                HapticFeedback.selectionClick();
                setState(() {
                  _cctMicrons = (val / 5).round() * 5;
                  _recompute();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetsCard(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Clinical Presets & Phenotypes:',
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildPresetChip('Thin Cornea (490 µm)', 490),
              const SizedBox(width: 8),
              _buildPresetChip('Normal Average (545 µm)', 545),
              const SizedBox(width: 8),
              _buildPresetChip('Thick Cornea (610 µm)', 610),
              const SizedBox(width: 8),
              _buildPresetChip('Post-Refractive (460 µm)', 460),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPresetChip(String label, int cct) {
    final isSelected = _cctMicrons == cct;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          HapticFeedback.selectionClick();
          setState(() {
            _cctMicrons = cct;
            _recompute();
          });
        }
      },
    );
  }

  Widget _buildNomogramsCard(bool isDark) {
    return Card(
      elevation: 0,
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.calculate, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'CCT Adjustment Nomograms',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Comparative output across the 3 most widely referenced tonometry correction algorithms:',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Nomogram 1: Ehlers
            _buildNomogramRow(
              name: 'Ehlers et al. (1975)',
              basis: 'Ref: 520 µm, 0.70 mmHg / 10 µm',
              adjustedIop: _result.ehlersAdjustedIop,
              correction: _result.ehlersCorrection,
              isDark: isDark,
            ),
            const Divider(height: 24),

            // Nomogram 2: Dresden / Kohlhaas
            _buildNomogramRow(
              name: 'Dresden / Kohlhaas (2006)',
              basis: 'Ref: ~550 µm, ~1 mmHg / 24 µm linear',
              adjustedIop: _result.dresdenAdjustedIop,
              correction: _result.dresdenCorrection,
              isDark: isDark,
            ),
            const Divider(height: 24),

            // Nomogram 3: Doughty & Zaman
            _buildNomogramRow(
              name: 'Doughty & Zaman (2000)',
              basis: 'Ref: 535 µm, 0.20 mmHg / 10 µm meta-analysis',
              adjustedIop: _result.doughtyAdjustedIop,
              correction: _result.doughtyCorrection,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNomogramRow({
    required String name,
    required String basis,
    required double adjustedIop,
    required double correction,
    required bool isDark,
  }) {
    final corrSign = correction >= 0 ? '+${correction.toStringAsFixed(1)}' : correction.toStringAsFixed(1);
    final corrColor = correction > 0
        ? Colors.amber.shade700
        : correction < 0
            ? Colors.blue.shade700
            : Colors.grey;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14)),
              const SizedBox(height: 2),
              Text(basis, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: corrColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$corrSign mmHg',
            style: TextStyle(fontWeight: FontWeight.bold, color: corrColor, fontSize: 12, fontFamily: 'Poppins'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${adjustedIop.toStringAsFixed(1)} mmHg',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Poppins', color: AppColors.primary),
              ),
              const Text('Adjusted IOP', style: TextStyle(fontSize: 10, fontFamily: 'Poppins', color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLandmarkTrialsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50.withValues(alpha: isDark ? 0.08 : 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800),
              const SizedBox(width: 8),
              Text(
                'OHTS Landmark Clinical Pearl',
                style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14, color: isDark ? Colors.amber.shade200 : Colors.amber.shade900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _result.ohtsClinicalPearl,
            style: TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.4, color: isDark ? Colors.grey.shade300 : Colors.grey.shade800),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? Colors.black26 : Colors.white70,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Practice Guideline: Do not withhold treatment based solely on a "low adjusted IOP" formula. Look at the optic disc, OCT RNFL, and visual fields!',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
