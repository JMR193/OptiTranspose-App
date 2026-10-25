import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/visual_acuity.dart';

class VisualAcuityScreen extends StatefulWidget {
  const VisualAcuityScreen({super.key});

  @override
  State<VisualAcuityScreen> createState() => _VisualAcuityScreenState();
}

class _VisualAcuityScreenState extends State<VisualAcuityScreen> {
  VisualAcuity _acuity = VisualAcuity.fromDecimal(1.0);
  final TextEditingController _inputController = TextEditingController(text: '1.0');
  int _selectedInputMode = 0; // 0: Decimal, 1: logMAR, 2: ETDRS Letters, 3: Snellen Ft Denom

  static const _inputModes = ['Decimal', 'logMAR', 'ETDRS Letters', '20/X Denom'];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _updateFromPreset(VisualAcuity va) {
    HapticFeedback.selectionClick();
    setState(() {
      _acuity = va;
      _syncController();
    });
  }

  void _syncController() {
    switch (_selectedInputMode) {
      case 0:
        _inputController.text = _acuity.decimal.toStringAsFixed(2);
        break;
      case 1:
        _inputController.text = _acuity.logMar.toStringAsFixed(2);
        break;
      case 2:
        _inputController.text = _acuity.etdrsLetters.toString();
        break;
      case 3:
        final parts = _acuity.snellenFt.split('/');
        _inputController.text = parts.length > 1 ? parts[1].replaceAll(RegExp(r'[^0-9]'), '') : '20';
        break;
    }
  }

