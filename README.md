# OptiTranspose 🔬👁️

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-4CAF50)](#platform-support)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20Riverpod-blueviolet)](#architecture)
[![Database](https://img.shields.io/badge/Offline%20DB-Hive%20NoSQL-E91E63)](#data-layer)
[![Tests](https://img.shields.io/badge/Tests-38%2F38%20Passing-success)](#testing)
[![Dedication](https://img.shields.io/badge/Dedicated%20to-Datta-ff4081?logo=heart&logoColor=white)](#-special-dedication)

> **The premier offline clinical refraction, spectacle transposition, interactive optical cross simulation, and ophthalmic optics education suite for optometrists, ophthalmologists, dispensing opticians, and vision science students.**

---

## 💖 Special Dedication

> *This project is dedicated with heartfelt gratitude, deep appreciation, and lifelong friendship to my dear friend **Datta**.*

---

## 🌟 Key Highlights & Capabilities

OptiTranspose is designed from the ground up to bridge the gap between abstract optical theory and high-stakes clinical refraction:

- **100% Offline & Private**: Zero external network dependencies. Patient refractions, calculations, and student progress are securely stored on-device using encrypted local keystores and high-performance Hive storage.
- **Dual-Eye (OD & OS) Simultaneous Input**: Clinicians rarely transpose one eye at a time. Enter and transpose both Right Eye (OD) and Left Eye (OS) on the same screen with quick "Copy OD ➔ OS", "Swap OD ⇄ OS", and "Plano Reset" shortcuts.
- **Step-by-Step Breakdown & The 3 Golden Rules**: Toggle "Show Steps" to inspect the 3 foundational rules (ADD algebraic sum, FLIP cylinder sign, ROTATE $\pm 90^\circ$ orthogonal axis) applied to your exact prescription numbers.
- **Strict Ophthalmic TABO Standard**: Calibrated polar coordinate conversions ensure the **90° meridian points strictly vertical (superior / 12 o'clock)** and the **180° meridian lies horizontally**, maintaining standard counterclockwise rotation.
- **Input Validation & Diopter Stepper**: Restricts inputs to valid clinical increments ($0.25\text{ D}$ steps for power, $1\text{--}180^\circ$ for axis) with direct $+ / -$ stepper buttons and quick chips to prevent typos.
- **Interactive Optical Cross Visualizer**: 2D cross diagram displaying powers at the two principal meridians (90° apart) with live eye-switching (OD vs OS).
- **Practice Quiz & Self-Testing**: Generate random clinical prescriptions with instant mental transposition practice and comprehensive quiz modes.
- **Prescription Guide & Optical Glossary**: In-depth educational reference explaining How to Read an Eye Prescription and a 30+ term A–Z Optical Glossary.

---

## 🔬 Clinical Optical Suite

### 1. Interactive Optical Cross Simulator
- **Live Touch Rotation**: Drag anywhere on the cross to dynamically rotate the principal cylinder axis with haptic clicks at cardinal meridians (45°, 90°, 135°, 180°).
- **Real-Time Euler Meridian Probe**: Inspect refractive power at any intermediate angle $\theta$ using Euler’s formulation:
  $$F(\theta) = F_{\text{sph}} + F_{\text{cyl}} \sin^2(\theta - \text{axis})$$
- **Comparison & Morphing**: Seamlessly toggle between original and transposed power distributions on the cross with animated spring transitions.

### 2. Spectacle & Toric Transposition Engine
- **Simple Transposition (Plus $\leftrightarrow$ Minus Cyl)**:
  - New Sphere: $F_{\text{sph}}' = F_{\text{sph}} + F_{\text{cyl}}$
  - New Cylinder: $F_{\text{cyl}}' = -F_{\text{cyl}}$
  - New Axis: $\theta' = \theta \pm 90^\circ$ (with $0^\circ \equiv 180^\circ$ normalization)
  - Pure spherical lens protection ($0.00\text{ D}$ cylinder bypass)
- **Meniscus Toric Surfacing Form**:
  - Laboratory 4-step tooling decomposition (+6.00 D convex front tool base curve, concave ocular base curve, and ocular cross curve at 90°).
- **Spherical Equivalent (SE)**:
  - Computes $\text{SE} = F_{\text{sph}} + \frac{F_{\text{cyl}}}{2}$ to place the circle of least confusion on the retina.
- **Spherocylindrical Back Vertex Distance (BVD)**:
  - Independently compensates both principal meridians ($F_1$ and $F_2$) using $F' = \frac{F}{1 - d \cdot F}$ to maintain accurate power when transitioning between spectacles and contact lenses.

### 3. Conoid of Sturm & Astigmatism Analysis
- **Focal Line Mapping**: Real-time ray tracing of anterior and posterior focal lines relative to the retina ($0.00\text{ D}$ plane).
- **Interval of Sturm**: Visualizes astigmatic interval length ($|F_1 - F_2|$) and the Circle of Least Confusion (CLC).
- **Clinical Classification**:
  - Refractive types: Simple Myopic (SMA), Compound Myopic (CMA), Mixed (MA), Simple Hyperopic (SHA), Compound Hyperopic (CHA).
  - Axis orientation: With-The-Rule (WTR, $180^\circ \pm 30^\circ$), Against-The-Rule (ATR, $90^\circ \pm 30^\circ$), and Oblique.

### 4. Prentice's Rule & Prismatic Displacement
- **Induced Prism Calculation**: Computes $\Delta = c \times F$ ($c$ in cm, $F$ in diopters).
- **2D Vector Decomposition**: Resolves oblique decentration into horizontal and vertical components.
- **Anatomical Base Directions**: Right eye (OD) and left eye (OS) anatomical polarity for Base-In (BI), Base-Out (BO), Base-Up (BU), and Base-Down (BD).

### 5. ANSI Z80.1 (2020) Tolerance Compliance Checker
- Automated quality assurance audit for spectacle fabrication verifying:
  - **Sphere Tolerance**: $\pm 0.13\text{ D}$ (powers $\le \pm 6.50\text{ D}$) or $\pm 2\%$ ($> \pm 6.50\text{ D}$).
  - **Cylinder Power Tolerance**: $\pm 0.13\text{ D}$ ($\le 2.00\text{ D}$), $\pm 0.15\text{ D}$ ($2.01\text{--}4.50\text{ D}$), or $\pm 4\%$ ($> 4.50\text{ D}$).
  - **Axis Orientation Tolerance**: Scaled from $\pm 14^\circ$ for low cyl ($\le 0.25\text{ D}$) down to $\pm 2^\circ$ for high cyl ($> 1.50\text{ D}$).

### 6. Clinical Nomograms & Diagnostic Tools
- **Visual Acuity Converter**: Direct translation between Snellen (6m & 20ft), 4-meter ETDRS, logMAR, and Decimal acuity.
- **Accommodative Amplitude & Near Add**: Hofstetter formulas (Expected, Minimum, Maximum by age) and Half-Amplitude reserve prescribing rules.
- **Binocular AC/A Ratio**: Calculated (Heterophoria) and Gradient methods with clinical interpretation.
- **Corneal Pachymetry & Glaucoma IOP Correction**: Multi-nomogram adjustments (Ehlers, Dresden, Doughty) for central corneal thickness (CCT).
- **150+ Optometry & Ophthalmology Abbreviations**: Searchable reference with categorized flashcard study mode.

---

## 🤖 OptiBot: The Offline AI Clinical Professor

Built-in conversational agent calibrated in refractive optics and clinical ophthalmology:
- **Zero Hallucinations**: Grounded in peer-reviewed optics texts (Jalie, Borish, Bennett & Rabbetts).
- **Pedagogical Persona**: Explains concepts, challenges students with Socratic questions, and explains the clinical "why" behind every calculation.
- **Completely Offline**: Powered by local pattern-matching and a pre-compiled clinical knowledge graph in `assets/knowledge/`.

---

## 🏗️ Architecture & Technology Stack

```
optitranspose/
├── android/               # Hardened Gradle 9.3.1 / AGP 9.1.0 / ProGuard R8
├── assets/
│   ├── brand/             # App icons, feature graphics, splash banners
│   └── knowledge/         # Clinical cases, Q&A graphs, dialogue trees, tips
├── ios/
│   ├── Runner/            # Swift native host
│   └── OptiTransposeWidgets/ # Native iOS WidgetKit extensions
├── lib/
│   ├── core/              # Router (go_router), Theme (Material 3), Parsers
│   ├── data/              # Hive NoSQL database schema & migrations
│   ├── domain/            # Pure Dart entities & optical calculation engines
│   ├── presentation/      # Riverpod providers, screens, and custom painters
│   └── services/          # OptiBot engine, question generators, notification manager
└── test/                  # Comprehensive unit & optical physics test suite
```

- **Framework**: Flutter 3.47.x / Dart 3.13.x
- **State Management**: [Riverpod 2.6](https://riverpod.dev)
- **Navigation**: [GoRouter 14.8](https://pub.dev/packages/go_router)
- **Local Database**: [Hive Flutter](https://pub.dev/packages/hive_flutter)
- **UI Design System**: Material Design 3 with dynamic color support (Android 12+ wallpaper adaptation) and custom Dark Sapphire theme.

---

## 🧪 Testing & Verification

The test suite validates pure mathematical correctness against verified clinical test cases:

```bash
flutter test
```

### Verified Test Matrix (38/38 Passing)
- [x] Simple Transposition: Minus cyl $\leftrightarrow$ Plus cyl (axes $\le 90^\circ$ and $> 90^\circ$)
- [x] Spherical Equivalent: Myopic, hyperopic, and mixed astigmatism
- [x] Spherocylindrical Vertex Distance: Independent dual-meridian compensation
- [x] Toric Transposition: Meniscus front tool curve & ocular back curves
- [x] Conoid of Sturm: Anterior/posterior focal distances and Interval of Sturm
- [x] Euler's Formula: Intermediate meridian power calculation
- [x] Prentice's Rule: Prismatic displacement and Base In/Out/Up/Down vectors
- [x] ANSI Z80.1 (2020): Sphere, cylinder, and variable axis tolerances
- [x] Keratometry & Astigmatism: Flat/Steep K, corneal astigmatism, Javal's rule, WTR/ATR classification, ectasia risk screening
- [x] Clinical Tools: Snellen/logMAR, Hofstetter accommodation, AC/A ratios, CCT nomograms
- [x] Robustness: European comma parsing, Unicode minus signs, and division-by-zero guards

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.24.0`)
- Android Studio / VS Code with Flutter extension
- JDK 17 (Microsoft OpenJDK 17 recommended)

### Quick Run
```bash
# Clone the repository
git clone https://github.com/JMR193/OptiTranspose-App.git
cd OptiTranspose-App

# Fetch dependencies
flutter pub get

# Run unit and physics tests
flutter test

# Launch on connected device or emulator
flutter run
```

### Build Release Artifacts

#### Android Release APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

#### Android App Bundle (AAB for Google Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

---

## 📚 References & Literature

1. **Jalie, M.** (2008). *The Principles of Ophthalmic Lenses*. The Association of British Dispensing Opticians.
2. **Benjamin, W. J.** (2006). *Borish's Clinical Refraction* (2nd ed.). Butterworth-Heinemann.
3. **Bennett, A. G., & Rabbetts, R. B.** (2007). *Clinical Visual Optics* (4th ed.). Elsevier Health Sciences.
4. **American National Standards Institute**. (2020). *ANSI Z80.1-2020: Ophthalmics – Prescription Ophthalmic Lenses – Recommendations*.
5. **Hofstetter, H. W.** (1950). *Useful formulas for amplitude of accommodation*. Optometric World.
6. **Scheiman, M., & Wick, B.** (2019). *Clinical Management of Binocular Vision* (5th ed.). Wolters Kluwer.

---

## 📄 License

This project is open-source under the [MIT License](LICENSE).

---

<p align="center">
  <b>OptiTranspose</b> · Developed with passion for optometry students and eye care practitioners worldwide.<br>
  <i>Dedicated to Datta ❤️</i>
</p>
