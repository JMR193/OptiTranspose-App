import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/accommodation_result.dart';

class AccommodationScreen extends StatefulWidget {
  const AccommodationScreen({super.key});

  @override
  State<AccommodationScreen> createState() => _AccommodationScreenState();
}

class _AccommodationScreenState extends State<AccommodationScreen> {
  int _age = 45;
  double _workingDistanceCm = 40.0;
  double? _measuredAmp;
  bool _useMeasuredAmp = false;

  late AccommodationResult _result;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  void _recompute() {
    _result = AccommodationResult.calculate(
      age: _age,
      workingDistanceCm: _workingDistanceCm,
      measuredAmp: _useMeasuredAmp ? _measuredAmp : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Accommodation & Near Add',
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
                  Text('🔍', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hofstetter's Law & Reading Add Calculator",
                          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Calculates age-matched accommodative amplitude and prescribing additions using the standard half-amplitude-in-reserve comfort rule.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Poppins', color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Age & Distance Inputs Card
            _buildInputsCard(isDark),
            const SizedBox(height: 16),

            // Hofstetter Amplitude Curves Card
            _buildHofstetterSummaryCard(isDark),
            const SizedBox(height: 16),

            // Near Reading Add Card
            _buildNearAddCard(isDark),
            const SizedBox(height: 16),

            // Clinical Rules Card
            _buildClinicalRulesCard(isDark),
            const SizedBox(height: 40),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Patient Age:',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$_age years old',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
            Slider(
              value: _age.toDouble(),
              min: 10,
              max: 75,
              divisions: 65,
              label: '$_age yrs',
              onChanged: (val) {
                setState(() {
                  _age = val.round();
                  _recompute();
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Working Distance:',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_workingDistanceCm.round()} cm (${_result.accommodativeDemand.toStringAsFixed(2)} D)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [33.0, 40.0, 50.0, 66.0].map((dist) {
                final isSelected = (_workingDistanceCm - dist).abs() < 1;
                return ChoiceChip(
                  label: Text('${dist.round()} cm', style: const TextStyle(fontFamily: 'Poppins', fontSize: 11)),
                  selected: isSelected,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _workingDistanceCm = dist;
                      _recompute();
                    });
                  },
                );
              }).toList(),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Measured Amp (Push-Up):',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Switch(
                  value: _useMeasuredAmp,
                  onChanged: (val) {
                    setState(() {
                      _useMeasuredAmp = val;
                      _measuredAmp ??= _result.hofstetterExpected;
                      _recompute();
                    });
                  },
                ),
              ],
            ),
            if (_useMeasuredAmp) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Amp: ${(_measuredAmp ?? _result.hofstetterExpected).toStringAsFixed(2)} D',
                    style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.primary, fontSize: 13),
                  ),
                  Text(
                    _measuredAmp != null && _measuredAmp! < _result.hofstetterMin
                        ? '⚠️ Accommodative Insufficiency'
                        : '✓ Normal Reserve',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _measuredAmp != null && _measuredAmp! < _result.hofstetterMin ? AppColors.error : AppColors.success,
                    ),
                  ),
                ],
              ),
              Slider(
                value: (_measuredAmp ?? _result.hofstetterExpected).clamp(0.0, 18.0),
                min: 0.0,
                max: 18.0,
                divisions: 72,
                label: '${(_measuredAmp ?? _result.hofstetterExpected).toStringAsFixed(2)} D',
                onChanged: (v) {
                  setState(() {
                    _measuredAmp = v;
                    _recompute();
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHofstetterSummaryCard(bool isDark) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Hofstetter Expected Amplitude",
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (_result.isPresbyopic)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'PRESBYOPIC',
                      style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _ampPill('Minimum Line', '${_result.hofstetterMin.toStringAsFixed(2)} D', AppColors.error),
                _ampPill('Average Expected', '${_result.hofstetterExpected.toStringAsFixed(2)} D', AppColors.primary),
                _ampPill('Maximum Line', '${_result.hofstetterMax.toStringAsFixed(2)} D', AppColors.success),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Unassisted Near Point: ${_result.nearPointCm.toStringAsFixed(1)} cm from cornea.',
              style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ampPill(String title, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 9, fontFamily: 'Poppins', color: color, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontFamily: 'Poppins', fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNearAddCard(bool isDark) {
    final add = _result.recommendedAdd;
    final isNone = add <= 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Prescribed Reading Addition (Add)',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isNone ? AppColors.success.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isNone ? AppColors.success : AppColors.primary),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isNone ? 'No Add Required' : '+${add.toStringAsFixed(2)} D Add',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: isNone ? AppColors.success : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isNone
                          ? 'Patient maintains >= 50% accommodative reserve'
                          : 'Keeps half amplitude (${(_result.hofstetterExpected / 2).toStringAsFixed(2)} D) in reserve',
                        style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: Colors.grey),
                      ),
                    ],
                  ),
                  Icon(
                    isNone ? Icons.check_circle_outline : Icons.menu_book_rounded,
                    color: isNone ? AppColors.success : AppColors.primary,
                    size: 28,
                  ),
                ],
              ),
            ),
            if (!isNone) ...[
              const SizedBox(height: 12),
              Text(
                'Clear Vision Range with Add: ${_result.clearVisionNearCm.toStringAsFixed(0)} cm to ${_result.clearVisionFarCm.toStringAsFixed(0)} cm.',
                style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClinicalRulesCard(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ophthalmic Principles (Hofstetter & Sheard)',
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
            ),
            SizedBox(height: 10),
            Text(
              '1. Hofstetter Formulas (1950):\n'
              '   • Minimum = 15 − (0.25 × Age)\n'
              '   • Expected = 18.5 − (0.30 × Age)\n'
              '   • Maximum = 25 − (0.40 × Age)\n\n'
              '2. Accommodative Insufficiency:\n'
              '   Clinically diagnosed when measured amplitude falls below Hofstetter\'s minimum line for their age.\n\n'
              '3. Half-Amplitude in Reserve Rule:\n'
              '   Sustained reading at >50% of maximum accommodative effort causes severe asthenopia and headaches. Near Add = Demand − (Amp / 2).',
              style: TextStyle(fontSize: 12, fontFamily: 'Poppins', height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