  void _onManualInput(String val) {
    final parsed = OptiNumberParser.tryParseDouble(val);
    if (parsed == null) return;

    setState(() {
      switch (_selectedInputMode) {
        case 0:
          _acuity = VisualAcuity.fromDecimal(parsed);
          break;
        case 1:
          _acuity = VisualAcuity.fromLogMar(parsed);
          break;
        case 2:
          _acuity = VisualAcuity.fromEtdrs(parsed.round());
          break;
        case 3:
          _acuity = VisualAcuity.fromSnellenFtDenominator(parsed.round());
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Visual Acuity Converter',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info Card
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
                          'Multi-Scale Acuity Calibration',
                          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Instantly convert across Snellen (US/UK), Decimal, logMAR, and ETDRS letters, including standardized low-vision equivalents.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Preset Row
            _buildPresetChips(isDark),
            const SizedBox(height: 16),

            // Main Active Conversion Display Card
            _buildMasterAcuityCard(isDark),
            const SizedBox(height: 16),

            // Manual Input & Slider Card
            _buildInteractiveControlCard(isDark),
            const SizedBox(height: 16),

            // Clinical Standards & Legal Thresholds
            _buildClinicalThresholdCard(isDark),
            const SizedBox(height: 16),

            // Mathematical Formulas & Academic Citations
            _buildFormulasCard(isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChips(bool isDark) {
    final presets = [
      ('20/20 (Normal)', VisualAcuity.fromDecimal(1.0)),
      ('20/40 (Driver)', VisualAcuity.fromDecimal(0.5)),
      ('20/200 (Legal Blind)', VisualAcuity.fromDecimal(0.1)),
      ('Count Fingers', VisualAcuity.cf()),
      ('Hand Motion', VisualAcuity.hm()),
      ('Light Perception', VisualAcuity.lp()),
      ('No Light Perception', VisualAcuity.nlp()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Clinical Benchmarks:',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: presets.map((preset) {
              final isSelected = _acuity.snellenFt == preset.$2.snellenFt;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(preset.$1, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11)),
                  selected: isSelected,
                  onSelected: (_) => _updateFromPreset(preset.$2),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMasterAcuityCard(bool isDark) {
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
                : [AppColors.primary.withValues(alpha: 0.08), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _acuityMetricPill('Snellen (US 20ft)', _acuity.snellenFt, AppColors.primary),
                _acuityMetricPill('Snellen (Metric 6m)', _acuity.snellenM, AppColors.accent),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _acuityMetricPill('Decimal Acuity', _acuity.decimal.toStringAsFixed(2), AppColors.success),
                _acuityMetricPill('logMAR', _acuity.logMar.toStringAsFixed(2), AppColors.warning),
                _acuityMetricPill('ETDRS Letters', '${_acuity.etdrsLetters}', AppColors.levelBadge),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _acuityMetricPill(String title, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, fontFamily: 'Poppins', color: color, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontFamily: 'Poppins', fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveControlCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Input Acuity Value',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            const SizedBox(height: 10),
            SegmentedButton<int>(
              segments: List.generate(_inputModes.length, (idx) {
                return ButtonSegment<int>(
                  value: idx,
                  label: Text(_inputModes[idx], style: const TextStyle(fontSize: 11, fontFamily: 'Poppins')),
                );
              }),
              selected: {_selectedInputMode},
              onSelectionChanged: (set) {
                setState(() {
                  _selectedInputMode = set.first;
                  _syncController();
                });
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: InputDecoration(
                      filled: true,
                      labelText: 'Enter ${_inputModes[_selectedInputMode]}',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check_circle, color: AppColors.primary),
                        onPressed: () => _onManualInput(_inputController.text),
                      ),
                    ),
                    onSubmitted: _onManualInput,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Visual Acuity Slider (logMAR scale):',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
            ),
            Slider(
              value: _acuity.logMar.clamp(-0.30, 2.0),
              min: -0.30, // 20/10
              max: 2.00,  // Counting fingers
              divisions: 23,
              label: '${_acuity.logMar.toStringAsFixed(2)} logMAR (${_acuity.snellenFt})',
              onChanged: (val) {
                setState(() {
                  _acuity = VisualAcuity.fromLogMar(val);
                  _syncController();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClinicalThresholdCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Legal & Clinical Status',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            const SizedBox(height: 12),
            _statusRow(
              label: 'Driver Licensing Standard (20/40 or better)',
              isSatisfied: _acuity.meetsDrivingStandard,
              satisfiedText: 'ELIGIBLE (Meets minimum standard)',
              unsatisfiedText: 'RESTRICTED (Below standard)',
            ),
            const SizedBox(height: 8),
            _statusRow(
              label: 'Statutory Legal Blindness (20/200 or worse)',
              isSatisfied: !_acuity.isLegalBlindness,
              satisfiedText: 'Sighted Vision (Better than 20/200)',
              unsatisfiedText: 'LEGAL BLINDNESS CRITERIA MET',
              isErrorOnFalse: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow({
    required String label,
    required bool isSatisfied,
    required String satisfiedText,
    required String unsatisfiedText,
    bool isErrorOnFalse = false,
  }) {
    final color = isSatisfied ? AppColors.success : (isErrorOnFalse ? AppColors.error : AppColors.warning);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(isSatisfied ? Icons.check_circle : Icons.warning_rounded, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: Colors.grey)),
                Text(
                  isSatisfied ? satisfiedText : unsatisfiedText,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'Poppins', color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulasCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Optical Formulas & Literature Citations',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            SizedBox(height: 10),
            Text(
              '1. logMAR = −log₁₀(Decimal Acuity)\n'
              '2. Decimal Acuity = Test Distance ÷ Optotype Size\n'
              '3. ETDRS Letter Score = 85 − (50 × logMAR)  [1 line = 5 letters = 0.1 logMAR]\n'
              '4. Low Vision Conventions:\n'
              '   • Counting Fingers (CF): 1.98 logMAR (Schulze-Bonsel et al. 2006)\n'
              '   • Hand Motion (HM): 2.28 logMAR\n'
              '   • Light Perception (LP): 2.70 logMAR (Moussa et al. 2021)\n'
              '   • No Light Perception (NLP): 3.00 logMAR (statistical convention)',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
