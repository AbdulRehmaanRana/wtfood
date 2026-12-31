import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/recipe.dart';

/// Custom exception with a clean, user-friendly message for UI dialogs/SnackBars.
class GeminiException implements Exception {
  final String title;
  final String message;

  const GeminiException({required this.title, required this.message});

  @override
  String toString() => message;
}

/// Handles building the prompt, calling the Gemini Free REST API,
/// and parsing the JSON response into a [Recipe] object.
class GeminiService {
  // Gemini Free API model endpoint (REST generateContent).
  static const String _modelName = 'gemini-3.5-flash-lite';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_modelName:generateContent';

  /// System instruction that locks Gemini strictly to authentic halal Pakistani cuisine
  /// and forces a structured JSON response.
  static const String systemPrompt = '''
You are an expert Pakistani home chef specializing strictly in traditional Pakistani cuisine (gharelu khana).

STRICT RULES:
1. Cuisine Lock: Only suggest authentic Pakistani dishes (such as salan, bhujia, karahi, daal, pulao, paratha, omelette, halwa, or chaat). Never suggest Western, Italian, Chinese, or fusion dishes like pasta, pizza, or stir-fry.
2. Halal Only: Every ingredient and cooking method must be 100% halal.
3. Ingredient Usage: Build the recipe mainly from the ingredients provided by the user. You may assume basic Pakistani kitchen pantry items are already available: salt (namak), red chilli powder (lal mirch), turmeric (haldi), cumin (zeera), coriander powder (dhania), garam masala, cooking oil/ghee, and water. Do not add expensive or unrequested main ingredients.
4. Invalid Input Check: If the user enters non-food items (e.g., "pen, shoes") or items that cannot form a real Pakistani dish, set "is_valid" to false and provide a short, polite message in "error_message".
5. Language & Tone: Write clear, simple English using familiar Pakistani cooking terms in brackets where helpful (e.g., "bhunai", "tadka", "dum").
6. Output Format: Respond ONLY with a valid JSON object matching the exact schema below. Do not include markdown fences, greetings, or extra text.

JSON SCHEMA:
{
  "is_valid": true,
  "error_message": "",
  "dish_name": "String (English / Roman Urdu dish name)",
  "meal_type": "String (Nashta, Lunch, Dinner, or Chai Time)",
  "prep_time_mins": 10,
  "cook_time_mins": 20,
  "servings": 2,
  "ingredients_used": ["String with quantity"],
  "pantry_masalas": ["String with quantity"],
  "steps": ["Step 1...", "Step 2..."],
  "chef_tip": "String (1 short desi cooking tip)"
}''';

  /// Builds the user prompt from the selected ingredients, meal type, and spice level.
  static String buildUserPrompt({
    required List<String> ingredients,
    required String mealType,
    required String spiceLevel,
  }) {
    final formattedIngredients = ingredients.join(', ');
    return '''
Available kitchen ingredients: $formattedIngredients
Meal type: $mealType
Spice level: $spiceLevel

Generate one authentic Pakistani recipe using these ingredients and return it in the required JSON format.''';
  }

  /// Sends the prompt to Gemini's generateContent API and returns a parsed [Recipe].
  static Future<Recipe> generateRecipe({
    required List<String> ingredients,
    required String mealType,
    required String spiceLevel,
    http.Client? client,
    String? apiKeyOverride,
  }) async {
    // 1. Safely read GEMINI_API_KEY from the .env file (never hardcoded in code).
    final apiKey =
        (apiKeyOverride ??
                (dotenv.isInitialized ? dotenv.env['GEMINI_API_KEY'] : null) ??
                '')
            .trim();

    if (apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw const GeminiException(
        title: 'API Key Missing',
        message:
            'Please add your free Gemini API key to the .env file (GEMINI_API_KEY=...) and restart the app.',
      );
    }

    // 2. Build the request payload with system_instruction and JSON output mode.
    final userPrompt = buildUserPrompt(
      ingredients: ingredients,
      mealType: mealType,
      spiceLevel: spiceLevel,
    );

    final requestBody = {
      'system_instruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userPrompt},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.7,
      },
    };

    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;

