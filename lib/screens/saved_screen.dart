import 'package:flutter/material.dart';

import '../main.dart';
import '../models/recipe.dart';
import '../widgets/truck_art_strip.dart';
import 'recipe_screen.dart';

/// Offline list of recipes saved in SharedPreferences, styled with the
/// WTFood Pakistani Truck-Art cream canvas and Royal Teal / Gold accents.
class SavedScreen extends StatefulWidget {
  /// Incremented by the parent bottom navigation bar so this screen reloads
  /// whenever the user opens the Saved tab.
  final int refreshTrigger;

  const SavedScreen({super.key, this.refreshTrigger = 0});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<Recipe> _savedRecipes = <Recipe>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  @override
  void didUpdateWidget(covariant SavedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadRecipes();
    }
  }

  /// Reads all saved recipes from local storage (works completely offline).
  Future<void> _loadRecipes() async {
    final recipes = await Recipe.loadSavedRecipes();
    if (!mounted) return;
    setState(() {
      _savedRecipes = recipes;
      _isLoading = false;
    });
  }

  /// Deletes one saved recipe from SharedPreferences and updates the list.
  Future<void> _deleteRecipe(Recipe recipe) async {
    await Recipe.removeSaved(recipe);
    await _loadRecipes();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${recipe.dishName}".'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Opens the tapped recipe and refreshes the list when returning.
  Future<void> _openRecipe(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => RecipeScreen(recipe: recipe),
      ),
    );
    await _loadRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TruckArtColors.creamCanvas,
      appBar: AppBar(
        backgroundColor: TruckArtColors.royalTeal,
        foregroundColor: Colors.white,
        title: const Text(
          'Saved Recipes (Offline)',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: TruckArtStrip(height: 20),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savedRecipes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: TruckArtColors.warmBorder,
                      width: 1.2,
                    ),
                    boxShadow: TruckArtColors.warmCardShadow,
                  ),
                  child: CornerFiligreeDecoration(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Icon(
                              Icons.favorite_border_rounded,
                              size: 58,
                              color: TruckArtColors.hotPink.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'No saved recipes yet!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: TruckArtColors.royalTeal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Generate a Pakistani recipe on the Kitchen tab and tap the bookmark icon to save it for offline viewing.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: TruckArtColors.mutedText,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _savedRecipes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final recipe = _savedRecipes[index];
                final totalMins = recipe.prepTimeMins + recipe.cookTimeMins;

                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: TruckArtColors.warmBorder,
                      width: 1.2,
                    ),
                    boxShadow: TruckArtColors.warmCardShadow,
                  ),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: CornerFiligreeDecoration(
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: ExcludeSemantics(
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: TruckArtColors.chefTipFill,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: TruckArtColors.goldenYellow,
                                width: 1.4,
                              ),
                            ),
                            child: const Icon(
                              Icons.restaurant_rounded,
                              color: TruckArtColors.royalTeal,
                            ),
                          ),
                        ),
                        title: Text(
                          recipe.dishName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: TruckArtColors.darkText,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${recipe.mealType}  •  $totalMins min  •  ${recipe.servings} servings',
                            style: const TextStyle(
                              color: TruckArtColors.mutedText,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: TruckArtColors.deepMaroon,
                          ),
                          tooltip: 'Delete ${recipe.dishName}',
                          onPressed: () => _deleteRecipe(recipe),
                        ),
                        onTap: () => _openRecipe(recipe),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
