# MEMORY.md - OptiTranspose

## Project Architecture & Tech Stack
- **Framework**: Flutter / Dart (Null-safe, Material 3)
- **Local Database**: Hive (`AppDatabase`) with boxes:
  - `'settings'`: Dark mode, step size (0.25 vs 0.12), sound, vibration/haptics, dyslexia-friendly font.
  - `'student'`: SRS cards, daily streak, study time, level/XP, achievements/badges.
  - `'history'`: Calculation history entries.
  - `'srs'`: Spaced repetition flashcards (SM-2 based scheduling).
- **State Management**: Flutter Riverpod (`StateNotifierProvider`, `NotifierProvider`).
- **Domain Layer**:
  - `TranspositionResult`: Simple transposition, Toric transposition, Spherical Equivalent, Vertex Distance compensation (both principal meridians $F_1$ and $F_2$).
  - `PrenticeResult`: Induced prism $(\Delta = c \times F)$, horizontal/vertical vectors, base directions (BI/BO/BU/BD), PCoA/prescription tolerance.
  - `AnsiCheckResult`: ANSI Z80.1 (2020) tolerance verification for Sphere, Cylinder, and Cylinder Axis based on power intervals.
  - `AstigmatismAnalysis`: Classification (WTR, ATR, Oblique), interval of Sturm, circle of least confusion (CLC).
- **Presentation Layer**:
  - `CalculatorScreen`: Transposition calculation with interactive sliders, direct keypad input modal, SegmentedButton mode selector, optical cross visualizer, copy-to-clipboard.
  - `QuizModeSelectScreen`: Transposition / Clinical Quiz with MCQ and direct typing modes.
  - `CaseDetailScreen`: Worked clinical cases with student attempt input.
  - `PrenticeScreen`: Prentice's rule with direct numeric inputs, OD/OS toggle, 2D vector display.
  - `AnsiCheckerScreen`: ANSI tolerance checker with direct text inputs, quick presets, tolerance badges.
  - `LessonScreen`: Optical theory with M3 surface styling and high-contrast color scheme.
  - `DailySessionScreen`: Scrollable 5-question daily drill with streak tracker.
  - `OptiBotChatScreen`: Offline AI assistant for optometry explanations and practice.

## Key Optometric Truths & Invariants
1. **Toric Transposition**: Cylindrical lenses are surfaced in minus-cylinder form.
2. **Vertex Distance**: Moving spherocylinder requires compensating both principal meridians:
   $$F_{1,\text{cl}} = \frac{F_1}{1 - d \cdot F_1}, \quad F_{2,\text{cl}} = \frac{F_2}{1 - d \cdot F_2}$$
   where $F_1 = \text{Sph}$ at meridian $\theta + 90^\circ$, and $F_2 = \text{Sph} + \text{Cyl}$ at meridian $\theta$.
3. **Axis Bounds & Equivalence**:
   - Valid axis range is strictly $1^\circ \le \text{Axis} \le 180^\circ$.
   - In optometry and ophthalmic optics, $0^\circ \equiv 180^\circ$.
   - Cylinder of $0.00\,\text{D}$ is spherical, meaning axis is arbitrary.
4. **ANSI Z80.1 Tolerances**:
   - For Cylinder power $\le 0.25\,\text{D}$, axis tolerance is $\pm 14^\circ$.
   - Axis tolerance tightens as cylinder magnitude increases:
     - $> 0.25$ to $\le 0.50\,\text{D}$: $\pm 7^\circ$
     - $> 0.50$ to $\le 0.75\,\text{D}$: $\pm 5^\circ$
     - $> 0.75$ to $\le 1.50\,\text{D}$: $\pm 3^\circ$
     - $> 1.50\,\text{D}$: $\pm 2^\circ$