    try {
      // 3. Call Gemini's generateContent REST endpoint.
      final response = await httpClient
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      // 4. Handle API error status codes cleanly.
      if (response.statusCode != 200) {
        _handleHttpError(response);
      }

      // 5. Parse the Gemini response wrapper and extract the JSON text.
      final decodedResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decodedResponse['candidates'] as List<dynamic>?;

      if (candidates == null || candidates.isEmpty) {
        throw const GeminiException(
          title: 'No Recipe Returned',
          message:
              'Gemini could not generate a recipe right now. Please try again with different ingredients.',
        );
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final rawText =
          (parts != null && parts.isNotEmpty ? parts.first['text'] : '')
              .toString()
              .trim();

      if (rawText.isEmpty) {
        throw const GeminiException(
          title: 'Empty Response',
          message: 'Received an empty reply from Gemini. Please try again.',
        );
      }

      // Remove accidental markdown code fences if present before jsonDecode.
      final cleanedJson = _stripMarkdownFences(rawText);
      final recipeMap = jsonDecode(cleanedJson) as Map<String, dynamic>;
      final recipe = Recipe.fromJson(recipeMap);

      // 6. Check Gemini's invalid-input guard (e.g. non-food items like "pen, shoes").
      if (!recipe.isValid) {
        throw GeminiException(
          title: 'Invalid Kitchen Items',
          message: recipe.errorMessage.isNotEmpty
              ? recipe.errorMessage
              : 'Please enter valid Pakistani food ingredients.',
        );
      }

      if (recipe.dishName.isEmpty || recipe.steps.isEmpty) {
        throw const GeminiException(
          title: 'Incomplete Recipe',
          message:
              'The AI returned an incomplete recipe. Please tap Generate Recipe again.',
        );
      }

      return recipe;
    } on GeminiException {
      rethrow;
    } on SocketException {
      throw const GeminiException(
        title: 'No Internet Connection',
        message:
            'Please connect to Wi-Fi or mobile data to generate a new recipe. You can still view your Saved Recipes offline!',
      );
    } on TimeoutException {
      throw const GeminiException(
        title: 'Connection Timed Out',
        message:
            'The kitchen is taking too long to respond. Please check your internet connection and try again.',
      );
    } on http.ClientException {
      throw const GeminiException(
        title: 'No Internet Connection',
        message:
            'Could not reach Gemini API. Please check your internet connection and try again.',
      );
    } on FormatException {
      throw const GeminiException(
        title: 'Recipe Format Error',
        message:
            'Could not read the recipe format from Gemini. Please try generating again.',
      );
    } catch (_) {
      throw const GeminiException(
        title: 'Something Went Wrong',
        message: 'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }
  }

  /// Translates Gemini REST HTTP error codes into clear beginner-friendly messages.
  static Never _handleHttpError(http.Response response) {
    String apiErrorMessage = '';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      apiErrorMessage = (body['error']?['message'] ?? '').toString();
    } catch (_) {
      // Ignore non-JSON error bodies.
    }

    final lowerMsg = apiErrorMessage.toLowerCase();

    if (response.statusCode == 429 ||
        lowerMsg.contains('quota') ||
        lowerMsg.contains('rate limit') ||
        lowerMsg.contains('resource_exhausted')) {
      throw const GeminiException(
        title: 'Free Limit Reached',
        message:
            'Gemini free-tier rate limit exceeded. Please wait about a minute and try again.',
      );
    }

    if (response.statusCode == 401 ||
        response.statusCode == 403 ||
        (response.statusCode == 400 &&
            (lowerMsg.contains('api key') ||
                lowerMsg.contains('api_key_invalid')))) {
      throw const GeminiException(
        title: 'Invalid API Key',
        message:
            'Your Gemini API key appears invalid. Please check GEMINI_API_KEY in your .env file.',
      );
    }

    throw GeminiException(
      title: 'API Error (${response.statusCode})',
      message: apiErrorMessage.isNotEmpty
          ? apiErrorMessage
          : 'Gemini API returned an error. Please try again shortly.',
    );
  }

  /// Strips leading/trailing ```json ... ``` fences if the AI accidentally adds them.
  static String _stripMarkdownFences(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      final firstNewLine = cleaned.indexOf('\n');
      if (firstNewLine != -1) {
        cleaned = cleaned.substring(firstNewLine + 1);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
    }
    return cleaned.trim();
  }
}
