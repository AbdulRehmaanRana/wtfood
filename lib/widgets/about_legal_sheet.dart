import 'package:flutter/material.dart';

import '../main.dart';
import '../models/recipe.dart';
import 'truck_art_strip.dart';

/// Truck-Art styled modal bottom sheet displaying:
/// 1. About WTFood (version & side-project blurb)
/// 2. Privacy Policy (no personal data collected; local-only saved recipes)
/// 3. Terms of Service & AI Cooking Disclaimer (allergies & food safety)
/// 4. Data Deletion Option ("Delete All Saved Recipes" with confirmation)
class AboutLegalSheet extends StatelessWidget {
  static const String appName = 'WTFood';
  static const String appVersion = '1.0.0';

  /// Playful side-project blurb shown in the About WTFood card.
  static const String projectCredit =
      'WTFood v1.0.0 — A fun side project built with Flutter, Dart & Gemini AI to answer the daily question: Aaj kya pakayein?';

  final VoidCallback? onRecipesCleared;

  const AboutLegalSheet({super.key, this.onRecipesCleared});

  /// Opens the About, Privacy & Legal modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onRecipesCleared,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AboutLegalSheet(onRecipesCleared: onRecipesCleared),
    );
  }

  Future<void> _confirmAndDeleteAll(BuildContext context) async {
    // Capture parent messenger before closing modal routes so the SnackBar shows cleanly.
    final messenger = ScaffoldMessenger.maybeOf(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: TruckArtColors.creamCanvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: TruckArtColors.goldenYellow,
            width: 1.5,
          ),
        ),
        title: const Text(
          'Delete All Saved Recipes?',
          style: TextStyle(
            color: TruckArtColors.darkText,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'This will permanently remove all saved recipes stored on this device. This action cannot be undone.',
          style: TextStyle(color: TruckArtColors.darkText, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: TruckArtColors.darkText,
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: TruckArtColors.deepMaroon,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Delete All',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await Recipe.clearAllSaved();
    onRecipesCleared?.call();

    if (context.mounted) {
      Navigator.pop(context);
    }

    messenger?.showSnackBar(
      const SnackBar(
        content: Text('All saved recipes have been deleted from this device.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.84,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: TruckArtColors.creamCanvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: Column(
              children: [
                // Decorative slim Truck-Art ribbon across the top of the sheet.
                const TruckArtStrip(height: 20),

                // Sheet header bar with title and accessible Close button.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: TruckArtColors.royalTeal,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'About & Privacy',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: TruckArtColors.darkText,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: TruckArtColors.darkText,
                        ),
                        tooltip: 'Close About & Privacy',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: TruckArtColors.warmBorder),

                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      // 1. About WTFood (Creator Details)
                      const _LegalSectionCard(
                        icon: Icons.soup_kitchen_rounded,
                        title: 'About $appName',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$appName  •  Version $appVersion',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: TruckArtColors.royalTeal,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              projectCredit,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.45,
                                color: TruckArtColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 2. Privacy Policy
                      const _LegalSectionCard(
                        icon: Icons.lock_outline_rounded,
                        title: 'Privacy Policy',
                        child: Text(
                          'WTFood requires no login and collects no personal data '
                          '(no name, email, phone number, device ID, or location).\n\n'
                          '• Local Storage Only: Bookmarked recipes are stored only on '
                          'your phone using local device storage (SharedPreferences) '
                          'so you can view them offline.\n'
                          '• Minimal AI Request Data: When you tap Generate Recipe, '
                          'only your selected ingredients, meal type, and spice level '
                          'are sent over HTTPS to Google\'s Gemini API to create your recipe.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: TruckArtColors.darkText,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 3. Terms of Service & AI Cooking Disclaimer
                      const _LegalSectionCard(
                        icon: Icons.health_and_safety_outlined,
                        title: 'Terms & AI Cooking Disclaimer',
                        accentFill: TruckArtColors.chefTipFill,
                        accentBorder: TruckArtColors.goldenYellow,
                        child: Text(
                          'Recipes in WTFood are AI-generated suggestions for '
                          'everyday home-cooking inspiration and have not been '
                          'individually tested in a kitchen.\n\n'
                          '• Check Allergies: Always review every ingredient for '
                          'food allergies or dietary restrictions before cooking.\n'
                          '• Food Safety: Ensure meat, poultry, eggs, and leftovers '
                          'are cooked thoroughly to safe temperatures and practice '
                          'safe handling around hot oil and stoves.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: TruckArtColors.darkText,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 4. Data Deletion Option
                      _LegalSectionCard(
                        icon: Icons.delete_sweep_outlined,
                        title: 'Your Local Data',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'You can clear all locally saved recipes from this device at any time.',
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: TruckArtColors.darkText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => _confirmAndDeleteAll(context),
                              style: FilledButton.styleFrom(
                                backgroundColor: TruckArtColors.deepMaroon,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text(
                                'Delete All Saved Recipes',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegalSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final Color accentFill;
  final Color accentBorder;

  const _LegalSectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.accentFill = Colors.white,
    this.accentBorder = TruckArtColors.warmBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentBorder, width: 1.3),
        boxShadow: TruckArtColors.warmCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: TruckArtColors.royalTeal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: TruckArtColors.darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
