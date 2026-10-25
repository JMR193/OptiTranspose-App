import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/aca_ratio_result.dart';

class BinocularAcaScreen extends StatefulWidget {
  const BinocularAcaScreen({super.key});

  @override
  State<BinocularAcaScreen> createState() => _BinocularAcaScreenState();
}

class _BinocularAcaScreenState extends State<BinocularAcaScreen> {
  double _ipdMm = 64.0;
  double _distPhoria = 0.0; // + = Eso, - = Exo
  double _nearPhoria = -4.0; // e.g. 4Δ exophoria at near
  final double _nearDistMeters = 0.40;

  bool _includeGradient = false;
  double _gradientLensPower = 1.0; // +1.00 D
  double _gradientPhoria = -1.0;

  late AcaRatioResult _result;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    _result = AcaRatioResult.calculate(
      ipdMm: _ipdMm,
      distancePhoriaDelta: _distPhoria,
      nearPhoriaDelta: _nearPhoria,
      nearDistanceMeters: _nearDistMeters,
      gradientLensPower: _includeGradient ? _gradientLensPower : null,
      phoriaWithGradientLens: _includeGradient ? _gradientPhoria : null,
    );
  }

  String _formatPhoria(double val) {
    if (val.abs() < 0.1) return 'Ortho (0Δ)';
    final mag = val.abs().toStringAsFixed(1);
    return val > 0 ? '$magΔ Esophoria (Eso)' : '$magΔ Exophoria (Exo)';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AC/A Ratio & Binocularity',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Header Card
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
                  Text('⚖️', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accommodative Convergence / Accommodation Ratio',
                          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Evaluates the amount of convergence (in prism diopters) induced per 1.00 D of accommodation using both the Heterophoria and Gradient methods.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Diagnostic Result Banner
            _buildResultCard(isDark),
            const SizedBox(height: 16),

            // Clinical Inputs Card
            _buildInputsCard(isDark),
            const SizedBox(height: 16),

            // Gradient Method Extension Card
            _buildGradientCard(isDark),
            const SizedBox(height: 16),

            // Educational & Sourced Reference Card
            _buildEducationalCard(isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(bool isDark) {
    final Color catColor;
    final String catLabel;

    switch (_result.category) {
      case AcaCategory.high:
        catColor = AppColors.error;
        catLabel = 'HIGH AC/A (> 5.0 Δ/D)';
        break;
      case AcaCategory.low:
        catColor = AppColors.warning;
        catLabel = 'LOW AC/A (< 3.0 Δ/D)';
        break;
      case AcaCategory.normal:
        catColor = AppColors.success;
        catLabel = 'NORMAL AC/A (3.0 – 5.0 Δ/D)';
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E2638), const Color(0xFF141926)]
                : [catColor.withValues(alpha: 0.08), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: catColor),
                  ),
                  child: Text(
                    catLabel,
                    style: TextStyle(color: catColor, fontWeight: FontWeight.bold, fontSize: 11, fontFamily: 'Poppins'),
                  ),
                ),
                Text(
                  '${_result.calculatedHeterophoriaRatio.toStringAsFixed(1)}:1 Δ/D',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: catColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Diagnostic Assessment:',
              style: TextStyle(fontSize: 11, fontFamily: 'Poppins', color: Colors.grey.shade400),
            ),
            const SizedBox(height: 2),
            Text(
              _result.diagnosticSyndrome,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
            ),
            if (_result.gradientRatio != null) ...[
              const SizedBox(height: 8),
              Text(
                'Gradient Method Result: ${_result.gradientRatio!.toStringAsFixed(1)}:1 Δ/D (Pure Accommodative Convergence)',
                style: const TextStyle(fontSize: 12, fontFamily: 'Poppins', color: AppColors.accent),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputsCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Heterophoria Parameters',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),

            // IPD
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Interpupillary Distance (IPD):', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                Text('${_ipdMm.round()} mm (${(_ipdMm / 10).toStringAsFixed(1)} cm)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', color: AppColors.primary)),
              ],
            ),
            Slider(
              value: _ipdMm,
              min: 50,
              max: 75,
              divisions: 25,
              label: '${_ipdMm.round()} mm',
              onChanged: (v) => setState(() {
                _ipdMm = v;
                _recompute();
              }),
            ),
            const SizedBox(height: 10),

            // Distance Phoria
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Distance Phoria (6m):', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                Text(_formatPhoria(_distPhoria),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', color: AppColors.accent)),
              ],
            ),
            Slider(
              value: _distPhoria,
              min: -15, // 15 Exo
              max: 15,  // 15 Eso
              divisions: 60,
              label: _formatPhoria(_distPhoria),
              onChanged: (v) => setState(() {
                _distPhoria = (v * 2).round() / 2.0;
                _recompute();
              }),
            ),
            const SizedBox(height: 10),

            // Near Phoria
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Near Phoria (40cm):', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                Text(_formatPhoria(_nearPhoria),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', color: AppColors.levelBadge)),
              ],
            ),
            Slider(
              value: _nearPhoria,
              min: -20, // 20 Exo
              max: 20,  // 20 Eso
              divisions: 80,
              label: _formatPhoria(_nearPhoria),
              onChanged: (v) => setState(() {
                _nearPhoria = (v * 2).round() / 2.0;
                _recompute();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gradient Method (Optional)',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Switch(
                  value: _includeGradient,
                  onChanged: (val) => setState(() {
                    _includeGradient = val;
                    _recompute();
                  }),
                ),
              ],
            ),
            if (_includeGradient) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Gradient Lens Power:'),
                  Text('${_gradientLensPower >= 0 ? "+" : ""}${_gradientLensPower.toStringAsFixed(2)} D',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
                ],
              ),
              Wrap(
                spacing: 8,
                children: <double>[-1.00, 1.00, 2.00].map((double p) {
                  return ChoiceChip(
                    label: Text('${p >= 0 ? "+" : ""}${p.toStringAsFixed(2)} D'),
                    selected: (_gradientLensPower - p).abs() < 0.01,
                    onSelected: (_) => setState(() {
                      _gradientLensPower = p;
                      _recompute();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Phoria through Lens:'),
                  Text(_formatPhoria(_gradientPhoria),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
                ],
              ),
              Slider(
                value: _gradientPhoria,
                min: -15,
                max: 15,
                divisions: 60,
                label: _formatPhoria(_gradientPhoria),
                onChanged: (v) => setState(() {
                  _gradientPhoria = (v * 2).round() / 2.0;
                  _recompute();
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEducationalCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Clinical Wisdom (Scheiman & Wick)',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            SizedBox(height: 10),
            Text(
              '• Heterophoria Method: AC/A = IPD(cm) + (Near Phoria − Dist Phoria) ÷ 2.50\n'
              '• Sign Convention: Esophoria is positive (+), Exophoria is negative (−).\n'
              '• Why Calculated > Gradient: Moving the target to near stimulates proximal convergence in addition to accommodative convergence. The gradient method tests at a fixed distance, isolating pure accommodative convergence.',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
