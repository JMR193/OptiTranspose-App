import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../presentation/screens/onboarding/welcome_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/calculator/calculator_screen.dart';
import '../../presentation/screens/learn/learn_home_screen.dart';
import '../../presentation/screens/learn/lesson_screen.dart';
import '../../presentation/screens/quiz/quiz_mode_select_screen.dart';
import '../../presentation/screens/daily/daily_session_screen.dart';
import '../../presentation/screens/optibot/optibot_chat_screen.dart';
import '../../presentation/screens/progress/progress_screen.dart';
import '../../presentation/screens/onboarding/quick_guide_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/cases/case_list_screen.dart';
import '../../presentation/screens/cases/case_detail_screen.dart';
import '../../presentation/screens/tools/prentice_screen.dart';
import '../../presentation/screens/tools/ansi_checker_screen.dart';
import '../../presentation/screens/tools/visual_acuity_screen.dart';
import '../../presentation/screens/tools/accommodation_screen.dart';
import '../../presentation/screens/tools/binocular_aca_screen.dart';
import '../../presentation/screens/tools/cct_iop_screen.dart';
import '../../presentation/screens/tools/abbreviations_screen.dart';
import '../../presentation/screens/tools/keratometry_screen.dart';
import '../../presentation/screens/tools/optical_glossary_screen.dart';
import '../../presentation/screens/quiz/speed_challenge_screen.dart';
import '../../presentation/screens/widgets/widget_gallery_screen.dart';

/// Manually-defined provider — no code generation needed.
final appRouterProvider = Provider<GoRouter>((ref) {
  final hasCompletedOnboarding = Hive.isBoxOpen('student') &&
      Hive.box('student').containsKey('current_student');

  return GoRouter(
    initialLocation: hasCompletedOnboarding ? '/home' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/quickguide',
        builder: (context, state) => const QuickGuideScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeTab(),
          ),
          GoRoute(
            path: '/calculator',
            builder: (context, state) => const CalculatorScreen(),
          ),
          GoRoute(
            path: '/learn',
            builder: (context, state) => const LearnHomeScreen(),
          ),
          GoRoute(
            path: '/quiz',
            builder: (context, state) => const QuizModeSelectScreen(),
          ),
          GoRoute(
            path: '/progress',
            builder: (context, state) => const ProgressScreen(),
          ),
        ],
      ),
      // Standalone full-screen routes (no bottom navigation collision)
      GoRoute(
        path: '/learn/lesson/:topicId',
        builder: (context, state) => LessonScreen(
          topicId: state.pathParameters['topicId'] ?? 'simple',
        ),
      ),
      GoRoute(
        path: '/quiz/session',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return QuizSessionScreen(
            mode: extra?['mode'] ?? 'free',
            band: extra?['band'] ?? 1,
          );
        },
      ),
      GoRoute(
        path: '/quiz/result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return QuizResultScreen(
            correct: extra?['correct'] ?? 0,
            total: extra?['total'] ?? 0,
            xpEarned: extra?['xpEarned'] ?? 0,
          );
        },
      ),
      GoRoute(
        path: '/quiz/speed-challenge',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return SpeedChallengeScreen(
            initialLevel: extra?['level'] ?? 1,
          );
        },
      ),
      GoRoute(
        path: '/daily',
        builder: (context, state) => const DailySessionScreen(),
      ),
      GoRoute(
        path: '/optibot',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return OptiBotChatScreen(
            initialPrompt: extra?['initialPrompt'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/cases',
        builder: (context, state) => const CaseListScreen(),
        routes: [
          GoRoute(
            path: ':caseId',
            builder: (context, state) => CaseDetailScreen(
              caseId: state.pathParameters['caseId'] ?? '1',
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/tools/prentice',
        builder: (context, state) => const PrenticeScreen(),
      ),
      GoRoute(
        path: '/tools/ansi',
        builder: (context, state) => const AnsiCheckerScreen(),
      ),
      GoRoute(
        path: '/tools/visual-acuity',
        builder: (context, state) => const VisualAcuityScreen(),
      ),
      GoRoute(
        path: '/tools/accommodation',
        builder: (context, state) => const AccommodationScreen(),
      ),
      GoRoute(
        path: '/tools/ac-a-ratio',
        builder: (context, state) => const BinocularAcaScreen(),
      ),
      GoRoute(
        path: '/tools/iop-cct',
        builder: (context, state) => const CctIopScreen(),
      ),
      GoRoute(
        path: '/tools/abbreviations',
        builder: (context, state) => const AbbreviationsScreen(),
      ),
      GoRoute(
        path: '/tools/keratometry',
        builder: (context, state) => const KeratometryScreen(),
      ),
      GoRoute(
        path: '/tools/optical-glossary',
        builder: (context, state) => const OpticalGlossaryScreen(),
      ),
      GoRoute(
        path: '/widgets',
        builder: (context, state) => const WidgetGalleryScreen(),
      ),
    ],
  );
});