5. **Decentration & Prentice Reversal**:
   - OD: Inward decentration $\to$ Base In (BI); Outward $\to$ Base Out (BO).
   - OS: Inward decentration $\to$ Base In (BI); Outward $\to$ Base Out (BO). (Opposite anatomical displacement relative to nose).

## Resolved Bugs & Upgrades
- `transposition_result.dart`: Fixed toric minus-cylinder logic; replaced 1D vertex distance with 2-meridian spherocylindrical compensation.
- `prescription_generator.dart`: Enforced unique distractors without duplicate correct answer; bounded axis generated within 1..180. Added 5-level speed question generation (`generateLevelQuestion`) across Novice, Topographer, Surfacing, Refractive, and Professor tiers.
- `speed_challenge_screen.dart`: New high-octane 60s timed drill with combo multipliers (1x to 3x), dual rapid-tap / direct keypad modes, real-time Socratic professor grading, and rank evaluation.
- `optibot_engine.dart`: Upgraded to natural, conversational Ophthalmology and Optometry Professor persona with zero hallucinations. Grounded in Prentice's rule, BVD divergence optics, Martin's pantoscopic tilt formula, Conoid of Sturm circle of least confusion, Abbe chromatic dispersion, and wavefront Zernike polynomials.
- `clinical_cases.json`: Expanded with Cases 11–15 covering historical (1950s pre-IOL aphakic cataract spectacles), contemporary (high-index Abbe dispersion, Prentice prismatic decentration), and futuristic (wavefront aberrometry HOAs, AR waveguide vergence-accommodation conflict).
- `app_database.dart`: Added `Hive.isBoxOpen` guards before accessing boxes; fixed `DateTime` parsing in `getDueCards`.
- `daily_session_screen.dart`: Fixed fatal `RenderFlex` overflow via `SingleChildScrollView(physics: BouncingScrollPhysics())`.
- `quiz_mode_select_screen.dart`: Handled $0^\circ \equiv 180^\circ$ equivalence in free input; added quick diopter chips, sign toggles, and hero banner for Professor's Speed Challenge.
- `case_detail_screen.dart`: Fixed dark mode contrast bugs and added interactive student solution input.
- `lesson_screen.dart`: Fixed dark mode contrast for headers and card surfaces.
- `optibot_chat_screen.dart`: Fully offline operation (no remote avatar requests); corrected theme contrast for bot chat bubbles.
- `number_parser.dart`: Created `OptiNumberParser` with international comma parsing, Unicode minus normalizer, `normalizeAxis` ($1^\circ..180^\circ$ circular bounds), `axisDifference` ($0^\circ..90^\circ$ shortest distance), and `isAxisMatch` with zero-cylinder tolerance.
- `optical_cross_painter.dart`: Corrected critical $90^\circ$ meridian inversion so Sphere power renders along cylinder axis and total power renders along perpendicular meridian.
- `quiz_mode_select_screen.dart`: Eliminated axis bypass bug (`axisDiff >= 179`); integrated `OptiNumberParser` for step-by-step and free practice modes.
- `app_router.dart`: Isolated modal tool screens outside `ShellRoute` preventing bottom navigation collisions with keyboard inputs.
- `settings_provider.dart`: Replaced unsafe `as int` and `as bool` casts with `num.toInt()` and safe boolean checks.
- `OcuLearning Clinical Tools Suite`:
  - `VisualAcuity`: Snellen (US 20/ft & Metric 6/m), Decimal, logMAR, ETDRS letters, and Low Vision conventions (CF: 1.98, HM: 2.28, LP: 2.70, NLP: 3.00).
  - `AccommodationResult`: Hofstetter's 1950 amplitude equations (Min, Expected, Max) and Near Add calculation using half-amplitude-in-reserve rule.
  - `AcaRatioResult`: Heterophoria and Gradient AC/A calculation with Scheiman & Wick diagnostic classifications (Convergence Insufficiency/Excess, Divergence Insufficiency/Excess).
  - `CctIopResult`: IOP adjustment nomograms (Ehlers 1975, Dresden/Kohlhaas 2006, Doughty & Zaman 2000) with OHTS landmark clinical evidence integration.
  - Dedicated Material 3 screens: `VisualAcuityScreen`, `AccommodationScreen`, `BinocularAcaScreen`, `CctIopScreen`.
