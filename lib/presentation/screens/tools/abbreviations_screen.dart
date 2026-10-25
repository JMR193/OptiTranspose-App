import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/clinical_abbreviation.dart';

class AbbreviationsScreen extends StatefulWidget {
  const AbbreviationsScreen({super.key});

  @override
  State<AbbreviationsScreen> createState() => _AbbreviationsScreenState();
}

class _AbbreviationsScreenState extends State<AbbreviationsScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  ClinicalCategory? _selectedCategory;
  bool _isFlashcardMode = false;
  int _currentFlashcardIndex = 0;
  bool _isCardFlipped = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ClinicalAbbreviation> get _filteredList {
    final query = _searchController.text.trim().toLowerCase();
    return ClinicalAbbreviation.masterList.where((item) {
      final matchesCategory = _selectedCategory == null || item.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return item.shortForm.toLowerCase().contains(query) ||
          item.fullName.toLowerCase().contains(query) ||
          item.definition.toLowerCase().contains(query) ||
          item.clinicalPearl.toLowerCase().contains(query);
    }).toList();
  }

  void _copyToClipboard(ClinicalAbbreviation item) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(
      text: '${item.shortForm} - ${item.fullName}\n${item.definition}\nClinical Pearl: ${item.clinicalPearl}',
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "${item.shortForm}" details to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _filteredList;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Clinical Abbreviations',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(_isFlashcardMode ? Icons.list_alt : Icons.flip),
            tooltip: _isFlashcardMode ? 'Switch to Directory' : 'Flashcard Study Mode',
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _isFlashcardMode = !_isFlashcardMode;
                _isCardFlipped = false;
                _currentFlashcardIndex = 0;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surface,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.white12 : Colors.black12,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Field
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {
                    _currentFlashcardIndex = 0;
                    _isCardFlipped = false;
                  }),
                  decoration: InputDecoration(
                    hintText: 'Search short forms, names, or concepts...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),

                // Category Chips Scroll
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: _selectedCategory == null,
                          label: Text('All (${ClinicalAbbreviation.masterList.length})'),
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedCategory = null;
                              _currentFlashcardIndex = 0;
                            });
                          },
                        ),
                      ),
                      ...ClinicalCategory.values.map((cat) {
                        final count = ClinicalAbbreviation.masterList.where((a) => a.category == cat).length;
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: isSelected,
                            avatar: Text(cat.emoji),
                            label: Text('${cat.label} ($count)'),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedCategory = isSelected ? null : cat;
                                _currentFlashcardIndex = 0;
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main View: Directory or Flashcard
          Expanded(
            child: _isFlashcardMode
                ? _buildFlashcardView(filtered, isDark)
                : _buildDirectoryView(filtered, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectoryView(List<ClinicalAbbreviation> items, bool isDark) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              const Text(
                'No clinical short forms match your search.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildAbbreviationCard(item, isDark);
      },
    );
  }

  Widget _buildAbbreviationCard(ClinicalAbbreviation item, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Short Form Badge + Category + Copy
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    item.shortForm,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${item.category.emoji} ${item.category.label}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  tooltip: 'Copy',
                  onPressed: () => _copyToClipboard(item),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Full Latin / Medical Name
            Text(
              item.fullName,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),

            // Definition
            Text(
              item.definition,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),

            // Example Usage
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, size: 14, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Rx / Chart: ${item.example}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Clinical Pearl Box
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.clinicalPearl,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlashcardView(List<ClinicalAbbreviation> items, bool isDark) {
    if (items.isEmpty) {
      return const Center(child: Text('No abbreviations match selected filter.'));
    }

    final currentIndex = _currentFlashcardIndex.clamp(0, items.length - 1);
    final item = items[currentIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Progress & Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Card ${currentIndex + 1} of ${items.length}',
                style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              ),
              Text(
                '${item.category.emoji} ${item.category.label}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Flip Flashcard
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isCardFlipped = !_isCardFlipped);
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Card(
                  key: ValueKey<bool>(_isCardFlipped),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: _isCardFlipped ? AppColors.accent : AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_isCardFlipped) ...[
                          const Icon(Icons.school_outlined, size: 40, color: AppColors.primary),
                          const SizedBox(height: 20),
                          Text(
                            item.shortForm,
                            style: const TextStyle(
                              fontSize: 48,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Tap card to reveal clinical meaning',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ] else ...[
                          Text(
                            item.shortForm,
                            style: const TextStyle(
                              fontSize: 24,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.fullName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                          const Divider(height: 24),
                          Text(
                            item.definition,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14, height: 1.45),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '💡 Pearl: ${item.clinicalPearl}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.warning),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filledTonal(
                icon: const Icon(Icons.arrow_back),
                onPressed: currentIndex > 0
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _currentFlashcardIndex--;
                          _isCardFlipped = false;
                        });
                      }
                    : null,
              ),
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() => _isCardFlipped = !_isCardFlipped);
                },
                icon: const Icon(Icons.flip),
                label: Text(_isCardFlipped ? 'Show Front' : 'Flip Card'),
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.arrow_forward),
                onPressed: currentIndex < items.length - 1
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _currentFlashcardIndex++;
                          _isCardFlipped = false;
                        });
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
