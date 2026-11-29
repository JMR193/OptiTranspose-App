import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/database/app_database.dart';
import '../../providers/settings_provider.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  final _nameController = TextEditingController();
  int _selectedBand = 1;
  String _selectedPersonality = 'friendly';
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  int _step = 0; // 0=brand, 1=name, 2=level, 3=personality

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: _buildStep(),
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _brandStep();
      case 1:
        return _nameStep();
      case 2:
        return _levelStep();
      case 3:
        return _personalityStep();
      default:
        return _brandStep();
    }
  }

  Widget _brandStep() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.remove_red_eye_outlined, size: 96, color: Colors.white),
          const SizedBox(height: 24),
          const Text(
            'OptiTranspose',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your AI Optometry Teacher',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.85),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '100% Offline · No Internet Required',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.65),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 60),
          _featureRow(Icons.smart_toy_outlined, 'OptiBot AI Teacher — teaches, tests, guides'),
          const SizedBox(height: 16),
          _featureRow(Icons.repeat, 'SM-2 Spaced Repetition — never forget'),
          const SizedBox(height: 16),
          _featureRow(Icons.quiz_outlined, '7 Quiz Modes — from MCQ to clinical cases'),
          const SizedBox(height: 16),
          _featureRow(Icons.local_fire_department, 'Streaks & Gamification — stay motivated'),
          const SizedBox(height: 60),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
            onPressed: () {
              _fadeController.reverse().then((_) {
                setState(() => _step = 1);
                _fadeController.forward();
              });
            },
            child: const Text('Get Started →'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => context.push('/quickguide'),
            icon: const Icon(Icons.menu_book_outlined, color: AppColors.accentLight, size: 20),
            label: const Text(
              'View 1st Quick Guide (Optical Cross Decoded)',
              style: TextStyle(
                color: AppColors.accentLight,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Dedicated to Datta ❤️',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.65),
              fontFamily: 'Poppins',
              fontStyle: FontStyle.italic,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '⚕️ For educational and training purposes only. Not for direct clinical diagnostic or surgical use.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              color: Colors.white.withValues(alpha: 0.6),
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _nameStep() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('👋 Hi there!',
              style: TextStyle(fontSize: 28, color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text("I'm OptiBot, your personal AI teacher.\nWhat should I call you?",
              style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.85), fontFamily: 'Poppins')),
          const SizedBox(height: 40),
          TextField(
            controller: _nameController,
            style: const TextStyle(fontSize: 18, fontFamily: 'Poppins'),
            decoration: InputDecoration(
              hintText: 'Enter your name...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _nextStep(),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
            onPressed: _nextStep,
            child: const Text('Continue →'),
          ),
        ],
      ),
    );
  }

  Widget _levelStep() {
    final levels = [
      {'band': 1, 'title': 'Complete Beginner', 'desc': 'New to transposition', 'emoji': '🌱'},
      {'band': 2, 'title': 'Basic', 'desc': 'Know the 3 steps but need practice', 'emoji': '📚'},
      {'band': 3, 'title': 'Intermediate', 'desc': 'Comfortable with simple transposition', 'emoji': '⚡'},
      {'band': 4, 'title': 'Advanced', 'desc': 'Practicing toric and oblique types', 'emoji': '🔬'},
      {'band': 5, 'title': 'Expert', 'desc': 'Preparing for clinical exams', 'emoji': '🏆'},
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text('Great, ${_nameController.text.trim().isEmpty ? "there" : _nameController.text.trim()}! 🎓',
              style: const TextStyle(fontSize: 26, color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("What's your current level?",
              style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.85), fontFamily: 'Poppins')),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: levels.length,
              itemBuilder: (ctx, i) {
                final l = levels[i];
                final band = l['band'] as int;
                final selected = _selectedBand == band;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBand = band),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2),
                    ),
                    child: Row(children: [
                      Text(l['emoji'] as String, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 16),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l['title'] as String,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: selected ? AppColors.primary : Colors.white,
                              fontSize: 16,
                            )),
                        Text(l['desc'] as String,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: selected ? AppColors.primaryDark : Colors.white70,
                              fontSize: 13,
                            )),
                      ]),
                    ]),
                  ),
                );
              },
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
            onPressed: _nextStep,
            child: const Text('Continue →'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _personalityStep() {
    final options = [
      {'key': 'friendly', 'emoji': '😊', 'title': 'Friendly & Encouraging', 'desc': 'Warm, casual, lots of praise'},
      {'key': 'formal', 'emoji': '🎓', 'title': 'Professional & Clear', 'desc': 'Clinical tone, precise explanations'},
      {'key': 'strict', 'emoji': '💪', 'title': 'Strict & Challenging', 'desc': 'High standards, minimal hints'},
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text('How should OptiBot teach you?',
              style: TextStyle(fontSize: 24, color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('You can change this anytime in Settings.',
              style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7), fontFamily: 'Poppins')),
          const SizedBox(height: 32),
          ...options.map((o) {
            final selected = _selectedPersonality == o['key'];
            return GestureDetector(
              onTap: () => setState(() => _selectedPersonality = o['key']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Text(o['emoji']!, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(o['title']!,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            color: selected ? AppColors.primary : Colors.white,
                            fontSize: 16,
                          )),
                      Text(o['desc']!,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: selected ? AppColors.primaryDark : Colors.white70,
                            fontSize: 13,
                          )),
                    ]),
                  ),
                  if (selected) const Icon(Icons.check_circle, color: AppColors.primary),
                ]),
              ),
            );
          }),
          const Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
            onPressed: _finishOnboarding,
            child: const Text('Start Learning! 🚀'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Row(children: [
      Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Text(text,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14, fontFamily: 'Poppins')),
      ),
    ]);
  }

  void _nextStep() {
    _fadeController.reverse().then((_) {
      setState(() => _step++);
      _fadeController.forward();
    });
  }

  void _finishOnboarding() {
    final name = _nameController.text.trim().isEmpty ? 'Optometry Student' : _nameController.text.trim();
    ref.read(appDatabaseProvider).upsertStudent({
      'id': 'current_student',
      'name': name,
      'difficultyBand': _selectedBand,
      'personality': _selectedPersonality,
      'createdAt': DateTime.now().toIso8601String(),
    });
    ref.read(settingsProvider.notifier).setPersonality(_selectedPersonality);
    context.go('/home');
  }
}
