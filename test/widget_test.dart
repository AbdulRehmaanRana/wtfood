import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pakistani_kitchen_chef/main.dart';
import 'package:pakistani_kitchen_chef/models/recipe.dart';
import 'package:pakistani_kitchen_chef/screens/recipe_screen.dart';
import 'package:pakistani_kitchen_chef/screens/saved_screen.dart';
import 'package:pakistani_kitchen_chef/services/gemini_service.dart';
import 'package:pakistani_kitchen_chef/widgets/about_legal_sheet.dart';
import 'package:pakistani_kitchen_chef/widgets/truck_art_strip.dart';

const Map<String, dynamic> _sampleRecipeJson = {
  'is_valid': true,
  'error_message': '',
  'dish_name': 'Aloo Anda Bhujia',
  'meal_type': 'Nashta',
  'prep_time_mins': 10,
  'cook_time_mins': 20,
  'servings': 2,
  'ingredients_used': [
    '2 medium Aloo (Potatoes), diced small',
    '3 Anda (Eggs)',
    '1 Pyaz (Onion), finely chopped',
  ],
  'pantry_masalas': [
    '1 tsp salt (namak)',
    '1/2 tsp turmeric (haldi)',
    '1/2 tsp red chilli powder (lal mirch)',
    '3 tbsp cooking oil',
  ],
  'steps': [
    'Heat oil in a karahi and fry chopped onion until light golden.',
    'Add diced potatoes and masalas, then do bhunai for 5 minutes.',
    'Cover on low heat until potatoes are tender, then scramble in eggs.',
  ],
  'chef_tip':
      'Beat the eggs lightly with a pinch of namak before adding for a fluffy bhujia.',
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Recipe model & SharedPreferences storage', () {
    test('fromJson and toJson preserve all fields', () {
      final recipe = Recipe.fromJson(_sampleRecipeJson);

      expect(recipe.isValid, isTrue);
      expect(recipe.dishName, 'Aloo Anda Bhujia');
      expect(recipe.mealType, 'Nashta');
      expect(recipe.prepTimeMins, 10);
      expect(recipe.cookTimeMins, 20);
      expect(recipe.servings, 2);
      expect(recipe.ingredientsUsed.length, 3);
      expect(recipe.pantryMasalas.length, 4);
      expect(recipe.steps.length, 3);
      expect(recipe.chefTip, contains('bhujia'));

      expect(recipe.toJson(), equals(_sampleRecipeJson));
    });

    test(
      'toggleSaved, removeSaved, and clearAllSaved persist offline recipes',
      () async {
        final recipe = Recipe.fromJson(_sampleRecipeJson);

        expect(await Recipe.loadSavedRecipes(), isEmpty);
        expect(await Recipe.isSaved(recipe), isFalse);

        final savedNow = await Recipe.toggleSaved(recipe);
        expect(savedNow, isTrue);
        expect(await Recipe.isSaved(recipe), isTrue);

        final loaded = await Recipe.loadSavedRecipes();
        expect(loaded.length, 1);
        expect(loaded.first.dishName, 'Aloo Anda Bhujia');

        await Recipe.removeSaved(recipe);
        expect(await Recipe.loadSavedRecipes(), isEmpty);

        // Verify clearAllSaved removes all stored recipes at once.
        await Recipe.toggleSaved(recipe);
        expect(await Recipe.loadSavedRecipes(), isNotEmpty);
        await Recipe.clearAllSaved();
        expect(await Recipe.loadSavedRecipes(), isEmpty);
      },
    );
  });

  group('GeminiService prompt & API handling', () {
    test('buildUserPrompt matches required format with minimal data only', () {
      final prompt = GeminiService.buildUserPrompt(
        ingredients: ['Aloo (Potato)', 'Anda (Eggs)'],
        mealType: 'Nashta',
        spiceLevel: 'Medium',
      );

      expect(
        prompt,
        'Available kitchen ingredients: Aloo (Potato), Anda (Eggs)\n'
        'Meal type: Nashta\n'
        'Spice level: Medium\n\n'
        'Generate one authentic Pakistani recipe using these ingredients and return it in the required JSON format.',
      );
    });

    test('parses valid Gemini JSON response into Recipe', () async {
      final mockClient = MockClient((request) async {
        expect(
          request.url.path,
          contains('models/gemini-3.5-flash-lite:generateContent'),
        );
        expect(request.headers['x-goog-api-key'], 'test-key');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(
          body['generationConfig']['responseMimeType'],
          'application/json',
        );

        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': jsonEncode(_sampleRecipeJson)},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final recipe = await GeminiService.generateRecipe(
        ingredients: ['Aloo (Potato)', 'Anda (Eggs)'],
        mealType: 'Nashta',
        spiceLevel: 'Medium',
        client: mockClient,
        apiKeyOverride: 'test-key',
      );

      expect(recipe.dishName, 'Aloo Anda Bhujia');
      expect(recipe.steps.length, 3);
    });

    test(
      'throws GeminiException with error_message when is_valid is false',
      () async {
        final mockClient = MockClient((_) async {
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text': jsonEncode({
                          'is_valid': false,
                          'error_message':
                              'Pen and shoes are not edible kitchen ingredients.',
                          'dish_name': '',
                          'meal_type': '',
                          'prep_time_mins': 0,
                          'cook_time_mins': 0,
                          'servings': 0,
                          'ingredients_used': [],
                          'pantry_masalas': [],
                          'steps': [],
                          'chef_tip': '',
                        }),
                      },
                    ],
                  },
                },
              ],
            }),
            200,
          );
        });

        expect(
          () => GeminiService.generateRecipe(
            ingredients: ['pen', 'shoes'],
            mealType: 'Lunch',
            spiceLevel: 'Mild',
            client: mockClient,
            apiKeyOverride: 'test-key',
          ),
          throwsA(
            isA<GeminiException>().having(
              (e) => e.message,
              'message',
              contains('Pen and shoes are not edible'),
            ),
          ),
        );
      },
    );

    test('throws clean error on missing API key and 429 rate limit', () async {
      expect(
        () => GeminiService.generateRecipe(
          ingredients: ['Aloo (Potato)'],
          mealType: 'Lunch',
          spiceLevel: 'Medium',
          apiKeyOverride: 'your_api_key_here',
        ),
        throwsA(
          isA<GeminiException>().having(
            (e) => e.title,
            'title',
            'API Key Missing',
          ),
        ),
      );

      final rateLimitedClient = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'message': 'Resource exhausted: quota exceeded'},
          }),
          429,
        ),
      );

      expect(
        () => GeminiService.generateRecipe(
          ingredients: ['Aloo (Potato)'],
          mealType: 'Lunch',
          spiceLevel: 'Medium',
          client: rateLimitedClient,
          apiKeyOverride: 'test-key',
        ),
        throwsA(
          isA<GeminiException>().having(
            (e) => e.title,
            'title',
            'Free Limit Reached',
          ),
        ),
      );
    });
  });

  group('UI Widget Tests', () {
    testWidgets(
      'HomeScreen renders Truck-Art UI, toggles staples, validates empty input, and adds custom chip via keyboard and button',
      (WidgetTester tester) async {
        await tester.pumpWidget(const PakistaniKitchenApp());

        // Header, info icon button & Truck-Art decorative strip
        expect(find.byType(TruckArtStrip), findsWidgets);
        expect(find.byTooltip('About & Privacy'), findsOneWidget);
        expect(find.text('WTFood'), findsOneWidget);
        expect(find.text('Aaj Kya Pakayein?'), findsOneWidget);
        expect(find.text("What's in your kitchen?"), findsOneWidget);

        // Default 9 staples shown; extra staples hidden until "Show more"
        expect(find.text('Aloo'), findsOneWidget);
        expect(find.text('Hari Mirch'), findsOneWidget);
        expect(find.text('Keema'), findsNothing);

        // Meal Type & Spice Level controls and 2 bottom nav tabs
        expect(find.text('🌅 Nashta'), findsOneWidget);
        expect(find.text('Tez 🌶️🌶️🌶️'), findsOneWidget);
        expect(find.text('Kitchen'), findsOneWidget);
        expect(find.text('Saved'), findsOneWidget);

        // Tapping Generate Recipe ✨ with 0 ingredients shows validation SnackBar
        await tester.ensureVisible(find.text('Generate Recipe ✨'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Generate Recipe ✨'));
        await tester.pump();
        expect(
          find.text('Please select or add at least 1 ingredient first!'),
          findsOneWidget,
        );

        // "Show more" reveals the 6 extra staples
        await tester.ensureVisible(find.text('Show more'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Show more'));
        await tester.pumpAndSettle();
        expect(find.text('Keema'), findsOneWidget);
        expect(find.text('Adrak Lehsan'), findsOneWidget);
        expect(find.text('Show less'), findsOneWidget);

        // Selecting an ingredient card shows the green check_circle badge & Clear button
        await tester.ensureVisible(find.text('Aloo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Aloo'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(find.text('Clear'), findsOneWidget);

        // Adding a custom ingredient via keyboard Done action works cleanly
        await tester.ensureVisible(find.byType(TextField));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Podina');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('Podina'), findsOneWidget);

        // Adding another custom ingredient via Add button renders chip too
        await tester.enterText(find.byType(TextField), 'Bhindi');
        await tester.ensureVisible(find.text('Add'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pump();
        expect(find.text('Bhindi'), findsOneWidget);
      },
    );

    testWidgets(
      'About & Privacy sheet displays sections and Delete All Saved Recipes confirmation flow works',
      (WidgetTester tester) async {
        // Seed one saved recipe in local storage first.
        final recipe = Recipe.fromJson(_sampleRecipeJson);
        await Recipe.toggleSaved(recipe);
        expect(await Recipe.loadSavedRecipes(), hasLength(1));

        await tester.pumpWidget(const PakistaniKitchenApp());
        await tester.pumpAndSettle();

        // Tap top-right About & Privacy info icon button.
        await tester.tap(find.byTooltip('About & Privacy'));
        await tester.pumpAndSettle();

        expect(find.byType(AboutLegalSheet), findsOneWidget);
        expect(find.text('About & Privacy'), findsOneWidget);
        expect(find.text('About WTFood'), findsOneWidget);
        expect(
          find.textContaining('A fun side project built with Flutter'),
          findsOneWidget,
        );
        expect(find.text('Privacy Policy'), findsOneWidget);

        final sheetScrollable = find.descendant(
          of: find.byType(AboutLegalSheet),
          matching: find.byType(Scrollable),
        );

        // Scroll down inside the sheet to reveal lazy ListView sections.
        final termsTitle = find.text('Terms & AI Cooking Disclaimer');
        await tester.scrollUntilVisible(
          termsTitle,
          140,
          scrollable: sheetScrollable,
        );
        expect(termsTitle, findsOneWidget);

        final deleteAllButton = find.text('Delete All Saved Recipes');
        await tester.scrollUntilVisible(
          deleteAllButton,
          150,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        // First tap Cancel on confirmation dialog -> saved recipe remains intact.
        await tester.tap(deleteAllButton);
        await tester.pumpAndSettle();
        expect(find.text('Delete All Saved Recipes?'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(await Recipe.loadSavedRecipes(), hasLength(1));

        // Now confirm "Delete All" -> local storage is cleared & SnackBar appears.
        await tester.tap(deleteAllButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete All'));
        await tester.pumpAndSettle();

        expect(await Recipe.loadSavedRecipes(), isEmpty);
        expect(find.byType(AboutLegalSheet), findsNothing);
        expect(
          find.text('All saved recipes have been deleted from this device.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'RecipeScreen renders Truck-Art strip, recipe details, and saves offline',
      (WidgetTester tester) async {
        final recipe = Recipe.fromJson(_sampleRecipeJson);

        await tester.pumpWidget(
          MaterialApp(home: RecipeScreen(recipe: recipe)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TruckArtStrip), findsOneWidget);
        expect(find.text('Aloo Anda Bhujia'), findsOneWidget);
        expect(find.text('Nashta'), findsOneWidget);
        expect(find.text('Your Ingredients'), findsOneWidget);
        expect(find.text('Basic Pantry Masalas'), findsOneWidget);
        expect(find.text('Cooking Steps'), findsOneWidget);
        expect(find.text('Desi Chef Tip'), findsOneWidget);

        // Tap bookmark button to save offline
        await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
        expect(await Recipe.isSaved(recipe), isTrue);
      },
    );

    testWidgets(
      'SavedScreen renders saved recipe card with Truck-Art strip and deletes offline',
      (WidgetTester tester) async {
        final recipe = Recipe.fromJson(_sampleRecipeJson);
        await Recipe.toggleSaved(recipe);

        await tester.pumpWidget(const MaterialApp(home: SavedScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(TruckArtStrip), findsOneWidget);
        expect(find.text('Aloo Anda Bhujia'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('No saved recipes yet!'), findsOneWidget);
      },
    );
  });
}
