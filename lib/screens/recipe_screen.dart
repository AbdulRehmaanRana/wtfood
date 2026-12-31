import 'package:flutter/material.dart';

import '../main.dart';
import '../models/recipe.dart';
import '../widgets/truck_art_strip.dart';

/// Displays a complete Pakistani recipe in Truck-Art styled cards
/// and lets the user save or unsave it offline using SharedPreferences.
class RecipeScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeScreen({super.key, required this.recipe});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  bool _isSaved = false;
  final Set<int> _checkedIngredients = <int>{};

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  /// Checks SharedPreferences to see if this recipe is already bookmarked.
  Future<void> _checkIfSaved() async {
    final saved = await Recipe.isSaved(widget.recipe);
    if (!mounted) return;
    setState(() {
      _isSaved = saved;
    });
  }

  /// Saves or removes the recipe in local storage and updates the AppBar icon.
  Future<void> _toggleSave() async {
    final isNowSaved = await Recipe.toggleSaved(widget.recipe);
    if (!mounted) return;

    setState(() {
      _isSaved = isNowSaved;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowSaved
              ? 'Recipe saved! You can view it offline anytime.'
              : 'Removed from saved recipes.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return Scaffold(
      backgroundColor: TruckArtColors.creamCanvas,
      appBar: AppBar(
        backgroundColor: TruckArtColors.royalTeal,
        foregroundColor: Colors.white,
        title: const Text(
          'Your Desi Recipe',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _toggleSave,
            tooltip: _isSaved ? 'Remove from Saved' : 'Save Recipe',
            icon: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: TruckArtStrip(height: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dish Name & Meal Type Badge Truck-Art header card.
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: TruckArtColors.royalTeal,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: TruckArtColors.goldenYellow,
                  width: 1.8,
                ),
                boxShadow: TruckArtColors.warmCardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (recipe.mealType.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: TruckArtColors.goldenYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        recipe.mealType,
                        style: const TextStyle(
                          color: TruckArtColors.darkText,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.dishName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Quick Info Row: Prep Time, Cook Time, Servings.
            _TruckArtCard(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.timer_outlined,
                      label: 'Prep Time',
                      value: '${recipe.prepTimeMins} min',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: TruckArtColors.warmBorder,
                  ),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.local_fire_department_outlined,
                      label: 'Cook Time',
                      value: '${recipe.cookTimeMins} min',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: TruckArtColors.warmBorder,
                  ),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.people_outline,
                      label: 'Servings',
                      value: '${recipe.servings}',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Your Ingredients checklist card.
            _TruckArtCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CardHeading(
                    icon: Icons.checklist_rounded,
                    title: 'Your Ingredients',
                  ),
                  const SizedBox(height: 8),
                  if (recipe.ingredientsUsed.isEmpty)
                    const Text('No specific ingredients listed.')
                  else
                    ...List.generate(recipe.ingredientsUsed.length, (index) {
                      final item = recipe.ingredientsUsed[index];
                      final checked = _checkedIngredients.contains(index);
                      return CheckboxListTile(
                        value: checked,
                        activeColor: TruckArtColors.royalTeal,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          item,
                          style: TextStyle(
                            decoration: checked
                                ? TextDecoration.lineThrough
                                : null,
                            color: checked
                                ? TruckArtColors.mutedText
                                : TruckArtColors.darkText,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _checkedIngredients.add(index);
                            } else {
                              _checkedIngredients.remove(index);
                            }
                          });
                        },
                      );
                    }),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Basic Pantry Masalas card.
            _TruckArtCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CardHeading(
                    icon: Icons.spa_outlined,
                    title: 'Basic Pantry Masalas',
                  ),
                  const SizedBox(height: 10),
                  if (recipe.pantryMasalas.isEmpty)
                    const Text('Salt and spices to taste.')
                  else
                    ...recipe.pantryMasalas.map(
                      (masala) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ExcludeSemantics(
                              child: Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(
                                  Icons.circle,
                                  size: 7,
                                  color: TruckArtColors.marigoldOrange,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                masala,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: TruckArtColors.darkText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Cooking Steps numbered card.
            _TruckArtCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CardHeading(
                    icon: Icons.format_list_numbered_rounded,
                    title: 'Cooking Steps',
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(recipe.steps.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: TruckArtColors.royalTeal,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: TruckArtColors.goldenYellow,
                                width: 1.4,
                              ),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              recipe.steps[index],
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.45,
                                color: TruckArtColors.darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Warm marigold-tinted (#FFF4DC with #F4A21A border) Desi Chef Tip card.
            if (recipe.chefTip.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TruckArtColors.chefTipFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: TruckArtColors.goldenYellow,
                    width: 1.5,
                  ),
                  boxShadow: TruckArtColors.warmCardShadow,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        color: TruckArtColors.royalTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Desi Chef Tip',
                            style: TextStyle(
                              color: TruckArtColors.darkText,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            recipe.chefTip,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: TruckArtColors.darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TruckArtCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _TruckArtCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TruckArtColors.warmBorder, width: 1.2),
        boxShadow: TruckArtColors.warmCardShadow,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(icon, color: TruckArtColors.royalTeal, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: TruckArtColors.darkText,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: TruckArtColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CardHeading({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(icon, color: TruckArtColors.royalTeal, size: 20),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: TruckArtColors.royalTeal,
            ),
          ),
        ],
      ),
    );
  }
}
