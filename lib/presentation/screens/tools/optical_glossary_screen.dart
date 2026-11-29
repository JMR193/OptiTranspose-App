import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/bouncing_tap_widget.dart';

class OpticalGlossaryItem {
  final String term;
  final String pronunciation;
  final String category; // 'Prescription', 'Lens Optics', 'Refraction', 'Anatomy & Clinical'
  final String definition;
  final String? formula;
  final String clinicalSignificance;

  const OpticalGlossaryItem({
    required this.term,
    required this.pronunciation,
    required this.category,
    required this.definition,
    this.formula,
    required this.clinicalSignificance,
  });
}

class OpticalGlossaryScreen extends StatefulWidget {
  const OpticalGlossaryScreen({super.key});

  @override
  State<OpticalGlossaryScreen> createState() => _OpticalGlossaryScreenState();
}

class _OpticalGlossaryScreenState extends State<OpticalGlossaryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const _categories = [
    'All',
    'Prescription',
    'Lens Optics',
    'Refraction',
    'Anatomy & Clinical',
  ];

  static const List<OpticalGlossaryItem> _glossaryItems = [
    OpticalGlossaryItem(
      term: 'OD (Oculus Dexter)',
      pronunciation: 'OH-kyoo-lus DEK-ster',
      category: 'Prescription',
      definition: 'Latin medical abbreviation for the patient\'s right eye. Standard clinical notation used worldwide.',
      clinicalSignificance: 'Always listed as the top or first row on spectacle and contact lens prescriptions.',
    ),
    OpticalGlossaryItem(
      term: 'OS (Oculus Sinister)',
      pronunciation: 'OH-kyoo-lus si-NIS-ter',
      category: 'Prescription',
      definition: 'Latin medical abbreviation for the patient\'s left eye.',
      clinicalSignificance: 'Listed below or after the OD row on clinical charts to prevent dispensing errors.',
    ),
    OpticalGlossaryItem(
      term: 'OU (Oculi Uterque / Unitas)',
      pronunciation: 'OH-kyoo-lye oo-TER-kway',
      category: 'Prescription',
      definition: 'Latin medical abbreviation meaning "both eyes" or "each eye".',
      clinicalSignificance: 'Used when a power, pupillary distance, or medication applies equally to both eyes.',
    ),
    OpticalGlossaryItem(
      term: 'Sphere (SPH / DS)',
      pronunciation: 'SFEER',
      category: 'Prescription',
      definition: 'The primary dioptric power that refracts light equally in all 360° meridians.',
      formula: 'D = 1 / f (f in metres)',
      clinicalSignificance: 'A minus sign (−) corrects myopia (nearsightedness); a plus sign (+) corrects hyperopia (farsightedness) or aphakia.',
    ),
    OpticalGlossaryItem(
      term: 'Cylinder (CYL / DC)',
      pronunciation: 'SIL-in-der',
      category: 'Prescription',
      definition: 'Astigmatic lens power with zero refractive effect along its axis and maximum power 90° away.',
      formula: 'F(θ) = F_sph + F_cyl · sin²(θ − axis)',
      clinicalSignificance: 'Corrects asymmetric corneal or crystalline toricity. Ophthalmologists traditionally write plus cylinder; optometrists and labs surface in minus cylinder.',
    ),
    OpticalGlossaryItem(
      term: 'Axis',
      pronunciation: 'AK-sis',
      category: 'Prescription',
      definition: 'The meridian of zero cylindrical correction, oriented on the international 1° to 180° TABO scale.',
      clinicalSignificance: 'Specifies the alignment of toric correction. 0° is normalized to 180°. 90° is vertical; 180° is horizontal.',
    ),
    OpticalGlossaryItem(
      term: 'Near Add (ADD)',
      pronunciation: 'AD',
      category: 'Prescription',
      definition: 'The additional plus sphere power added to the distance prescription to restore comfortable near reading vision.',
      formula: 'Near SPH = Distance SPH + ADD',
      clinicalSignificance: 'Prescribed for presbyopia (typically beginning at age 40–45). Cylinder power and axis remain identical for near.',
    ),
    OpticalGlossaryItem(
      term: 'Pupillary Distance (PD)',
      pronunciation: 'PYOO-pi-ler-ee DIS-tens',
      category: 'Prescription',
      definition: 'The anatomical distance between the visual centers of the pupils, measured in millimetres.',
      clinicalSignificance: 'Critical for optical center (OC) lens positioning. Incorrect PD induces unwanted Prentice prism, causing asthenopia or diplopia.',
    ),
    OpticalGlossaryItem(
      term: 'Prism & Base',
      pronunciation: 'PRIZ-um',
      category: 'Prescription',
      definition: 'Optical wedge that deviates light toward its base, displacing the perceived image toward its apex.',
      formula: 'Δ = c × F (Prentice\'s Rule)',
      clinicalSignificance: 'Prescribed for binocular strabismus, cranial nerve palsies, or decompensated phorias. Base directions: Base In (BI), Base Out (BO), Base Up (BU), Base Down (BD).',
    ),
    OpticalGlossaryItem(
      term: 'Simple Transposition',
      pronunciation: 'TRANS-poh-zish-un',
      category: 'Lens Optics',
      definition: 'The mathematical conversion between plus-cylinder and minus-cylinder notation without changing lens power.',
      formula: 'Sph\' = Sph + Cyl,  Cyl\' = −Cyl,  Axis\' = Axis ± 90°',
      clinicalSignificance: 'Enables ophthalmic labs to surface lenses on standard concave back-toric tools while reading plus-cylinder exam charts.',
    ),
    OpticalGlossaryItem(
      term: 'Spherical Equivalent (SE)',
      pronunciation: 'SFER-ik-ul ee-KWIV-uh-lunt',
      category: 'Lens Optics',
      definition: 'The single spherical power that collapses the astigmatic interval and places the circle of least confusion on the retina.',
      formula: 'SE = Sphere + (Cylinder / 2)',
      clinicalSignificance: 'Used for fitting spherical soft contact lenses, choosing IOL powers, or prescribing swimming goggles when toric options are unavailable.',
    ),
    OpticalGlossaryItem(
      term: 'Back Vertex Distance (BVD)',
      pronunciation: 'VER-teks DIS-tens',
      category: 'Lens Optics',
      definition: 'The distance in millimetres between the posterior ocular surface of a spectacle lens and the anterior apex of the cornea.',
      formula: 'F_cl = F_spec / (1 − d · F_spec)',
      clinicalSignificance: 'As lenses move closer to the eye (spectacles → contact lenses), minus lenses require LESS minus, while plus lenses require MORE plus. Significant for powers > ±4.00 D.',
    ),
    OpticalGlossaryItem(
      term: 'Optical Cross',
      pronunciation: 'OP-tik-ul KROS',
      category: 'Lens Optics',
      definition: 'A 2D diagram representing the two principal orthogonal meridians (90° apart) of a spherocylindrical lens.',
      clinicalSignificance: 'Visualizes exact refractive power along each meridian. Power along cylinder axis = Sphere; power 90° away = Sphere + Cylinder.',
    ),
    OpticalGlossaryItem(
      term: 'Conoid of Sturm',
      pronunciation: 'KOH-noyd ov STOORM',
      category: 'Refraction',
      definition: 'The 3D bundle of light rays formed behind an astigmatic lens, bounded by two focal lines and the circle of least confusion.',
      clinicalSignificance: 'Explains the 5 clinical astigmatism classes: Simple Myopic (SMA), Compound Myopic (CMA), Mixed (MA), Simple Hyperopic (SHA), Compound Hyperopic (CHA).',
    ),
    OpticalGlossaryItem(
      term: 'Circle of Least Confusion (CLC)',
      pronunciation: 'SUR-kul ov LEEST kun-FYOO-zhun',
      category: 'Refraction',
      definition: 'The dioptric midpoint within the Conoid of Sturm where the astigmatic blur ellipse becomes circular with minimum blur diameter.',
      formula: 'CLC Diopters = Sph + (Cyl / 2)',
      clinicalSignificance: 'The target plane positioned on the retina when calculating spherical equivalent.',
    ),
    OpticalGlossaryItem(
      term: 'With-The-Rule (WTR) Astigmatism',
      pronunciation: 'with-thuh-ROOL',
      category: 'Refraction',
      definition: 'Astigmatism where the vertical corneal meridian is steepest (minus cylinder axis 180° ± 30°).',
      clinicalSignificance: 'Most common in young adults and children. Cornea is curved like an American football lying on its side.',
    ),
    OpticalGlossaryItem(
      term: 'Against-The-Rule (ATR) Astigmatism',
      pronunciation: 'uh-GENST-thuh-ROOL',
      category: 'Refraction',
      definition: 'Astigmatism where the horizontal corneal meridian is steepest (minus cylinder axis 90° ± 30°).',
      clinicalSignificance: 'Common in elderly patients due to progressive lid flaccidity and physiological crystalline lens changes.',
    ),
    OpticalGlossaryItem(
      term: 'Oblique Astigmatism',
      pronunciation: 'oh-BLEEK',
      category: 'Refraction',
      definition: 'Astigmatism where the principal meridians lie between 31°–59° or 121°–149°.',
      clinicalSignificance: 'Causes diagonal blur and spatial distortion. Requires high precision in frame alignment and lab edging.',
    ),
    OpticalGlossaryItem(
      term: 'Prentice\'s Rule',
      pronunciation: 'PREN-tis',
      category: 'Lens Optics',
      definition: 'Fundamental law of ophthalmic dispensing calculating the prismatic effect induced by decentering a lens.',
      formula: 'Δ = c × F  (c in cm, F in Diopters)',
      clinicalSignificance: 'Moving a plus lens out induces Base Out; moving a minus lens out induces Base In. Used to diagnose dispensing induced phorias.',
    ),
    OpticalGlossaryItem(
      term: 'ANSI Z80.1 (2020)',
      pronunciation: 'AN-see ZEE-ay-tee',
      category: 'Lens Optics',
      definition: 'The American National Standard for Prescription Ophthalmic Lenses governing fabrication tolerances.',
      clinicalSignificance: 'Establishes legal passing tolerances: Sphere ±0.13 D, Cylinder ±0.13 D to ±0.15 D, and Axis tolerance scaled from ±14° (≤0.25 D) down to ±2° (>1.50 D).',
    ),
    OpticalGlossaryItem(
      term: 'Keratometry (K Readings)',
      pronunciation: 'kair-uh-TOM-uh-tree',
      category: 'Anatomy & Clinical',
      definition: 'Measurement of the anterior corneal curvature radius and power along two principal orthogonal meridians.',
      formula: 'r (mm) = 337.5 / K (Diopters)',
      clinicalSignificance: 'Essential for contact lens fitting, IOL calculation, and early detection of keratoconus (steep K > 47 D or inter-eye asymmetry > 1.00 D).',
    ),
    OpticalGlossaryItem(
      term: 'Javal\'s Rule',
      pronunciation: 'zhah-VAHLZ rool',
      category: 'Anatomy & Clinical',
      definition: 'Empirical formula predicting total spectacle refractive astigmatism from corneal keratometry readings.',
      formula: 'Total Cyl = 1.25 × ΔK − 0.50 D ATR',
      clinicalSignificance: 'Accounts for the crystalline lens generating ~0.50 D of physiological Against-The-Rule astigmatism.',
    ),
    OpticalGlossaryItem(
      term: 'AC/A Ratio',
      pronunciation: 'AY-SEE to AY ray-shee-oh',
      category: 'Anatomy & Clinical',
      definition: 'Accommodative Convergence to Accommodation ratio — prism diopters of convergence stimulated per diopter of accommodation.',
      formula: 'AC/A = IPD + (Near Phoria − Dist Phoria) / 2.50',
      clinicalSignificance: 'Normal is 4:1 to 6:1. High AC/A causes convergence excess esotropia; low AC/A causes convergence insufficiency.',
    ),
    OpticalGlossaryItem(
      term: 'Hofstetter\'s Amplitude Formulas',
      pronunciation: 'HOF-stet-er',
      category: 'Anatomy & Clinical',
      definition: 'Empirical normative age-related formulas for human accommodative amplitude.',
      formula: 'Expected = 18.5 − (0.30 × Age),  Minimum = 15 − (0.25 × Age)',
      clinicalSignificance: 'Quantifies accommodative decline leading to presbyopia. Amplitudes below minimum indicate accommodative insufficiency.',
    ),
    OpticalGlossaryItem(
      term: 'Abbe Value (ν)',
      pronunciation: 'AH-bay VAL-yoo',
      category: 'Lens Optics',
      definition: 'Constringence number measuring chromatic dispersion of an optical material.',
      formula: 'ν = (n_d − 1) / (n_F − n_C)',
      clinicalSignificance: 'Higher Abbe (CR-39: 58, Crown Glass: 59) has minimal chromatic aberration. Lower Abbe (Polycarbonate: 30) causes colored fringing on high-contrast edges.',
    ),
    OpticalGlossaryItem(
      term: 'Base Curve (BC)',
      pronunciation: 'BAYS kurv',
      category: 'Lens Optics',
      definition: 'The reference spherical curvature of an ophthalmic lens blank, typically the front convex surface (standard +6.00 D tool).',
      clinicalSignificance: 'Dictates the peripheral aberrations, sag depth, and cosmetic bulge of the final edged spectacle lens.',
    ),
    OpticalGlossaryItem(
      term: 'Pantoscopic Tilt',
      pronunciation: 'pan-tuh-SKOP-ik tilt',
      category: 'Lens Optics',
      definition: 'The vertical forward angle of the spectacle frame front relative to the face (standard 8°–12°).',
      formula: 'F_cyl_induced = F × tan²(tilt)',
      clinicalSignificance: 'Tilting a spherical lens induces cylinder parallel to the tilt axis. Proper fitting requires lowering optical center by 1 mm for every 2° of pantoscopic tilt.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Optical Guide & Glossary',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'How to Read Eye Rx', icon: Icon(Icons.receipt_long_outlined, size: 20)),
            Tab(text: 'Optical Glossary (A–Z)', icon: Icon(Icons.menu_book_outlined, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHowToReadRxTab(isDark),
          _buildGlossaryTab(isDark),
        ],
      ),
    );
  }

  // ── Tab 1: How to Read an Eye Prescription ────────────────────────────────
  Widget _buildHowToReadRxTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeroBanner(
          title: 'How to Read an Eye Prescription',
          subtitle: 'A clinical guide to abbreviations, signs, and values for students and opticians',
          icon: Icons.visibility_outlined,
          color: AppColors.primary,
        ),
        const SizedBox(height: 16),
        _buildRxSampleCard(isDark),
        const SizedBox(height: 16),
        _buildRxSection(
          title: '1. Eye Designations (OD, OS, OU)',
          icon: Icons.remove_red_eye_outlined,
          color: AppColors.primary,
          isDark: isDark,
          content: [
            _buildRxTermRow('OD', 'Oculus Dexter', 'Right Eye. Always written first or on the top row.'),
            _buildRxTermRow('OS', 'Oculus Sinister', 'Left Eye. Always written second or below OD.'),
            _buildRxTermRow('OU', 'Oculi Uterque', 'Both eyes. Used when measurements apply equally to both.'),
          ],
        ),
        const SizedBox(height: 14),
        _buildRxSection(
          title: '2. Refractive Parameters (SPH, CYL, AXIS)',
          icon: Icons.tune_rounded,
          color: AppColors.accent,
          isDark: isDark,
          content: [
            _buildRxTermRow('SPH', 'Sphere Power', 'Power needed for nearsightedness (−) or farsightedness (+). Measured in 0.25 Diopter increments. "Plano" or "0.00" means zero spherical power.'),
            _buildRxTermRow('CYL', 'Cylinder Power', 'Lens power to correct astigmatism (corneal ovalness). Can be written as plus (+) or minus (−). Zero cylinder means the eye is spherical.'),
            _buildRxTermRow('AXIS', 'Astigmatic Angle', 'Integer between 1° and 180° indicating the orientation of the cylinder lens. 90° is vertical; 180° is horizontal. Does NOT indicate vision quality.'),
          ],
        ),
        const SizedBox(height: 14),
        _buildRxSection(
          title: '3. Reading & Presbyopia (ADD, INTERMEDIATE)',
          icon: Icons.menu_book_outlined,
          color: AppColors.xpGold,
          isDark: isDark,
          content: [
            _buildRxTermRow('ADD', 'Reading Addition', 'Additional plus magnification added to the distance prescription for reading at 40 cm. Prescribed for presbyopia (ages 40+), typically ranging from +0.75 to +2.75 D.'),
            _buildRxTermRow('INT', 'Intermediate Add', 'Power for arm\'s length viewing (computer monitor / dashboard), typically ADD ÷ 2 (50% of near add).'),
            _buildRxTermRow('Near Rx', 'Computed Reading Rx', 'Near SPH = Distance SPH + ADD. The cylinder power and axis stay identical for near.'),
          ],
        ),
        const SizedBox(height: 14),
        _buildRxSection(
          title: '4. Alignment & Centration (PRISM, BASE, PD)',
          icon: Icons.straighten_outlined,
          color: AppColors.success,
          isDark: isDark,
          content: [
            _buildRxTermRow('PRISM (Δ)', 'Prismatic Deviation', 'Special optical displacement prescribed for eye muscle imbalance, strabismus, or double vision (diplopia).'),
            _buildRxTermRow('BASE', 'Prism Direction', 'Indicates the thick edge of the prism: Base In (BI), Base Out (BO), Base Up (BU), or Base Down (BD).'),
            _buildRxTermRow('PD', 'Pupillary Distance', 'Distance in millimetres between pupil centers. Essential for optical center (OC) lens alignment to prevent induced prism (Prentice\'s Rule).'),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3))),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.calculate_outlined, color: AppColors.primary, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ready to Transpose a Prescription?', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text('Switch between plus and minus cylinder notations with live optical cross proofs.', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: isDark ? Colors.white70 : Colors.black87)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/calculator'),
                  child: const Text('Open Tool →', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildRxSampleCard(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.assignment_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text('Standard Clinical Rx Format Example', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 14),
            Table(
              border: TableBorder.all(color: isDark ? Colors.white12 : Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              columnWidths: const {
                0: FlexColumnWidth(1.2),
                1: FlexColumnWidth(1.6),
                2: FlexColumnWidth(1.6),
                3: FlexColumnWidth(1.4),
                4: FlexColumnWidth(1.5),
                5: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100),
                  children: const [
                    _TableHeader('Eye'),
                    _TableHeader('SPH'),
                    _TableHeader('CYL'),
                    _TableHeader('AXIS'),
                    _TableHeader('ADD'),
                    _TableHeader('VA'),
                  ],
                ),
                const TableRow(
                  children: [
                    _TableCell('OD', isBold: true, color: Color(0xFF4CC9F0)),
                    _TableCell('+2.00 D'),
                    _TableCell('-1.25 D'),
                    _TableCell('90°'),
                    _TableCell('+2.00 D'),
                    _TableCell('6/6 (20/20)'),
                  ],
                ),
                const TableRow(
                  children: [
                    _TableCell('OS', isBold: true, color: Color(0xFFB5179E)),
                    _TableCell('+1.50 D'),
                    _TableCell('-0.75 D'),
                    _TableCell('85°'),
                    _TableCell('+2.00 D'),
                    _TableCell('6/6 (20/20)'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Interpretation: Right eye has hyperopic astigmatism with 1.25 D cylinder at 90°; Left eye has hyperopic astigmatism with 0.75 D cylinder at 85°. Both eyes have +2.00 D near reading addition for presbyopia.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: isDark ? Colors.white60 : Colors.black54, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRxSection({
    required String title,
    required IconData icon,
    required Color color,
    required bool isDark,
    required List<Widget> content,
  }) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            ...content,
          ],
        ),
      ),
    );
  }

  Widget _buildRxTermRow(String term, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              term,
              style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 12.5)),
                Text(desc, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, color: Colors.grey, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 2: Optical Glossary (A–Z) ─────────────────────────────────────────
  Widget _buildGlossaryTab(bool isDark) {
    final filtered = _glossaryItems.where((item) {
      final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item.term.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.definition.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.clinicalSignificance.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search 30+ optical terms, laws, formulas...',
              hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat, style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _selectedCategory = cat),
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text('No optical terms match "$_searchQuery"', style: const TextStyle(fontFamily: 'Poppins', color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, idx) => _buildGlossaryCard(filtered[idx], isDark),
                ),
        ),
      ],
    );
  }

  Widget _buildGlossaryCard(OpticalGlossaryItem item, bool isDark) {
    return Card(
      elevation: isDark ? 0 : 1.5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                item.term,
                style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.category,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
            ),
          ],
        ),
        subtitle: Text(
          item.definition,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.grey),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Divider(color: isDark ? Colors.white12 : Colors.grey.shade200),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.volume_up_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                item.pronunciation,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, fontStyle: FontStyle.italic, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.definition,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12.5, height: 1.45),
          ),
          if (item.formula != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.black26 : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Text(
                'Formula: ${item.formula}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.medical_services_outlined, size: 16, color: AppColors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Clinical Relevance: ${item.clinicalSignificance}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, color: AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isBold;
  final Color? color;

  const _TableCell(this.text, {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          fontSize: 11,
          color: color,
        ),
      ),
    );
  }
}
