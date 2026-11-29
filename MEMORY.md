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

## Dedicated Release & GitHub Repository (2026-10)
- **Repository**: `https://github.com/JMR193/OptiTranspose-App.git` (tracked on branch `main`).
- **Dedication**: Special dedication to Datta integrated into `welcome_screen.dart` and `settings_screen.dart`.
- **Optical Cross Simulator Upgrade**:
  - Inverted $Y$ coordinate conversion (`-math.sin(angleRad)` and `math.atan2(-dy, dx)`) so the 90° meridian aligns vertically (superior, 12 o'clock) matching standard ophthalmic TABO convention.
  - Corrected drag gestures to follow true counterclockwise TABO rotation.
- **Clinical Transposition Refinements**:
  - Upgraded `TranspositionCalculator.toric` to support 4-step meniscus surfacing notation (Front Spherical Base Curve +6.00 D, Ocular Back Base Curve, Ocular Back Cross Curve at 90° away), matching `lesson_screen.dart` and `prescription_generator.dart`.
  - Added pure spherical lens handling ($Cyl = 0.00\text{ D}$) with step-by-step explanations.
  - Aligned `anteriorFocalPower` and `posteriorFocalPower` in `AstigmatismAnalysis` with optical convergence physics.
- **Codebase Optimization**:
  - Removed redundant re-export shim files (`quiz_session_screen.dart`, `quiz_result_screen.dart`).
  - Achieved **0 errors, 0 warnings, 0 hints** on `dart analyze`.
  - Verified **32/32 tests passed** on `flutter test`.

Standardized Gradle wrapper, Android Gradle Plugin (AGP), Kotlin, memory, and pubspec constraints across all 6 projects in `C:\Users\drjmr\Videos\`:
1. `LOW VISION AIDS` (`opti_assist`)
2. `medication reminder`
3. `squint`
4. `TO DO`
5. `eye calculator`
6. `law` (`mobile`)

### Standards Enforced Across All 6 Projects:
- **Gradle Wrapper**: `gradle-8.10.2-all.zip` (resolved incompatible/hallucinated Gradle `9.3.1`/`9.1.0`).
- **AGP & Kotlin Plugins**:
  - `com.android.application`: `8.7.3` (resolved non-existent `9.1.0`/`8.9.1`).
  - `org.jetbrains.kotlin.android`: `2.1.0` (resolved non-existent `2.4.0`/`2.2.20`).
- **Memory & Optimization Flags (`gradle.properties`)**:
  - `-Xmx4096m -XX:MaxMetaspaceSize=1024m` (eliminated dangerous 8GB-12GB allocations and machine-specific `java.home` paths).
  - `android.useAndroidX=true`, `android.enableJetifier=true`.
  - `android.defaults.buildfeatures.buildconfig=true`.
  - `android.nonTransitiveRClass=true`, `org.gradle.parallel=true`, `org.gradle.caching=true`.
- **App Configuration (`build.gradle.kts`)**:
  - Enforced `buildFeatures { buildConfig = true }` across all projects.
  - Corrected invalid `compileSdk = 37` to `flutter.compileSdkVersion` where present.
- **Dart SDK Constraints (`pubspec.yaml`)**:
  - Corrected impossible constraints (`sdk: ^3.13.2` and `sdk: '>=3.13.0 <4.0.0'`) to compatible range `sdk: '>=3.3.0 <4.0.0'`.

## Clinical Refraction & Visual Acuity Curriculum Research (2026-10)
Researched and documented comprehensive educational curriculum for optometrists and ophthalmologists:
1. **Visual Acuity & 6/6 Meaning**: Minimum angle of resolution ($\text{MAR} = 1'$), 5-arcminute optotype geometry, retinal cone mosaic spacing ($4.95\,\mu\text{m}$), Snellen fraction ($d/D$), LogMAR ($\log_{10}(\text{MAR})$), and pinhole aperture physics ($1.0\text{--}1.2\,\text{mm}$).
2. **Subjective Refraction Protocols**: 4-phase standard: Best Sphere (Fogging & MPMVA), JCC axis/power refinement (with spherical equivalent maintenance: $+0.25\,\text{D}$ sph for every $-0.50\,\text{D}$ cyl), Duochrome chromatic aberration verification (RAM-GAP rule), and Binocular Balancing (von Graefe vertical prism dissociation).
3. **Presbyopia & Near Refraction**: Hofstetter's amplitude equations, 50% sustained reserve rule, Fused Cross Cylinder (FCC) grid test, and NRA/PRA midpoint balance.
4. **Objective Refraction**: Streak retinoscopy (plane vs concave mirror, with/against motion, working distance deduction, scissor reflex).
5. **Ophthalmic Instruments**: Phoropter auxiliary dials (PH, R, P, WM, RM, RL, GL, $\pm 0.50$, Risley rotary prisms), lensometry ($F'_v$, prism displacement $\Delta = cF$), keratometry (Javal's rule), and slit lamp biomicroscopy illumination techniques.

## Implemented Features & Upgrades (2026-10)
- `clinical_abbreviation.dart`: Master domain entity containing 150+ categorized optometry and ophthalmology short forms across 6 specialties (Anatomy & Acuity, Refraction & Optics, Binocular Vision, Cornea & Anterior, Glaucoma & Retina, Pharmacology & Rx).
- `abbreviations_screen.dart`: Interactive search, category filtering, prescription usage examples, clinical pearls, copy-to-clipboard, and interactive Flashcard Study Mode.
- `app_router.dart`: Added `/tools/abbreviations` route.
- `home_screen.dart`: Added Clinical Acronyms and Refraction Protocols to the Advanced Tools grid.
- `learn_home_screen.dart`: Added 6 new clinical lessons (`va_6_6`, `subjective_refraction`, `binocular_balancing`, `presbyopia_near`, `streak_retinoscopy`, `instruments_master`) and a prominent Clinical Abbreviations hero banner.
- `lesson_screen.dart`: Implemented comprehensive step-by-step curricula with formulas, worked examples, and clinical traps for all 6 new topics.
- `concepts_qa.json`: Enriched OptiBot with answers on 6/6 acuity, subjective refraction protocols, JCC rules, duochrome RAM-GAP, and optometry abbreviations.
- Bug Fixes: Fixed missing `Prescription` import in `daily_session_screen.dart`, added `context` parameter to `_badgesCard` in `progress_screen.dart`, resolved invalid method in `widget_data_service.dart`, verified 0 analyzer issues with `dart analyze`.

## Keratometry (K) Readings Variation Finder & Clinical Fixes (2026-11)
- **New Clinical Entity**: `keratometry_result.dart` (`SingleEyeKeratometry`, `KeratometryVariationReport`).
  - Implements $r = 337.5 / K$, corneal toricity ($\Delta K$), WTR/ATR/Oblique/Spherical classification.
  - 90° orthogonality verifier for irregular astigmatism / ectasia detection.
  - Javal's Rule ($\text{Cyl} = 1.25\Delta K \pm 0.50\,\text{D}$) accounting for internal lenticular astigmatism.
  - Bilateral inter-eye asymmetry screening ($|\Delta K_{\text{OD-OS}}| > 1.00\,\text{D}$ keratoconus / ectasia early warning).
  - Fit-on-K contact lens base curve recommendations.
- **New Interactive Screen**: `keratometry_screen.dart` (`/tools/keratometry`) with OD/OS/Bilateral tabs, live metric tiles, quick presets, and diagnostic pearls.
- **Case Studies UX Fix**: Refactored `case_detail_screen.dart` to adapt between single scalar input (contact lens, SE diff, prism imbalance) and full spherocylinder triplet.
- **OptiBot Personalization**: Replaced hardcoded dummy strings in `optibot_chat_screen.dart` with live `studentProvider` and `settingsProvider` states.
- **Toric Surfacing Harmonization**: Standardized `quick_guide_screen.dart` Card 3 with $+6.00\,\text{D}$ front meniscus base curve standard.
- **Medical Educational Disclaimers**: Added official regulatory training disclaimers in `welcome_screen.dart` and `settings_screen.dart`.
- **Comprehensive Test Suite**: Added `Keratometry & Corneal Astigmatism Tests` to `widget_test.dart`.
