import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/home_screen.dart';
import 'screens/saved_screen.dart';
import 'widgets/truck_art_strip.dart';

/// Entry point of the WTFood Pakistani Kitchen Recipe Generator app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load GEMINI_API_KEY from the local .env file before starting the app.
  // isOptional: true prevents crashing on startup if .env is not configured yet.
  try {
    await dotenv.load(fileName: '.env', isOptional: true);
  } catch (_) {
    // GeminiService will show a helpful dialog if the API key is missing.
  }

  runApp(const PakistaniKitchenApp());
}

/// Centralized Pakistani Truck-Art Design System color & shadow tokens.
class TruckArtColors {
  TruckArtColors._();

  static const Color creamCanvas = Color(0xFFFAF6EE);
  static const Color royalTeal = Color(0xFF0B6E73);
  static const Color hotPink = Color(0xFFE91E63);
  static const Color marigoldOrange = Color(0xFFF58220);
  static const Color goldenYellow = Color(0xFFF4A21A);
  static const Color emeraldGreen = Color(0xFF1B7A43);
  static const Color limeGreen = Color(0xFF6DBE45);
  static const Color deepMaroon = Color(0xFF6E0D1B);
  static const Color darkText = Color(0xFF12343B);
  // Darkened slate (#3D555A) achieves 7.36:1 on Cream and 7.94:1 on White (WCAG AAA).
  static const Color mutedText = Color(0xFF3D555A);
  static const Color cardSurface = Colors.white;
  static const Color warmBorder = Color(0xFFE6DCC8);
  static const Color cornerFiligree = Color(0xFFD7C9AD);
  static const Color softTealTint = Color(0xFFEEF7F7);
  static const Color checkGreen = Color(0xFF2E8B57);
  static const Color chefTipFill = Color(0xFFFFF4DC);

  static const List<BoxShadow> warmCardShadow = [
    BoxShadow(color: Color(0x146E4F1D), blurRadius: 8, offset: Offset(0, 3)),
  ];
}

class PakistaniKitchenApp extends StatelessWidget {
  const PakistaniKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: TruckArtColors.royalTeal,
      primary: TruckArtColors.royalTeal,
      secondary: TruckArtColors.goldenYellow,
      tertiary: TruckArtColors.hotPink,
      surface: TruckArtColors.cardSurface,
      onSurface: TruckArtColors.darkText,
    );

    return MaterialApp(
      title: 'WTFood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: TruckArtColors.creamCanvas,
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: TruckArtColors.darkText,
          displayColor: TruckArtColors.darkText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: TruckArtColors.royalTeal,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: TruckArtColors.cardSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: TruckArtColors.warmBorder,
              width: 1.2,
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white,
          selectedColor: TruckArtColors.goldenYellow,
          checkmarkColor: TruckArtColors.darkText,
          side: const BorderSide(color: TruckArtColors.warmBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: TruckArtColors.mutedText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: TruckArtColors.warmBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: TruckArtColors.warmBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: TruckArtColors.royalTeal,
              width: 1.6,
            ),
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

/// Root screen with 2-tab Truck-Art bottom navigation (Kitchen & Saved).
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  int _savedRefreshCount = 0;

  void _refreshSavedTab() {
    setState(() {
      _savedRefreshCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack preserves selected kitchen ingredients when switching tabs.
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onRecipesChanged: _refreshSavedTab),
          SavedScreen(refreshTrigger: _savedRefreshCount),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Subtle warm scalloped folk-art divider line (#E6DCC8).
          const ScallopedLaceDivider(),
          NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: TruckArtColors.creamCanvas,
              indicatorColor: TruckArtColors.royalTeal.withValues(alpha: 0.14),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(
                    color: TruckArtColors.royalTeal,
                    size: 25,
                  );
                }
                return const IconThemeData(
                  color: TruckArtColors.mutedText,
                  size: 24,
                );
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    color: TruckArtColors.royalTeal,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  );
                }
                return const TextStyle(
                  color: TruckArtColors.mutedText,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                );
              }),
            ),
            child: NavigationBar(
              height: 64,
              elevation: 0,
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                  if (index == 1) {
                    _savedRefreshCount++;
                  }
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.soup_kitchen_outlined),
                  selectedIcon: Icon(Icons.soup_kitchen_rounded),
                  label: 'Kitchen',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border_rounded),
                  selectedIcon: Icon(Icons.favorite_rounded),
                  label: 'Saved',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
