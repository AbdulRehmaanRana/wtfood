import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents one Pakistani recipe returned by the Gemini API
/// and stored locally in SharedPreferences for offline viewing.
class Recipe {
  final bool isValid;
  final String errorMessage;
  final String dishName;
  final String mealType;
  final int prepTimeMins;
  final int cookTimeMins;
  final int servings;
  final List<String> ingredientsUsed;
  final List<String> pantryMasalas;
  final List<String> steps;
  final String chefTip;

  const Recipe({
    required this.isValid,
    required this.errorMessage,
    required this.dishName,
    required this.mealType,
    required this.prepTimeMins,
    required this.cookTimeMins,
    required this.servings,
    required this.ingredientsUsed,
    required this.pantryMasalas,
    required this.steps,
    required this.chefTip,
  });

  /// A simple unique key used to check whether this recipe is already saved.
  String get storageId =>
      '${dishName.trim().toLowerCase()}|${mealType.trim().toLowerCase()}';

  /// Converts a JSON map (from Gemini API or SharedPreferences) into a Recipe object.
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      isValid: json['is_valid'] == true,
      errorMessage: (json['error_message'] ?? '').toString().trim(),
      dishName: (json['dish_name'] ?? '').toString().trim(),
      mealType: (json['meal_type'] ?? '').toString().trim(),
      prepTimeMins: _parseInt(json['prep_time_mins']),
      cookTimeMins: _parseInt(json['cook_time_mins']),
      servings: _parseInt(json['servings'], fallback: 2),
      ingredientsUsed: _parseStringList(json['ingredients_used']),
      pantryMasalas: _parseStringList(json['pantry_masalas']),
      steps: _parseStringList(json['steps']),
      chefTip: (json['chef_tip'] ?? '').toString().trim(),
    );
  }

  /// Converts this Recipe object back into a JSON map for local storage.
  Map<String, dynamic> toJson() {
    return {
      'is_valid': isValid,
      'error_message': errorMessage,
      'dish_name': dishName,
      'meal_type': mealType,
      'prep_time_mins': prepTimeMins,
      'cook_time_mins': cookTimeMins,
      'servings': servings,
      'ingredients_used': ingredientsUsed,
      'pantry_masalas': pantryMasalas,
      'steps': steps,
      'chef_tip': chefTip,
    };
  }

  /// Safely parses a JSON number (int, double, or numeric String) to an int.
  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  /// Safely parses a JSON array into a clean `List<String>`.
  static List<String> _parseStringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Local Storage Helpers (SharedPreferences - works 100% offline)
  // ---------------------------------------------------------------------------

  /// Key used to store the list of saved recipes in SharedPreferences.
  static const String _storageKey = 'saved_pakistani_recipes';

  /// Loads all saved recipes from the device's local storage.
  static Future<List<Recipe>> loadSavedRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? <String>[];

    final recipes = <Recipe>[];
    for (final jsonString in rawList) {
      try {
        final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
        recipes.add(Recipe.fromJson(decoded));
      } catch (_) {
        // Skip any corrupted entry instead of crashing the Saved screen.
      }
    }
    return recipes;
  }

  /// Checks if a recipe is already saved on the device.
  static Future<bool> isSaved(Recipe recipe) async {
    final saved = await loadSavedRecipes();
    return saved.any((item) => item.storageId == recipe.storageId);
  }

  /// Saves the recipe if not saved yet, or removes it if already saved.
  /// Returns true when the recipe is now saved, false when removed.
  static Future<bool> toggleSaved(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await loadSavedRecipes();

    final existingIndex = saved.indexWhere(
      (item) => item.storageId == recipe.storageId,
    );

    final bool isNowSaved;
    if (existingIndex >= 0) {
      saved.removeAt(existingIndex);
      isNowSaved = false;
    } else {
      // Put the newest saved recipe at the top of the list.
      saved.insert(0, recipe);
      isNowSaved = true;
    }

    // Encode each Recipe to a JSON string and save the list locally.
    final encodedList = saved.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_storageKey, encodedList);
    return isNowSaved;
  }

  /// Removes a saved recipe from local storage.
  static Future<void> removeSaved(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await loadSavedRecipes();
    saved.removeWhere((item) => item.storageId == recipe.storageId);

    final encodedList = saved.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_storageKey, encodedList);
  }

  /// Clears all saved recipes from local device storage (SharedPreferences).
  static Future<void> clearAllSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