- `InteractiveOpticalCross`:
  - Touch-to-rotate interactive axis dialing with real-time Euler's formula meridian power probe.
  - Smooth spring curved rotation animations.
  - Dual-cross overlay toggle to compare original vs transposed forms simultaneously.
  - Deployed in `CalculatorScreen`, `LessonScreen`, and `CaseDetailScreen`.
- `Test Suite`: Expanded to 31 comprehensive unit and widget tests with 100% pass rate.
- `speed_challenge_screen.dart`: Removed substring grading exploit; added strict parsed numerical comparison.
- `daily_session_screen.dart`: Fixed false-positive feedback bug; added red error breakdown card for incorrect student answers.
- `prentice_result.dart` & `prentice_screen.dart`: Fixed 2D vector calculation to use signed Cartesian coordinates $(v_x, v_y)$ mapped to $360^\circ$ polar angles, correctly reflecting BI/BO/BU/BD anatomical directions for OD and OS.
- `student_provider.dart`: Resolved DST 23-hour transition streak reset bug by using `DateTime.utc` midnights.
- `app_router.dart`: Separated the 5 core tabs in `ShellRoute` from full-screen tool, quiz, lesson, and chat screens, eliminating bottom navigation bar and FAB collisions with keyboards and inputs.
- `Clean Static Analysis & Refactoring`:
  - `lesson_screen.dart`: Removed unused `optical_cross_painter.dart` import.
  - `speed_challenge_screen.dart`: Cleaned up unused `_roundFinished` variable and enhanced feedback card to explicitly display the student's selected answer against the correct answer for immediate pedagogical feedback.
  - `accommodation_screen.dart`: Removed unused import and wired interactive push-up amplitude controls with live Accommodative Insufficiency diagnosis feedback.
  - `visual_acuity_screen.dart`: Removed unused `bouncing_tap_widget.dart` import.
  - `optical_cross_painter.dart`: Removed unused `_drawText` method.
  - `prentice_screen.dart` & `prescription_generator.dart`: Updated constant values to `const` declarations.
  - `quiz_session_screen.dart` & `quiz_result_screen.dart`: Cleaned up legacy stub comments into clean library re-exports.
  - `progress_screen.dart`: Upgraded achievement badges grid with interactive modal sheets displaying detailed unlock criteria, clinical milestones, and haptic feedback.
  - `optibot_engine.dart`: Added full offline NLP intent matching and comprehensive clinical explanations for Visual Acuity, Accommodative Amplitude & Hofstetter formulas, AC/A Ratio & Heterophoria, and Corneal Pachymetry & Goldmann IOP nomograms.
- `iOS & Mobile Home Screen Widgets Ecosystem`:
  - `OptiTransposeWidgets.swift`: Native Swift WidgetKit extension implementing `systemSmall`, `systemMedium`, `systemLarge`, and Lock Screen accessories (`accessoryCircular`, `accessoryRectangular`, `accessoryInline`) with SwiftUI, TimelineProvider, AppGroup data sharing, and deep link URL schemes (`optitranspose://daily`, `optitranspose://calculator`, `optitranspose://tools/prentice`).
  - `widget_data_service.dart`: `WidgetSnapshotData` payload model providing local caching, daily prescription generation, and high-yield clinical pearl rotation.
  - `widget_gallery_screen.dart`: Interactive Widget Studio featuring an iPhone bezel canvas, live simulated streak states (At-Risk, Goal Completed, Streak Freeze, 15-Day Milestone), size selector, and deep link testing.
  - Entry points added in `home_screen.dart` and `settings_screen.dart` with direct navigation to `/widgets`.

