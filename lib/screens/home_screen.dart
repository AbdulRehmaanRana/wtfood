import 'package:flutter/material.dart';

import '../main.dart';
import '../services/gemini_service.dart';
import '../widgets/about_legal_sheet.dart';
import '../widgets/truck_art_strip.dart';
import 'recipe_screen.dart';

/// Metadata for each visual ingredient tile in the 3-column kitchen grid.
class _StapleItem {
  final String emoji;
  final String label;
  final String promptValue;

  const _StapleItem({
    required this.emoji,
    required this.label,
    required this.promptValue,
  });
}

class _MealOption {
  final String displayLabel;
  final String apiValue;

  const _MealOption(this.displayLabel, this.apiValue);
}

class _SpiceOption {
  final String displayLabel;
  final String apiValue;

  const _SpiceOption(this.displayLabel, this.apiValue);
}

/// Pakistani Truck-Art Home screen where users pick kitchen staples,
/// add custom items, choose Meal Type & Spice Level, and generate a desi recipe.
class HomeScreen extends StatefulWidget {
  final VoidCallback? onRecipesChanged;

  const HomeScreen({super.key, this.onRecipesChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 9 default Pakistani kitchen staples shown in the 3x3 visual grid.
  static const List<_StapleItem> _defaultStaples = [
    _StapleItem(emoji: '🥔', label: 'Aloo', promptValue: 'Aloo (Potato)'),
    _StapleItem(emoji: '🧅', label: 'Pyaz', promptValue: 'Pyaz (Onion)'),
    _StapleItem(emoji: '🍅', label: 'Tamatar', promptValue: 'Tamatar (Tomato)'),
    _StapleItem(emoji: '🥚', label: 'Anda', promptValue: 'Anda (Eggs)'),
    _StapleItem(emoji: '🍗', label: 'Chicken', promptValue: 'Chicken'),
    _StapleItem(emoji: '🥣', label: 'Daal', promptValue: 'Daal (Lentils)'),
    _StapleItem(emoji: '🍚', label: 'Chawal', promptValue: 'Chawal (Rice)'),
    _StapleItem(emoji: '🥛', label: 'Dahi', promptValue: 'Dahi (Yogurt)'),
    _StapleItem(emoji: '🌶️', label: 'Hari Mirch', promptValue: 'Hari Mirch'),
  ];

  // 6 extra staples revealed by the "Show more" toggle.
  static const List<_StapleItem> _extraStaples = [
    _StapleItem(
      emoji: '🥩',
      label: 'Keema',
      promptValue: 'Keema (Minced Meat)',
    ),
    _StapleItem(emoji: '🥬', label: 'Palak', promptValue: 'Palak (Spinach)'),
    _StapleItem(emoji: '🫛', label: 'Matar', promptValue: 'Matar (Peas)'),
    _StapleItem(
      emoji: '🫑',
      label: 'Shimla Mirch',
      promptValue: 'Shimla Mirch (Bell Pepper)',
    ),
    _StapleItem(
      emoji: '🧄',
      label: 'Adrak Lehsan',
      promptValue: 'Adrak Lehsan',
    ),
    _StapleItem(emoji: '🍋', label: 'Lemon', promptValue: 'Lemon'),
  ];

  static const List<_MealOption> _mealOptions = [
    _MealOption('🌅 Nashta', 'Nashta'),
    _MealOption('🍛 Lunch', 'Lunch'),
    _MealOption('🍽️ Dinner', 'Dinner'),
    _MealOption('☕ Chai Time', 'Chai Time'),
  ];

  static const List<_SpiceOption> _spiceOptions = [
    _SpiceOption('Mild 🌶️', 'Mild'),
    _SpiceOption('Medium 🌶️🌶️', 'Medium'),
    _SpiceOption('Tez 🌶️🌶️🌶️', 'Tez (Spicy)'),
  ];

  // Stores selected staple promptValues.
  final Set<String> _selectedStaples = <String>{};
  final List<String> _customIngredients = <String>[];
  final TextEditingController _customController = TextEditingController();
  final FocusNode _customFocusNode = FocusNode();

  bool _showMoreStaples = false;
  String _selectedMealApiValue = 'Nashta';
  String _selectedSpiceApiValue = 'Medium';
  bool _isLoading = false;

  @override
  void dispose() {
    _customController.dispose();
    _customFocusNode.dispose();
    super.dispose();
  }

  /// Combines selected grid staples and user-typed custom ingredients.
  List<String> get _allSelectedIngredients => [
    ..._selectedStaples,
    ..._customIngredients,
  ];

  /// Adds a custom ingredient typed in the search/add TextField.
  void _addCustomIngredient({bool unfocusAfterSubmit = false}) {
    final text = _customController.text.trim();
    if (text.isEmpty) {
      if (unfocusAfterSubmit) {
        _customFocusNode.unfocus();
      }
      return;
    }

    final lower = text.toLowerCase();
    final allStaples = [..._defaultStaples, ..._extraStaples];
    final matchingStaple = allStaples.where(
      (s) =>
          s.label.toLowerCase() == lower ||
          s.promptValue.toLowerCase() == lower,
    );

    final alreadyExists =
        _customIngredients.any((item) => item.toLowerCase() == lower) ||
        matchingStaple.any((s) => _selectedStaples.contains(s.promptValue));

    if (alreadyExists) {
      _customController.clear();
      if (unfocusAfterSubmit) {
        _customFocusNode.unfocus();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$text" is already in your ingredient list.')),
      );
      return;
    }

    setState(() {
      _customIngredients.add(text);
      _customController.clear();
    });

    if (unfocusAfterSubmit) {
      _customFocusNode.unfocus();
    }
  }

  /// Validates input, calls GeminiService, and navigates to RecipeScreen.
  Future<void> _generateRecipe() async {
    final ingredients = _allSelectedIngredients;

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or add at least 1 ingredient first!'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final recipe = await GeminiService.generateRecipe(
        ingredients: ingredients,
        mealType: _selectedMealApiValue,
        spiceLevel: _selectedSpiceApiValue,
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => RecipeScreen(recipe: recipe),
        ),
      );

      widget.onRecipesChanged?.call();
    } on GeminiException catch (e) {
      if (!mounted) return;
      _showErrorDialog(title: e.title, message: e.message);
    } catch (_) {
      if (!mounted) return;
      _showErrorDialog(
        title: 'Unexpected Error',
        message:
            'Something went wrong while generating your recipe. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog({required String title, required String message}) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TruckArtColors.creamCanvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: TruckArtColors.goldenYellow,
            width: 1.5,
          ),
        ),
        title: Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.info_outline_rounded,
                color: TruckArtColors.royalTeal,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: TruckArtColors.darkText,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: TruckArtColors.darkText),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSelected = _allSelectedIngredients.length;
    final visibleStaples = [
      ..._defaultStaples,
      if (_showMoreStaples) ..._extraStaples,
    ];

    return Scaffold(
      backgroundColor: TruckArtColors.creamCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 4-Layer Pakistani Truck-Art decorative border strip (64px).
              const TruckArtStrip(height: 64),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Centered "WTFood" wordmark + italic "Aaj Kya Pakayein?"
                    // with top-right "About & Privacy" info button.
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Semantics(
                          header: true,
                          child: const Column(
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  WordmarkFloralFlourish(),
                                  SizedBox(width: 4),
                                  Text(
                                    'WTFood',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: TruckArtColors.royalTeal,
                                      letterSpacing: -0.4,
                                      height: 1.05,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  WordmarkFloralFlourish(mirrored: true),
                                ],
                              ),
                              SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ExcludeSemantics(
                                    child: Icon(
                                      Icons.auto_awesome,
                                      size: 13,
                                      color: TruckArtColors.goldenYellow,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Aaj Kya Pakayein?',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      color: TruckArtColors.darkText,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  ExcludeSemantics(
                                    child: Icon(
                                      Icons.auto_awesome,
                                      size: 13,
                                      color: TruckArtColors.goldenYellow,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: IconButton(
                            icon: const Icon(Icons.info_outline),
                            color: TruckArtColors.royalTeal,
                            tooltip: 'About & Privacy',
                            onPressed: () {
                              AboutLegalSheet.show(
                                context,
                                onRecipesCleared: widget.onRecipesChanged,
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Section 1: 3-Column Visual Ingredient Grid.
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: const Text(
                              "What's in your kitchen?",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: TruckArtColors.darkText,
                              ),
                            ),
                          ),
                        ),
                        if (totalSelected > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: TruckArtColors.royalTeal.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$totalSelected selected',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: TruckArtColors.royalTeal,
                              ),
                            ),
                          ),
                          if (!_isLoading) ...[
                            const SizedBox(width: 4),
                            Semantics(
                              button: true,
                              label: 'Clear all selected ingredients',
                              child: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedStaples.clear();
                                    _customIngredients.clear();
                                  });
                                },
                                // Deep Maroon (#6E0D1B) on Cream (#FAF6EE) = 11.22:1 contrast.
                                style: TextButton.styleFrom(
                                  foregroundColor: TruckArtColors.deepMaroon,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: const Size(44, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.08,
                      children: visibleStaples.map((staple) {
                        final isSelected = _selectedStaples.contains(
                          staple.promptValue,
                        );
                        return _IngredientGridCard(
                          staple: staple,
                          isSelected: isSelected,
                          enabled: !_isLoading,
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedStaples.remove(staple.promptValue);
                              } else {
                                _selectedStaples.add(staple.promptValue);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),

                    // "Show more" / "Show less" toggle for the 6 extra staples.
                    Align(
                      alignment: Alignment.center,
                      child: Semantics(
                        button: true,
                        label: _showMoreStaples
                            ? 'Show fewer kitchen ingredients'
                            : 'Show 6 more kitchen ingredients',
                        child: TextButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _showMoreStaples = !_showMoreStaples;
                                  });
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: TruckArtColors.royalTeal,
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: Icon(
                            _showMoreStaples
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 20,
                          ),
                          label: Text(
                            _showMoreStaples ? 'Show less' : 'Show more',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Section 2: Add Extra Ingredients Bar (keyboard & screen-reader friendly).
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: TruckArtColors.warmBorder,
                          width: 1.2,
                        ),
                        boxShadow: TruckArtColors.warmCardShadow,
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 4),
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.search_rounded,
                              color: TruckArtColors.mutedText,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _customController,
                              focusNode: _customFocusNode,
                              enabled: !_isLoading,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _addCustomIngredient(
                                unfocusAfterSubmit: true,
                              ),
                              style: const TextStyle(
                                color: TruckArtColors.darkText,
                                fontSize: 14.5,
                              ),
                              decoration: const InputDecoration(
                                hintText: '+ Add extra ingredients...',
                                labelText: null,
                                isDense: true,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Add custom ingredient',
                            child: FilledButton(
                              onPressed: _isLoading
                                  ? null
                                  : _addCustomIngredient,
                              style: FilledButton.styleFrom(
                                backgroundColor: TruckArtColors.royalTeal,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(48, 36),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_customIngredients.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _customIngredients.map((item) {
                          return InputChip(
                            label: Text(
                              item,
                              style: const TextStyle(
                                color: TruckArtColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            deleteButtonTooltipMessage: 'Remove $item',
                            backgroundColor: TruckArtColors.chefTipFill,
                            deleteIconColor: TruckArtColors.deepMaroon,
                            side: const BorderSide(
                              color: TruckArtColors.goldenYellow,
                            ),
                            onDeleted: _isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _customIngredients.remove(item);
                                    });
                                  },
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Section 3: Meal Type Rounded Pills.
                    Semantics(
                      header: true,
                      child: const Text(
                        'Meal Type',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: TruckArtColors.darkText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _mealOptions.map((option) {
                          final isActive =
                              _selectedMealApiValue == option.apiValue;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Semantics(
                              button: true,
                              selected: isActive,
                              enabled: !_isLoading,
                              label:
                                  'Meal type ${option.apiValue}, ${isActive ? "selected" : "unselected"}',
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: _isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _selectedMealApiValue =
                                                option.apiValue;
                                          });
                                        },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? TruckArtColors.goldenYellow
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isActive
                                            ? TruckArtColors.royalTeal
                                            : TruckArtColors.warmBorder,
                                        width: isActive ? 1.8 : 1.2,
                                      ),
                                      boxShadow: isActive
                                          ? TruckArtColors.warmCardShadow
                                          : null,
                                    ),
                                    child: Text(
                                      option.displayLabel,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: isActive
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: TruckArtColors.darkText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Section 4: 3-Segment Spice Level Bar (keyboard Tab/Enter accessible).
                    Semantics(
                      header: true,
                      child: const Text(
                        'Spice Level',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: TruckArtColors.darkText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: TruckArtColors.warmBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Row(
                          children: List.generate(_spiceOptions.length, (
                            index,
                          ) {
                            final option = _spiceOptions[index];
                            final isActive =
                                _selectedSpiceApiValue == option.apiValue;

                            final BorderRadius segmentRadius = index == 0
                                ? const BorderRadius.horizontal(
                                    left: Radius.circular(10.5),
                                  )
                                : index == _spiceOptions.length - 1
                                ? const BorderRadius.horizontal(
                                    right: Radius.circular(10.5),
                                  )
                                : BorderRadius.zero;

                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: isActive,
                                enabled: !_isLoading,
                                label:
                                    'Spice level ${option.apiValue}, ${isActive ? "selected" : "unselected"}',
                                child: InkWell(
                                  borderRadius: segmentRadius,
                                  onTap: _isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _selectedSpiceApiValue =
                                                option.apiValue;
                                          });
                                        },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? TruckArtColors.goldenYellow
                                          : Colors.transparent,
                                      borderRadius: isActive
                                          ? segmentRadius
                                          : BorderRadius.zero,
                                      border: isActive
                                          ? Border.all(
                                              color: TruckArtColors.royalTeal,
                                              width: 2,
                                            )
                                          : (index > 0
                                                ? const Border(
                                                    left: BorderSide(
                                                      color: TruckArtColors
                                                          .warmBorder,
                                                    ),
                                                  )
                                                : null),
                                    ),
                                    child: Text(
                                      option.displayLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isActive
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: TruckArtColors.darkText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section 5: Truck-Art Styled CTA Button.
                    TruckArtCtaButton(
                      label: 'Generate Recipe ✨',
                      isLoading: _isLoading,
                      onPressed: _generateRecipe,
                    ),

                    const SizedBox(height: 10),
                    const Text(
                      'Basic masalas (namak, haldi, mirch, zeera, oil) are assumed in your kitchen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: TruckArtColors.mutedText,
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
}

/// Single visual ingredient card inside the 3-column kitchen grid.
class _IngredientGridCard extends StatelessWidget {
  final _StapleItem staple;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  const _IngredientGridCard({
    required this.staple,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label:
          '${staple.promptValue}, ${isSelected ? "selected" : "not selected"}',
      child: Tooltip(
        message: '${isSelected ? "Remove" : "Select"} ${staple.promptValue}',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: isSelected ? TruckArtColors.softTealTint : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? TruckArtColors.royalTeal
                  : TruckArtColors.warmBorder,
              width: isSelected ? 2.0 : 1.2,
            ),
            boxShadow: TruckArtColors.warmCardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: enabled ? onTap : null,
              child: CornerFiligreeDecoration(
                child: Stack(
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Text(
                                staple.emoji,
                                style: const TextStyle(
                                  fontSize: 30,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              staple.label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: TruckArtColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Positioned(
                        top: 6,
                        right: 6,
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.check_circle,
                            size: 19,
                            color: TruckArtColors.checkGreen,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
