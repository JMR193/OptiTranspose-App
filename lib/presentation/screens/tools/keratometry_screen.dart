import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/keratometry_result.dart';

class KeratometryScreen extends StatefulWidget {
  const KeratometryScreen({super.key});

  @override
  State<KeratometryScreen> createState() => _KeratometryScreenState();
}

class _KeratometryScreenState extends State<KeratometryScreen> {
  // OD Inputs
  double _odK1 = 43.00;
  int _odK1Axis = 180;
  double _odK2 = 44.50;
  int _odK2Axis = 90;

  // OS Inputs
  double _osK1 = 43.25;
  int _osK1Axis = 175;
  double _osK2 = 44.25;
  int _osK2Axis = 85;

  int _selectedEyeTab = 0; // 0: OD, 1: OS, 2: Bilateral Variation

  late SingleEyeKeratometry _odResult;
  late SingleEyeKeratometry _osResult;
  late KeratometryVariationReport _variationReport;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    _odResult = SingleEyeKeratometry.calculate(
      k1D: _odK1,
      k1Axis: _odK1Axis,
      k2D: _odK2,
      k2Axis: _odK2Axis,
    );
    _osResult = SingleEyeKeratometry.calculate(
      k1D: _osK1,
      k1Axis: _osK1Axis,
      k2D: _osK2,
      k2Axis: _osK2Axis,
    );
    _variationReport = KeratometryVariationReport.evaluate(
      od: _odResult,
      os: _osResult,
    );
  }

  void _applyPreset({
    required double odK1,
    required int odA1,
    required double odK2,
    required int odA2,
    required double osK1,
    required int osA1,
    required double osK2,
    required int osA2,
  }) {
    HapticFeedback.selectionClick();
    setState(() {
      _odK1 = odK1;
      _odK1Axis = odA1;
      _odK2 = odK2;
      _odK2Axis = odA2;
      _osK1 = osK1;
      _osK1Axis = osA1;
      _osK2 = osK2;
      _osK2Axis = osA2;
      _recompute();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'K Readings & Variation Finder',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clinical Header Banner
            _buildHeaderBanner(isDark),
            const SizedBox(height: 16),

            // Quick Clinical Presets
            _buildPresetChips(isDark),
            const SizedBox(height: 16),

            // Eye View Mode Segmented Selector
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('OD (Right)', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.bold)),
                  icon: Icon(Icons.remove_red_eye_rounded, size: 16),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('OS (Left)', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.bold)),
                  icon: Icon(Icons.remove_red_eye_outlined, size: 16),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('Bilateral Asymmetry', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.bold)),
                  icon: Icon(Icons.compare_arrows_rounded, size: 16),
                ),
              ],
              selected: {_selectedEyeTab},
              onSelectionChanged: (set) {
                HapticFeedback.selectionClick();
                setState(() => _selectedEyeTab = set.first);
              },
            ),
            const SizedBox(height: 18),

            if (_selectedEyeTab == 0) ...[
              _buildEyeInputCard(
                eyeLabel: 'Right Eye (OD) Keratometry',
                k1: _odK1,
                a1: _odK1Axis,
                k2: _odK2,
                a2: _odK2Axis,
                onK1Changed: (v) => setState(() { _odK1 = v; _recompute(); }),
                onA1Changed: (v) => setState(() { _odK1Axis = v; _recompute(); }),
                onK2Changed: (v) => setState(() { _odK2 = v; _recompute(); }),
                onA2Changed: (v) => setState(() { _odK2Axis = v; _recompute(); }),
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSingleEyeAnalysisCard(_odResult, 'OD', isDark),
            ] else if (_selectedEyeTab == 1) ...[
              _buildEyeInputCard(
                eyeLabel: 'Left Eye (OS) Keratometry',
                k1: _osK1,
                a1: _osK1Axis,
                k2: _osK2,
                a2: _osK2Axis,
                onK1Changed: (v) => setState(() { _osK1 = v; _recompute(); }),
                onA1Changed: (v) => setState(() { _osK1Axis = v; _recompute(); }),
                onK2Changed: (v) => setState(() { _osK2 = v; _recompute(); }),
                onA2Changed: (v) => setState(() { _osK2Axis = v; _recompute(); }),
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSingleEyeAnalysisCard(_osResult, 'OS', isDark),
            ] else ...[
              _buildBilateralVariationCard(_variationReport, isDark),
            ],

            const SizedBox(height: 18),
            _buildClinicalFormulasCard(isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🎯', style: TextStyle(fontSize: 24)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keratometry (K) & Variation Analyzer',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  'Analyze corneal curvature, determine astigmatism types (WTR/ATR), calculate Javal spectacle cylinder, check 90° orthogonality, and flag inter-eye ectasia asymmetry.',
                  style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChips(bool isDark) {
    final presets = [
      ('Normal WTR', 43.00, 180, 44.50, 90, 43.25, 175, 44.50, 85),
      ('ATR Astigmatism', 44.75, 180, 42.50, 90, 44.50, 180, 42.75, 90),
      ('High Oblique', 42.75, 45, 45.75, 135, 43.00, 40, 45.50, 130),
      ('Keratoconus Suspect', 46.50, 165, 50.25, 75, 43.25, 180, 44.50, 90),
      ('Irregular Non-Orthogonal', 43.00, 180, 45.00, 65, 43.50, 175, 44.75, 85),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: presets.map((p) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: const Icon(Icons.flash_on_rounded, size: 14, color: AppColors.primary),
              label: Text(p.$1, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
              onPressed: () => _applyPreset(
                odK1: p.$2, odA1: p.$3, odK2: p.$4, odA2: p.$5,
                osK1: p.$6, osA1: p.$7, osK2: p.$8, osA2: p.$9,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEyeInputCard({
    required String eyeLabel,
    required double k1,
    required int a1,
    required double k2,
    required int a2,
    required ValueChanged<double> onK1Changed,
    required ValueChanged<int> onA1Changed,
    required ValueChanged<double> onK2Changed,
    required ValueChanged<int> onA2Changed,
    required bool isDark,
  }) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyeLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 15),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _stepper(
                    label: 'Meridian 1 (D)',
                    value: k1,
                    step: 0.25,
                    min: 30.0,
                    max: 65.0,
                    onChanged: onK1Changed,
                    onTapValue: () => _showDirectInputDialog(
                      title: 'Enter Meridian 1 Power',
                      initialValue: k1,
                      min: 30.0,
                      max: 65.0,
                      isInt: false,
                      onConfirmed: onK1Changed,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _stepper(
                    label: 'Axis 1 (°)',
                    value: a1.toDouble(),
                    step: 1.0,
                    min: 1.0,
                    max: 180.0,
                    isInt: true,
                    onChanged: (v) => onA1Changed(v.round()),
                    onTapValue: () => _showDirectInputDialog(
                      title: 'Enter Meridian 1 Axis',
                      initialValue: a1.toDouble(),
                      min: 1.0,
                      max: 180.0,
                      isInt: true,
                      onConfirmed: (v) => onA1Changed(v.round()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _stepper(
                    label: 'Meridian 2 (D)',
                    value: k2,
                    step: 0.25,
                    min: 30.0,
                    max: 65.0,
                    onChanged: onK2Changed,
                    onTapValue: () => _showDirectInputDialog(
                      title: 'Enter Meridian 2 Power',
                      initialValue: k2,
                      min: 30.0,
                      max: 65.0,
                      isInt: false,
                      onConfirmed: onK2Changed,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _stepper(
                    label: 'Axis 2 (°)',
                    value: a2.toDouble(),
                    step: 1.0,
                    min: 1.0,
                    max: 180.0,
                    isInt: true,
                    onChanged: (v) => onA2Changed(v.round()),
                    onTapValue: () => _showDirectInputDialog(
                      title: 'Enter Meridian 2 Axis',
                      initialValue: a2.toDouble(),
                      min: 1.0,
                      max: 180.0,
                      isInt: true,
                      onConfirmed: (v) => onA2Changed(v.round()),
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

  Widget _buildSingleEyeAnalysisCard(SingleEyeKeratometry eye, String label, bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$label Corneal Astigmatism (ΔK)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 15),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (eye.isOrthogonal ? AppColors.primary : AppColors.error).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    eye.isOrthogonal ? 'Orthogonal (90°)' : 'Non-Orthogonal (${eye.axisSeparation}°)',
                    style: TextStyle(
                      color: eye.isOrthogonal ? AppColors.primary : AppColors.error,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Main Metric Tiles
            Row(
              children: [
                Expanded(
                  child: _metricTile(
                    'Corneal Cyl (ΔK)',
                    '${eye.deltaK.toStringAsFixed(2)} D',
                    '|K₂ − K₁|',
                    AppColors.accent,
                    isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _metricTile(
                    'Mean K',
                    '${eye.meanK.toStringAsFixed(2)} D',
                    'Spherical Equivalent',
                    AppColors.primary,
                    isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _metricTile(
                    'Flat Radius (r₁)',
                    '${eye.flatRadiusMm.toStringAsFixed(2)} mm',
                    '337.5 / K_flat',
                    AppColors.success,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Flat K and Steep K Row
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
              ),
              child: Column(
                children: [
                  _kRow('Flat K (K₁)', '${eye.flatK.toStringAsFixed(2)} D @ ${eye.flatAxis}°', '${eye.flatRadiusMm.toStringAsFixed(2)} mm'),
                  const Divider(height: 16),
                  _kRow('Steep K (K₂)', '${eye.steepK.toStringAsFixed(2)} D @ ${eye.steepAxis}°', '${eye.steepRadiusMm.toStringAsFixed(2)} mm'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Astigmatism Type & Curvature Badges
            Text(
              'Classification: ${eye.astigmatismType.title}',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: eye.astigmatismType == CornealAstigmatismType.irregular ? AppColors.error : AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              eye.astigmatismType.description,
              style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
            ),
            const SizedBox(height: 12),

            // Javal's Rule Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.accent),
                      SizedBox(width: 6),
                      Text(
                        'Javal’s Rule Predicted Spectacle Cyl:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${eye.javalSpectacleCylinder.toStringAsFixed(2)} DC × ${eye.javalSpectacleAxis}°',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    eye.javalRuleFormula,
                    style: const TextStyle(fontSize: 11.5, fontFamily: 'Poppins', color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Contact Lens Fit on K
            Row(
              children: [
                const Icon(Icons.lens_outlined, size: 16, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recommended CL Base Curve (Fit on K): ${eye.recommendedClBaseCurveMm.toStringAsFixed(1)} mm (Flat r + 0.1mm)',
                    style: const TextStyle(fontSize: 12, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
                label: Text('Ask OptiBot to Analyze $label K Readings', style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () {
                  final prompt = 'Analyze these K readings: $label: ${eye.k1D.toStringAsFixed(2)} @ ${eye.k1Axis} / ${eye.k2D.toStringAsFixed(2)} @ ${eye.k2Axis}';
                  context.push('/optibot', extra: {'initialPrompt': prompt});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBilateralVariationCard(KeratometryVariationReport rep, bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: rep.hasSignificantAsymmetry ? AppColors.error : (isDark ? Colors.white12 : Colors.black12),
          width: rep.hasSignificantAsymmetry ? 1.5 : 1.0,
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
                  'Bilateral Inter-Eye Variation',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rep.hasSignificantAsymmetry ? '⚠️ High Asymmetry (>1.00 D)' : '✅ Normal Symmetry',
                    style: TextStyle(
                      color: rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Side-by-side comparison table
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2.5),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade200),
                  children: const [
                    Padding(padding: EdgeInsets.all(8), child: Text('Parameter', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: EdgeInsets.all(8), child: Text('OD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: EdgeInsets.all(8), child: Text('OS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: EdgeInsets.all(8), child: Text('Diff |Δ|', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Poppins'))),
                  ],
                ),
                TableRow(
                  children: [
                    const Padding(padding: EdgeInsets.all(8), child: Text('Mean K', style: TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.od.meanK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.os.meanK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        '${rep.interEyeMeanKDifference.toStringAsFixed(2)} D',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          color: rep.interEyeMeanKDifference >= 1.00 ? AppColors.error : null,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    const Padding(padding: EdgeInsets.all(8), child: Text('Toricity (ΔK)', style: TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.od.deltaK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.os.deltaK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        '${rep.interEyeDeltaKDifference.toStringAsFixed(2)} D',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          color: rep.interEyeDeltaKDifference >= 1.25 ? AppColors.error : null,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    const Padding(padding: EdgeInsets.all(8), child: Text('Steep K', style: TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.od.steepK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(padding: const EdgeInsets.all(8), child: Text('${rep.os.steepK.toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('${((rep.od.steepK - rep.os.steepK).abs()).toStringAsFixed(2)} D', style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ectasia Risk Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    rep.hasSignificantAsymmetry ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                    color: rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ectasia Screening Assessment',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: rep.hasSignificantAsymmetry ? AppColors.error : AppColors.success,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          rep.ectasiaRiskAssessment,
                          style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Clinical Pearls
            const Text(
              'Clinical Diagnostic Insights:',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13),
            ),
            const SizedBox(height: 8),
            ...rep.clinicalPearls.map((pearl) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  Expanded(
                    child: Text(
                      pearl,
                      style: const TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.4),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
                label: const Text('Consult OptiBot on Keratoconus / Ectasia Risk', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () {
                  final prompt = 'Evaluate bilateral keratometry asymmetry: OD ${rep.od.k1D.toStringAsFixed(2)} @ ${rep.od.k1Axis} / ${rep.od.k2D.toStringAsFixed(2)} @ ${rep.od.k2Axis} vs OS ${rep.os.k1D.toStringAsFixed(2)} @ ${rep.os.k1Axis} / ${rep.os.k2D.toStringAsFixed(2)} @ ${rep.os.k2Axis}. Inter-eye ΔMean K is ${rep.interEyeMeanKDifference.toStringAsFixed(2)} D. Is there suspicion of keratoconus?';
                  context.push('/optibot', extra: {'initialPrompt': prompt});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClinicalFormulasCard(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Ophthalmic Keratometry Invariants',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              '1. Standard Keratometric Index: n = 1.3375, so r(mm) = 337.5 / K(D).\n'
              '2. WTR Astigmatism: Steep meridian is vertical (60°–120°).\n'
              '3. ATR Astigmatism: Steep meridian is horizontal (150°–180° or 1°–30°).\n'
              '4. Javal’s Rule: Total Cyl = 1.25 × ΔK − 0.50 D ATR (adds +0.50 D for ATR, subtracts 0.50 D for WTR).\n'
              '5. Inter-Eye Asymmetry: Mean K difference between OD and OS > 1.00 D is a primary early warning sign for keratoconus.',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kRow(String label, String dStr, String mmStr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600)),
        Row(
          children: [
            Text(dStr, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(width: 8),
            Text('($mmStr)', style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.grey)),
          ],
        ),
      ],
    );
  }

  Widget _metricTile(String title, String val, String sub, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 10, fontFamily: 'Poppins', color: color, fontWeight: FontWeight.bold), maxLines: 1),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(fontSize: 15, fontFamily: 'Poppins', fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 9.5, fontFamily: 'Poppins', color: Colors.grey), maxLines: 1),
        ],
      ),
    );
  }

  Widget _stepper({
    required String label,
    required double value,
    required double step,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required VoidCallback onTapValue,
    bool isInt = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: Colors.grey)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.remove, size: 16),
                onPressed: value > min ? () {
                  HapticFeedback.selectionClick();
                  final next = (value - step).clamp(min, max);
                  onChanged((next * 100).round() / 100.0);
                } : null,
              ),
              InkWell(
                onTap: onTapValue,
                child: Text(
                  isInt ? '${value.toInt()}°' : value.toStringAsFixed(2),
                  style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add, size: 16),
                onPressed: value < max ? () {
                  HapticFeedback.selectionClick();
                  final next = (value + step).clamp(min, max);
                  onChanged((next * 100).round() / 100.0);
                } : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDirectInputDialog({
    required String title,
    required double initialValue,
    required double min,
    required double max,
    required bool isInt,
    required ValueChanged<double> onConfirmed,
  }) {
    final controller = TextEditingController(
      text: isInt ? initialValue.toInt().toString() : initialValue.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            autofocus: true,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              suffixText: isInt ? '°' : 'D',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter a value';
              final parsed = isInt ? OptiNumberParser.tryParseInt(v)?.toDouble() : OptiNumberParser.tryParseDouble(v);
              if (parsed == null) return 'Invalid number';
              if (parsed < min || parsed > max) return 'Range: $min to $max';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                final val = isInt
                    ? (OptiNumberParser.tryParseInt(controller.text) ?? min.toInt()).toDouble()
                    : (OptiNumberParser.tryParseDouble(controller.text) ?? min);
                onConfirmed(val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }
}
