import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../widgets/interactive_optical_cross.dart';

class CaseDetailScreen extends StatefulWidget {
  final String caseId;
  const CaseDetailScreen({super.key, required this.caseId});

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  Map<String, dynamic>? _caseData;
  bool _isLoading = true;
  bool _showAnswer = false;

  final _userSphereCtrl = TextEditingController();
  final _userCylCtrl = TextEditingController();
  final _userAxisCtrl = TextEditingController();
  bool? _isUserCorrect;

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  @override
  void dispose() {
    _userSphereCtrl.dispose();
    _userCylCtrl.dispose();
    _userAxisCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCase() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/knowledge/clinical_cases.json');
      final cases = jsonDecode(jsonStr) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _caseData = cases.firstWhere((c) => c['id'] == widget.caseId, orElse: () => null);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_caseData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Case not found.')),
      );
    }

    final c = _caseData!;
    final answerRxData = c['answerRx'];
    final answerRx = Prescription(
      sphere: (answerRxData['sphere'] as num).toDouble(),
      cylinder: (answerRxData['cylinder'] as num).toDouble(),
      axis: answerRxData['axis'] as int,
    );

    final isScalar = (answerRx.cylinder == 0.0 && answerRx.axis == 0);

    return Scaffold(
      appBar: AppBar(
        title: Text('Case ${c['id']}', style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${c['emoji']} ${c['title']}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
            ),
            const SizedBox(height: 16),
            Card(
              color: isDark ? AppColors.cardDark : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  c['scenario'],
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Clinical Question:',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              c['question'],
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
            ),
            const SizedBox(height: 24),

            // Interactive student attempt box
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isScalar ? 'Your Calculated Solution (Scalar D or Δ):' : 'Your Transposed Solution (Spherocylinder):',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    if (isScalar)
                      TextField(
                        controller: _userSphereCtrl,
                        keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Enter Power or Prism (e.g. -7.75 or 1.50)',
                          hintText: 'e.g. ${answerRx.sphere.toStringAsFixed(2)}',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          isDense: true,
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _userSphereCtrl,
                              keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                              decoration: const InputDecoration(labelText: 'Sphere (D)', isDense: true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _userCylCtrl,
                              keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                              decoration: const InputDecoration(labelText: 'Cyl (D)', isDense: true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _userAxisCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Axis (°)', isDense: true),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
                      onPressed: () {
                        if (isScalar) {
                          final s = double.tryParse(_userSphereCtrl.text.trim());
                          if (s != null) {
                            final ok = (s - answerRx.sphere).abs() < 0.20;
                            setState(() {
                              _isUserCorrect = ok;
                              _showAnswer = true;
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a valid numerical value.')),
                            );
                          }
                        } else {
                          final s = double.tryParse(_userSphereCtrl.text.trim());
                          final cl = double.tryParse(_userCylCtrl.text.trim());
                          final a = int.tryParse(_userAxisCtrl.text.trim());
                          if (s != null && cl != null && a != null) {
                            final normA = (a % 180 == 0) ? 180 : (a % 180);
                            final normTargetA = (answerRx.axis % 180 == 0) ? 180 : (answerRx.axis % 180);
                            final axisDiff = (normA - normTargetA).abs();
                            final isAxisOk = axisDiff <= 2 || axisDiff >= 178;
                            final ok = (s - answerRx.sphere).abs() < 0.15 &&
                                (cl - answerRx.cylinder).abs() < 0.15 &&
                                isAxisOk;
                            setState(() {
                              _isUserCorrect = ok;
                              _showAnswer = true;
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter valid numerical values for sphere, cylinder, and axis.')),
                            );
                          }
                        }
                      },
                      child: const Text('Check My Answer'),
                    ),
                    if (_isUserCorrect != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _isUserCorrect! ? '🎉 Correct diagnosis and transposition!' : '🤔 Not quite correct. See the full optical solution below.',
                        style: TextStyle(
                          color: _isUserCorrect! ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (!_showAnswer)
              OutlinedButton.icon(
                onPressed: () => setState(() => _showAnswer = true),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Reveal Solution Without Attempting'),
              )
            else ...[
              Card(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.success),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Text(
                        isScalar ? 'Target Solution:' : 'Target Prescription:',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.success),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isScalar
                            ? (answerRx.sphere >= 0 ? '+${answerRx.sphere.toStringAsFixed(2)} D / Δ' : '${answerRx.sphere.toStringAsFixed(2)} D / Δ')
                            : answerRx.formatted,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!isScalar) ...[
                Card(
                  elevation: 0,
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.tune_rounded, size: 18, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text(
                              'Optical Cross Verification',
                              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InteractiveOpticalCross(
                          original: answerRx,
                          transposed: answerRx.cylinder != 0 ? TranspositionCalculator.simple(answerRx).transposed : null,
                          height: 200,
                          enableRotation: true,
                          showControls: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Clinical Explanation:',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                c['explanation'],
                style: TextStyle(fontSize: 15, height: 1.5, color: Theme.of(context).colorScheme.onSurface),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
