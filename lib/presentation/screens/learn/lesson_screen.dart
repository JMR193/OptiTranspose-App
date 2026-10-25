import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../widgets/interactive_optical_cross.dart';

class LessonScreen extends StatefulWidget {
  final String topicId;
  const LessonScreen({super.key, required this.topicId});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final lesson = _getLessonData(widget.topicId);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.title,
          style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Overview Header Card
            Card(
              color: AppColors.primaryLight.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(lesson.icon, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            lesson.subtitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lesson.summary,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Interactive Optical Cross if applicable
            if (lesson.exampleRx != null) ...[
              Text(
                'Interactive Visual Reference',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        'Example Prescription: ${lesson.exampleRx!.formatted}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InteractiveOpticalCross(
                        original: lesson.exampleRx!,
                        transposed: lesson.exampleRx!.cylinder != 0 ? TranspositionCalculator.simple(lesson.exampleRx!).transposed : null,
                        height: 220,
                        enableRotation: true,
                        showControls: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Blue meridian = Sphere power at axis\nRed meridian = Total power (Sph + Cyl) at 90° away',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Step-by-Step Interactive Guide
            Text(
              'Step-by-Step Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),

            Stepper(
              physics: const NeverScrollableScrollPhysics(),
              currentStep: _currentStep,
              onStepTapped: (index) => setState(() => _currentStep = index),
              onStepContinue: () {
                if (_currentStep < lesson.steps.length - 1) {
                  setState(() => _currentStep++);
                }
              },
              onStepCancel: () {
                if (_currentStep > 0) {
                  setState(() => _currentStep--);
                }
              },
              steps: lesson.steps.asMap().entries.map((entry) {
                final idx = entry.key;
                final s = entry.value;
                return Step(
                  title: Text(
                    s.title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(s.formula),
                  content: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.description, style: const TextStyle(fontSize: 14, height: 1.4)),
                        if (s.workedExample != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.cardDark
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outlineVariant,
                              ),
                            ),
                            child: Text(
                              '💡 Worked Example:\n${s.workedExample}',
                              style: TextStyle(
                                fontFamily: 'Courier',
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  isActive: _currentStep >= idx,
                  state: _currentStep > idx ? StepState.complete : StepState.indexed,
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Key Clinical Pearls
            Card(
              color: AppColors.accentLight.withValues(alpha: 0.18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.accent.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb, color: AppColors.accent),
                        SizedBox(width: 8),
                        Text(
                          'Clinical Pearl & Exam Trap',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lesson.clinicalPearl,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Call to action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/calculator'),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Try in Calculator'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/optibot'),
                    icon: const Icon(Icons.psychology),
                    label: const Text('Ask OptiBot'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  _LessonData _getLessonData(String topicId) {
    switch (topicId) {
      case 'simple':
        return _LessonData(
          title: 'Simple Transposition',
          subtitle: 'Plus-to-Minus & Minus-to-Plus Cylinder Form',
          icon: '🔄',
          summary:
              'Simple transposition converts a spectacle prescription between plus cylinder and minus cylinder forms without changing its optical power at any meridian.',
          exampleRx: const Prescription(sphere: 2.00, cylinder: -1.50, axis: 75),
          steps: [
            _LessonStep(
              title: 'Step 1: Calculate New Sphere',
              formula: 'New Sphere = Old Sphere + Old Cylinder',
              description: 'Algebraically sum the original sphere and cylinder powers.',
              workedExample: '+2.00 + (-1.50) = +0.50 D',
            ),
            _LessonStep(
              title: 'Step 2: Invert Cylinder Sign',
              formula: 'New Cylinder = −(Old Cylinder)',
              description: 'Keep the absolute value identical and flip the sign (+ to − or − to +).',
              workedExample: '-1.50 D becomes +1.50 D',
            ),
            _LessonStep(
              title: 'Step 3: Rotate Axis by 90°',
              formula: 'If Axis ≤ 90°: Add 90°\nIf Axis > 90°: Subtract 90°',
              description: 'The principal meridians are orthogonal (at right angles to each other).',
              workedExample: '75° ≤ 90° ➔ 75° + 90° = 165°\nResult: +0.50 / +1.50 × 165°',
            ),
          ],
          clinicalPearl:
              'Ophthalmologists routinely write prescriptions in plus cylinder (+cyl), while optometrists and optical surfacing labs order in minus cylinder (-cyl). Knowing this by heart prevents surfacing mistakes!',
        );

      case 'se':
        return _LessonData(
          title: 'Spherical Equivalent',
          subtitle: 'Best Spherical Compromise',
          icon: '⚪',
          summary:
              'The Spherical Equivalent (SE) collapses an astigmatic prescription into a single spherical lens by placing the circle of least confusion (COLC) directly on the retina.',
          exampleRx: const Prescription(sphere: -3.00, cylinder: -2.00, axis: 180),
          steps: [
            _LessonStep(
              title: 'Step 1: Halve the Cylinder',
              formula: 'Cylinder / 2',
              description: 'The circle of least confusion is positioned halfway between the two focal lines of Sturm\'s conoid.',
              workedExample: '-2.00 / 2 = -1.00 D',
            ),
            _LessonStep(
              title: 'Step 2: Add to Sphere',
              formula: 'SE = Sphere + (Cylinder / 2)',
              description: 'Combine the original sphere and the half-cylinder value.',
              workedExample: '-3.00 + (-1.00) = -4.00 DS',
            ),
          ],
          clinicalPearl:
              'SE is used when fitting spherical contact lenses, swimming goggles, or intraocular lenses (IOLs) when toric options are unavailable or contraindicated.',
        );

      case 'toric':
        return _LessonData(
          title: 'Toric Transposition',
          subtitle: 'Base Curve & Cross Curve Breakdown',
          icon: '🥽',
          summary:
              'Toric transposition decomposes a lens prescription into surface powers (base curve and cross curve) for manufacturing spectacle lenses.',
          exampleRx: const Prescription(sphere: 3.00, cylinder: -1.00, axis: 90),
          steps: [
            _LessonStep(
              title: 'Step 1: Choose Base Curve',
              formula: 'Base Curve (BC)',
              description: 'Select standard tool curve, typically −6.00 D on the spherical eye surface.',
              workedExample: 'Standard BC = -6.00 D',
            ),
            _LessonStep(
              title: 'Step 2: Calculate Front Surface Power',
              formula: 'F1 = Sphere − BC',
              description: 'Find the front spherical curve required to provide the net sphere power.',
              workedExample: '+3.00 − (-6.00) = +9.00 D',
            ),
            _LessonStep(
              title: 'Step 3: Calculate Toric Back Surface',
              formula: 'Cross Curve = BC + Cylinder',
              description: 'The cylinder power is ground perpendicular to the base curve axis.',
              workedExample: '-6.00 + (-1.00) = -7.00 D\nBack Surface: -6.00 DC / -7.00 DC',
            ),
          ],
          clinicalPearl:
              'Ensuring the correct base curve maintains optimum cosmetic appearance and minimizes peripheral optical aberrations such as marginal astigmatism.',
        );

      case 'vertex':
        return _LessonData(
          title: 'Vertex Distance',
          subtitle: 'Spectacle to Contact Lens Conversion',
          icon: '📏',
          summary:
              'Changing the distance between a lens and the eye changes its effective power. High prescriptions (above ±4.00 D) require compensation when transitioning between spectacles and contact lenses.',
          exampleRx: const Prescription(sphere: -8.00, cylinder: 0.0, axis: 180),
          steps: [
            _LessonStep(
              title: 'Step 1: Understand Effective Power Rule',
              formula: 'Moving minus closer = MORE effective minus\nMoving plus closer = LESS effective plus',
              description: 'A contact lens rests at 0 mm vertex, whereas spectacles typically sit at 12–14 mm.',
              workedExample: 'A -8.00 D glasses wearer needs LESS minus in contacts.',
            ),
            _LessonStep(
              title: 'Step 2: Apply the Vertex Formula',
              formula: 'Fc = Fs / (1 − d × Fs)',
              description: 'd is vertex distance in meters (e.g. 12 mm = 0.012 m). Fs is spectacle lens power.',
              workedExample: '-8.00 / (1 − (0.012 × -8.00)) = -8.00 / 1.096 = -7.30 D\nPrescribe: -7.25 D',
            ),
          ],
          clinicalPearl:
              'Never prescribe high myopic contact lenses without vertex compensation! Failing to reduce minus power will cause accommodative asthenopia, headaches, and near-blur.',
        );

      case 'oblique':
        return _LessonData(
          title: 'Oblique Cylinders',
          subtitle: 'Power in Any Given Meridian',
          icon: '🌀',
          summary:
              'When examining a cylinder at an angle other than its principal axes, power varies continuously with the square of the sine of the angle between them.',
          exampleRx: const Prescription(sphere: 0.0, cylinder: -3.00, axis: 45),
          steps: [
            _LessonStep(
              title: 'Step 1: Determine the Angular Difference (θ)',
              formula: 'θ = |Target Meridian − Cylinder Axis|',
              description: 'Calculate the angle between your meridian of interest and the cylinder axis.',
              workedExample: 'Meridian = 90°, Axis = 45° ➔ θ = 45°',
            ),
            _LessonStep(
              title: 'Step 2: Apply Sin² Law',
              formula: 'Fθ = Fs + Fc × sin²(θ)',
              description: 'At 30° from axis: 25% cyl power. At 45°: 50% cyl power. At 60°: 75% cyl power.',
              workedExample: '0 + (-3.00) × sin²(45°) = -3.00 × 0.50 = -1.50 D',
            ),
          ],
          clinicalPearl:
              'Remember the rule of thumb: 30° away provides 1/4 cylinder power; 45° away provides 1/2 cylinder power; 60° away provides 3/4 cylinder power. Great for rapid clinical mental checks!',
        );

      case 'axis_rule':
        return _LessonData(
          title: 'The Axis ±90° Rule',
          subtitle: 'Orthogonal Meridians Made Simple',
          icon: '📐',
          summary:
              'The axis of a cylinder represents the meridian with ZERO cylinder power. The maximum cylinder power resides exactly 90 degrees away.',
          exampleRx: const Prescription(sphere: 1.00, cylinder: -2.00, axis: 135),
          steps: [
            _LessonStep(
              title: 'Rule A: Axis ≤ 90°',
              formula: 'New Axis = Original Axis + 90°',
              description: 'If the initial axis is 90 or below, simply add 90.',
              workedExample: 'Axis 20° ➔ 20 + 90 = 110°',
            ),
            _LessonStep(
              title: 'Rule B: Axis > 90°',
              formula: 'New Axis = Original Axis − 90°',
              description: 'If the initial axis is greater than 90, subtract 90 to stay within 1° to 180°.',
              workedExample: 'Axis 135° ➔ 135 − 90 = 45°',
            ),
          ],
          clinicalPearl:
              'Prescription axes are always between 1° and 180°. An axis of 0° is conventionally written as 180°. Never write an axis of 270° or 0° on clinical orders!',
        );

      case 'va_6_6':
        return _LessonData(
          title: '6/6 & Visual Acuity Decoded',
          subtitle: 'The Optical Physics of Resolution',
          icon: '👁️',
          summary:
              'Visual acuity (VA) measures the eye\'s resolving capacity. A standard 6/6 (20/20) optotype subtends an angle of exactly 5 minutes of arc (5\') at 6 metres, with each individual stroke subtending 1 minute of arc (1\').',
          exampleRx: null,
          steps: [
            _LessonStep(
              title: '1. The 5-Minute of Arc & MAR Principle',
              formula: 'MAR = 1 / Decimal Acuity = 1.0\' at 6/6',
              description:
                  'The standard Snellen optotype is built on a 5x5 grid. The full letter subtends 5\' on the fovea, while each stroke and space subtends 1\' (Minimum Angle of Resolution). At 6m, letter height = 2 × 6000 × tan(5\'/2) ≈ 8.73 mm.',
              workedExample: '6/12 vision ➔ MAR = 12/6 = 2.0\' ➔ letter height = 17.45 mm.',
            ),
            _LessonStep(
              title: '2. Retinal Anatomy & Cone Mosaic',
              formula: 'Cone spacing ≈ 2.5 μm; 1\' arc ≈ 4.95 μm on retina',
              description:
                  'In Gullstrand\'s schematic eye (nodal distance 17 mm), an angle of 1\' subtends 4.95 μm on the fovea centralis. Resolving two points requires at least one unstimulated cone between two stimulated cones (Helmholtz threshold: 2 × 2.5 μm = 5.0 μm).',
              workedExample: 'Foveal cone density (~150,000/mm²) provides the physiological foundation for 6/6 vision.',
            ),
            _LessonStep(
              title: '3. LogMAR & ETDRS Standard',
              formula: 'LogMAR = log₁₀(MAR) | 1 Letter = 0.02 LogMAR',
              description:
                  'Modern research utilizes Bailey-Lovie / ETDRS logarithmic progression (0.1 LogMAR per line, 5 letters/line). 6/6 = 0.00 LogMAR (85 letters). Acuity better than 6/6 has negative LogMAR (-0.10 for 6/4.8; -0.30 for 6/3).',
              workedExample: '6/60 acuity ➔ MAR = 10.0\' ➔ LogMAR = log₁₀(10) = +1.00.',
            ),
            _LessonStep(
              title: '4. The Stenopaeic Pinhole Effect',
              formula: 'Blur circle diameter: b = p · d\' · ΔF',
              description:
                  'A 1.0–1.2 mm pinhole aperture restricts the entrance pupil, cutting peripheral aberrated rays and expanding optical depth of focus. If VA improves to 6/6, the deficit is refractive. If it fails or drops, suspect macular/optic nerve disease or central cataract.',
              workedExample: 'Unaided 6/36 ➔ Pinhole 6/6 confirms uncorrected optical ametropia.',
            ),
          ],
          clinicalPearl:
              'Never prescribe spectacles based on pinhole acuity alone! The pinhole eliminates defocus optically, but the patient cannot wear pinholes full-time without severe illumination and field loss.',
        );

      case 'subjective_refraction':
        return _LessonData(
          title: 'Subjective Refraction Protocol',
          subtitle: 'MPMVA, JCC & Duochrome',
          icon: '🔬',
          summary:
              'Subjective refraction determines the exact combination of spherical and cylindrical lenses providing maximum visual acuity with fully relaxed accommodation across 4 systematic clinical phases.',
          exampleRx: const Prescription(sphere: -2.00, cylinder: -1.00, axis: 90),
          steps: [
            _LessonStep(
              title: 'Phase 1: Initial Sphere Check (Fogging / MPMVA)',
              formula: 'MPMVA: Maximum Plus to Maximum Visual Acuity',
              description:
                  'Add +1.00D to +1.50D sphere to fog the patient to ~6/24, forcing ciliary accommodation to relax. Reduce plus (add minus) in -0.25D steps. Stop at the least minus/most plus lens that yields 6/6.',
              workedExample: 'If patient reads 6/6 with -2.00D and -2.25D, dispense -2.00D to prevent over-minusing.',
            ),
            _LessonStep(
              title: 'Phase 2A: JCC Axis Refinement (Straddle Handle)',
              formula: 'Align JCC handle at 45° to trial cylinder axis',
              description:
                  'Flip between Position 1 and 2. Rotate the trial cylinder axis towards the red minus dots of the clearer position (15° for low cyl, 5° for high cyl) until both views look equally blurred.',
              workedExample: 'Trial cyl axis 180°: Flip JCC. Position with red at 15° is clearer ➔ rotate axis towards 15°.',
            ),
            _LessonStep(
              title: 'Phase 2B: JCC Power Refinement & Spherical Equivalent',
              formula: 'For every -0.50D Cyl added, add +0.25D Sphere',
              description:
                  'Align JCC principal axes parallel to trial cylinder. If red dots parallel is clearer, increase minus cyl by -0.25D. To maintain the circle of least confusion on the retina, adjust sphere by +0.25D for every -0.50D cyl change.',
              workedExample: 'Cyl changed from -1.00D to -1.50D (-0.50D added) ➔ adjust Sphere from -2.00D to -1.75D.',
            ),
            _LessonStep(
              title: 'Phase 3: Duochrome Verification (RAM-GAP Rule)',
              formula: 'Red Add Minus (RAM) · Green Add Plus (GAP)',
              description:
                  'Exploits longitudinal chromatic aberration (~0.50D difference between red 650nm and green 535nm). Yellow focuses on the retina. If red is sharper, focus is behind retina ➔ add minus. If green is sharper, focus is in front ➔ add plus.',
              workedExample: 'Patient sees green sharper ➔ focal plane in vitreous ➔ add +0.25D sphere to achieve balance.',
            ),
          ],
          clinicalPearl:
              'Over-minusing young patients is the #1 mistake in clinical refraction! Extra minus stimulates accommodation, making letters appear artificially smaller and blacker but triggering severe frontal headaches.',
        );

      case 'binocular_balancing':
        return _LessonData(
          title: 'Binocular Balancing',
          subtitle: 'Equalizing Accommodative State',
          icon: '⚖️',
          summary:
              'Monocular refraction often leaves unequal accommodation between the two eyes. Binocular balancing equalizes the accommodative stimulus so both eyes focus simultaneously at optical infinity.',
          exampleRx: null,
          steps: [
            _LessonStep(
              title: '1. Why Binocular Balance is Essential',
              formula: 'Accommodative stimulus must be identical in OD and OS',
              description:
                  'If OD accommodates 0.50D during monocular refraction while OS is fully relaxed, binocular viewing will trigger asthenopia. Prerequisite: equal or near-equal visual acuity in both eyes (within 1 line).',
              workedExample: 'Prevents unequal accommodative effort during prolonged reading or VDU computer work.',
            ),
            _LessonStep(
              title: '2. Vertical Prism Dissociation (von Graefe)',
              formula: 'OD: 3Δ to 4Δ Base Up · OS: 3Δ to 4Δ Base Down',
              description:
                  'Dissociate visual axes vertically so patient sees two distinct horizontal charts. Fog both eyes with +0.75D sphere binocularly. Patient compares the clarity of the top and bottom 6/12 lines.',
              workedExample: 'Top chart clearer (OS) ➔ add +0.25D to OS. Bottom clearer (OD) ➔ add +0.25D to OD.',
            ),
            _LessonStep(
              title: '3. Alternate Occlusion (Humphrey Technique)',
              formula: 'Rapid occluder alternation on the 6/9 line',
              description:
                  'In a trial frame where Risley prisms are unavailable, rapidly alternate the occluder between OD and OS while patient looks at the 6/9 line. Add +0.25D to whichever eye perceives greater sharpness until equal.',
              workedExample: 'Ensures equal blur under mild fog before final de-fogging.',
            ),
            _LessonStep(
              title: '4. Final Binocular MPMVA Defogging',
              formula: 'Reduce plus binocularly in -0.25D steps simultaneously',
              description:
                  'Remove dissociating prisms. Both eyes view the chart together. Reduce plus by -0.25D steps binocularly until crisp binocular 6/6 is achieved. Do not give extra minus once 6/6 is reached.',
              workedExample: 'Both eyes fogged at +0.75D ➔ defog by -0.50D OU ➔ crisp binocular 6/6 achieved.',
            ),
          ],
          clinicalPearl:
              'Do not perform binocular balancing if one eye has amblyopia or a dense cataract (acuity difference > 2 lines). In unequal acuity, balance is impossible and will frustrate the patient.',
        );

      case 'presbyopia_near':
        return _LessonData(
          title: 'Presbyopia & Reading Add',
          subtitle: 'Hofstetter, FCC Grid & Reserve Rules',
          icon: '📖',
          summary:
              'Presbyopia is the progressive loss of accommodative amplitude with age. Clinical prescribing requires calculating tentative additions based on working distance, sustaining reserves, and balancing NRA/PRA.',
          exampleRx: const Prescription(sphere: 1.00, cylinder: -0.50, axis: 180),
          steps: [
            _LessonStep(
              title: '1. Hofstetter\'s Norms & The 50% Reserve Rule',
              formula: 'Amp_min = 15 − 0.25(Age) | Comfortable Reserve = 50%',
              description:
                  'A patient can comfortably sustain only 50% of their total accommodative amplitude for prolonged reading. The required reading add equals Near Demand (D) minus 50% of Amplitude.',
              workedExample: 'Age 48: Amp = 3.00D. Sustained = 1.50D. For 40cm (2.50D demand), Add = 2.50 − 1.50 = +1.00D.',
            ),
            _LessonStep(
              title: '2. Fused Cross Cylinder (FCC) Grid Test',
              formula: '±0.50D cross-cylinder with minus axis at 90° at 40cm',
              description:
                  'Patient views a cross-grid at 40cm in dim light. Horizontal lines clearer ➔ under-plussed (add plus). Vertical lines clearer ➔ over-plussed (reduce plus). Equal sharpness indicates tentative add.',
              workedExample: 'Horizontal lines sharpest ➔ add +0.25D steps until horizontal and vertical are equally clear.',
            ),
            _LessonStep(
              title: '3. NRA / PRA Midpoint Harmonization',
              formula: 'Add Adjustment = (NRA + PRA) / 2',
              description:
                  'With tentative add, measure Negative Relative Accommodation (add plus to blur) and Positive Relative Accommodation (add minus to blur). The midpoint centers the patient\'s depth of focus.',
              workedExample: 'NRA = +2.25D, PRA = -1.25D ➔ Adjustment = (+2.25 - 1.25)/2 = +0.50D ➔ Increase Add by +0.50D.',
            ),
            _LessonStep(
              title: '4. Checking Range of Clear Vision',
              formula: 'Near Point = 1 / (Add + Amp) | Far Point = 1 / Add',
              description:
                  'Verify that the patient has a continuous, comfortable depth of field (e.g., from 30 cm to 55 cm) suited to their occupation and desktop monitor distances.',
              workedExample: 'Add +2.00D ➔ Far point of reading glasses is 1/2.00 = 50 cm.',
            ),
          ],
          clinicalPearl:
              'Always ask about the patient\'s actual working distance! A tall architect working at 60cm needs a substantially lower Add (+1.50D) than a fine jeweler working at 25cm (+3.50D).',
        );

      case 'streak_retinoscopy':
        return _LessonData(
          title: 'Streak Retinoscopy Optics',
          subtitle: 'Objective Refraction & Neutralization',
          icon: '⚡',
          summary:
              'Streak retinoscopy determines refractive error objectively by projecting a slit of light onto the retina and observing the movement and characteristics of the reflected pupillary light reflex.',
          exampleRx: const Prescription(sphere: 2.50, cylinder: -1.50, axis: 90),
          steps: [
            _LessonStep(
              title: '1. Plane vs Concave Mirror Modes',
              formula: 'Sleeve Down = Plane Mirror | Sleeve Up = Concave Mirror',
              description:
                  'In plane mirror mode (standard, sleeve down), divergent light enters the eye. "With-motion" requires PLUS lenses; "Against-motion" requires MINUS lenses. In concave mirror mode, all motions reverse.',
              workedExample: 'Sleeve down with-motion ➔ add plus sphere until pupillary reflex stops moving (neutrality).',
            ),
            _LessonStep(
              title: '2. The Three Reflex Features',
              formula: 'Speed · Brilliance · Width maximize at neutrality',
              description:
                  'Far from neutrality, the reflex is slow, dim, and narrow. As neutrality is approached, the reflex moves rapidly, becomes exceptionally bright, and completely fills the pupil.',
              workedExample: 'Sluggish, narrow streak ➔ high refractive error (> 3.00D away from neutral).',
            ),
            _LessonStep(
              title: '3. Working Distance Deduction',
              formula: 'Net Rx = Gross Neutralizing Power − Working Distance (D)',
              description:
                  'Neutrality places the far point at the examiner\'s peephole, not infinity. Deduct working distance vergence: at 67 cm deduct -1.50D; at 50 cm deduct -2.00D.',
              workedExample: 'Neutralized at 67 cm with +3.50D ➔ Net Rx = +3.50 − 1.50 = +2.00 DS.',
            ),
            _LessonStep(
              title: '4. Spherocylinders & Scissor Reflex',
              formula: 'Neutralize each principal meridian separately',
              description:
                  'Align streak with the reflex axis. Neutralize the primary meridian with sphere; rotate streak 90° and neutralize remaining motion with minus cylinder. Scissor reflex indicates irregular astigmatism or keratoconus.',
              workedExample: 'Meridian 90° neutralized at +2.00D; Meridian 180° neutralized at +0.50D (at 67cm) ➔ Net Rx: +0.50 / -1.50 x 90.',
            ),
          ],
          clinicalPearl:
              'Always fixate the patient on a non-accommodative distant target (like the 6/60 red/green chart)! If the patient looks at your retinoscope light, their accommodation will fluctuate erratically.',
        );

      case 'instruments_master':
        return _LessonData(
          title: 'Ophthalmic Instruments',
          subtitle: 'Phoropter, Lensometer & Slit Lamp',
          icon: '🛠️',
          summary:
              'Mastery of essential clinical diagnostic hardware: Phoropter auxiliary lenses, manual and automated lensometry (back vertex power & Prentice prism), Keratometry, and Slit Lamp biomicroscopy.',
          exampleRx: null,
          steps: [
            _LessonStep(
              title: '1. Phoropter Auxiliary Dial Mastery',
              formula: 'PH · R · P · WM/RM · RL/GL · ±0.50 · Risley Prism',
              description:
                  'PH = 1.0mm Pinhole; R = Retinoscopy lens (+1.50D/+2.00D); P = Polarizing filter for binocular tests; WM/RM = Maddox rods for heterophoria; RL/GL = Red/Green filters for Worth 4-Dot; Risley prisms measure phorias.',
              workedExample: 'Rotating auxiliary dial to PH immediately tests for organic vs refractive visual reduction.',
            ),
            _LessonStep(
              title: '2. Lensometry & Back Vertex Power',
              formula: 'F\'v = back vertex power | Prism: P = c (cm) × F (D)',
              description:
                  'Measures back surface vertex power (F\'v). Finding optical center: displace reticle to center crosshairs. If the target center is displaced from crosshairs, each ring represents 1Δ of prism by Prentice\'s rule.',
              workedExample: 'A -4.00D lens decentered by 0.5 cm horizontally induces 2.0Δ of horizontal prism.',
            ),
            _LessonStep(
              title: '3. Keratometry & Javal\'s Rule',
              formula: 'D = 337.5 / r (mm) | Rx Cyl = 1.25(K_cyl) − 0.50 x 90',
              description:
                  'Keratometer measures anterior corneal radius r. Javal\'s rule predicts total spectacle astigmatism by accounting for ~0.50D against-the-rule crystalline lenticular astigmatism.',
              workedExample: 'Corneal cyl = -2.00 x 180 ➔ Spectacle cyl ≈ 1.25(-2.00) − (-0.50) = -2.00D x 180.',
            ),
            _LessonStep(
              title: '4. Slit Lamp Illumination Techniques',
              formula: '7 core beams: Diffuse, Parallelepiped, Optical section, etc.',
              description:
                  'Parallelepiped (1-2mm) for 3D depth; Optical section (0.1mm) for corneal thickness; Sclerotic scatter for subtle opacities; Specular reflection for endothelial hex-cells; Conical beam in dark for Tyndall flare in uveitis.',
              workedExample: 'Conical beam reveals floating aqueous flare (protein) and cells in anterior chamber.',
            ),
          ],
          clinicalPearl:
              'When using a lensometer, always focus the eyepiece reticle FIRST against a blank white card with the power drum at zero! Failing to calibrate the eyepiece induces your own refractive error into every reading.',
        );

      default:
        return _LessonData(
          title: 'Optometry Transposition Guide',
          subtitle: 'Core Optical Principles',
          icon: '📖',
          summary:
              'Transposition is the mathematical and optical process of re-expressing a lens power into an alternative equivalent form.',
          exampleRx: const Prescription(sphere: 1.00, cylinder: -1.00, axis: 90),
          steps: [
            _LessonStep(
              title: 'Understanding Principal Meridians',
              formula: 'Two perpendicular focal axes',
              description: 'Every astigmatic lens has two principal meridians separated by 90 degrees.',
              workedExample: 'Axis = meridian with no cyl power.',
            ),
          ],
          clinicalPearl:
              'Always confirm prescriptions with an optical cross before submitting orders to optical surfacing laboratories.',
        );
    }
  }
}

class _LessonData {
  final String title;
  final String subtitle;
  final String icon;
  final String summary;
  final Prescription? exampleRx;
  final List<_LessonStep> steps;
  final String clinicalPearl;

  _LessonData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.summary,
    this.exampleRx,
    required this.steps,
    required this.clinicalPearl,
  });
}

class _LessonStep {
  final String title;
  final String formula;
  final String description;
  final String? workedExample;

  _LessonStep({
    required this.title,
    required this.formula,
    required this.description,
    this.workedExample,
  });
}
