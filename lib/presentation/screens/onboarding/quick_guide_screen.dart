import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';
import '../../widgets/optical_cross_painter.dart';

class QuickGuideScreen extends StatefulWidget {
  const QuickGuideScreen({super.key});

  @override
  State<QuickGuideScreen> createState() => _QuickGuideScreenState();
}

class _QuickGuideScreenState extends State<QuickGuideScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_GuideCardData> _pages = [
    _GuideCardData(
      stepNumber: '1',
      title: 'The Optical Cross Decoded',
      subtitle: 'Understand Transposition Visually',
      icon: Icons.grid_4x4_rounded,
      prescription: const Prescription(sphere: 2.00, cylinder: -1.50, axis: 90),
      rules: [
        _RuleItem(icon: Icons.exposure_plus_1, title: 'Step 1: Calculate New Sphere', desc: 'Add Sphere and Cylinder algebraically: +2.00 + (-1.50) = +0.50 D'),
        _RuleItem(icon: Icons.swap_horiz, title: 'Step 2: Flip Cylinder Sign', desc: 'Invert cylinder sign (-1.50 becomes +1.50 D). Magnitude stays identical.'),
        _RuleItem(icon: Icons.rotate_right, title: 'Step 3: Rotate Axis by 90°', desc: 'Axis ≤ 90° ➔ add 90°. Axis > 90° ➔ subtract 90° (90° ➔ 180°).'),
      ],
      optiBotTip: 'The optical cross shows powers in the two principal meridians at right angles (90°) to each other!',
    ),
    _GuideCardData(
      stepNumber: '2',
      title: 'Spherical Equivalent (SE)',
      subtitle: 'The Best Compromise Spherical Lens',
      icon: Icons.lens_blur_rounded,
      prescription: const Prescription(sphere: -3.00, cylinder: -2.00, axis: 180),
      rules: [
        _RuleItem(icon: Icons.pie_chart_outline, title: 'Half the Cylinder', desc: 'Take half of the cylinder power: -2.00 / 2 = -1.00 D.'),
        _RuleItem(icon: Icons.add_circle_outline, title: 'Combine with Sphere', desc: 'Add half-cylinder to original sphere: -3.00 + (-1.00) = -4.00 DS.'),
        _RuleItem(icon: Icons.medical_services_outlined, title: 'Circle of Least Confusion', desc: 'Places the circle of least confusion directly onto the retina.'),
      ],
      optiBotTip: 'Used when fitting spherical soft contact lenses, sports goggles, or for quick clinical compromises!',
    ),
    _GuideCardData(
      stepNumber: '3',
      title: 'Toric Transposition & Surfacing',
      subtitle: 'How Lenses are Surfaced in the Lab',
      icon: Icons.engineering_outlined,
      prescription: const Prescription(sphere: 3.00, cylinder: -1.00, axis: 90),
      rules: [
        _RuleItem(icon: Icons.design_services_outlined, title: 'Front Base Curve (F₁)', desc: 'Standard ophthalmic meniscus base curve chosen is +6.00 DS.'),
        _RuleItem(icon: Icons.architecture, title: 'Ocular Base Curve (F₂ BC)', desc: 'F₂ BC = Sphere − F₁: +3.00 − (+6.00) = −3.00 D at 90°.'),
        _RuleItem(icon: Icons.tune, title: 'Ocular Cross Curve (F₂ CC)', desc: 'F₂ CC = Ocular BC + Cyl: −3.00 + (−1.00) = −4.00 D at 180°.'),
      ],
      optiBotTip: 'Laboratories surface toric curves on the concave back surface using minus-cylinder notation!',
    ),
    _GuideCardData(
      stepNumber: '4',
      title: 'Vertex Distance Compensation',
      subtitle: 'Glasses vs Contact Lenses',
      icon: Icons.straighten_rounded,
      prescription: const Prescription(sphere: -8.00, cylinder: 0.0, axis: 180),
      rules: [
        _RuleItem(icon: Icons.visibility_outlined, title: 'High Power Rule (≥ ±4.00 D)', desc: 'Moving minus closer to the eye increases effective minus power.'),
        _RuleItem(icon: Icons.calculate_outlined, title: 'The Vertex Formula', desc: 'Fc = Fs / (1 - d × Fs). (d in meters, e.g. 12mm = 0.012m).'),
        _RuleItem(icon: Icons.check_circle_outline, title: 'Clinical Example', desc: '-8.00 D in glasses requires only -7.25 D in contact lenses!'),
      ],
      optiBotTip: 'Always adjust for vertex distance on powers over 4.00 D to prevent eye strain and headache!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'OptiTranspose Quick Guide',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Skip', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  final data = _pages[index];
                  return _buildGuideCard(data);
                },
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideCard(_GuideCardData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Card(
        color: AppColors.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.25)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Text(
                      'STEP ${data.stepNumber}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentLight,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(data.icon, color: AppColors.primaryLight, size: 28),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                data.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Colors.white,
                ),
              ),
              Text(
                data.subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 16),
              // Interactive Optical Cross preview
              Container(
                height: 170,
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Center(
                  child: OpticalCrossWidget(
                    prescription: data.prescription,
                    size: 150,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Bullet Rules
              ...data.rules.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(r.icon, size: 18, color: AppColors.primaryLight),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              Text(
                                r.desc,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              // OptiBot Tip Speech Bubble
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Text('🤖', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        data.optiBotTip,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Pagination Indicator Dots
          Row(
            children: List.generate(
              _pages.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 6),
                width: _currentPage == index ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index ? AppColors.accent : Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const Spacer(),
          // Action button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.black87,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (_currentPage < _pages.length - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                context.go('/home');
              }
            },
            icon: Icon(_currentPage == _pages.length - 1 ? Icons.check : Icons.arrow_forward),
            label: Text(
              _currentPage == _pages.length - 1 ? 'Start Practice' : 'Next Step',
              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideCardData {
  final String stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final Prescription prescription;
  final List<_RuleItem> rules;
  final String optiBotTip;

  _GuideCardData({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.prescription,
    required this.rules,
    required this.optiBotTip,
  });
}

class _RuleItem {
  final IconData icon;
  final String title;
  final String desc;

  _RuleItem({
    required this.icon,
    required this.title,
    required this.desc,
  });
}
