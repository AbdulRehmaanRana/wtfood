# WTFood 🍲

**AI-Powered Pakistani Kitchen Recipe Generator**

**WTFood** (*"Aaj Kya Pakayein?"*) is a clean, beginner-friendly Flutter mobile app built as a 10th-grade Computer Science project in Pakistan. Select the ingredients sitting in your kitchen, choose a meal time and spice level, and generate an authentic, 100% halal Pakistani home-style recipe (*gharelu khana*) powered by the **Google Gemini Free API** — wrapped in a custom **Pakistani Truck-Art** folk-art interface.

---

## Screenshots

| Kitchen (Home) | Generated Recipe | Saved Offline |
| :---: | :---: | :---: |
| ![Home Screen](docs/screenshots/home.png) | ![Recipe Screen](docs/screenshots/recipe.png) | ![Saved Recipes](docs/screenshots/saved.png) |

*(Add your device screenshots at `docs/screenshots/home.png`, `docs/screenshots/recipe.png`, and `docs/screenshots/saved.png`.)*

---

## Features

- **Authentic Halal Pakistani Cuisine:** System-prompted strictly for traditional Pakistani home cooking (*salan*, *bhujia*, *karahi*, *daal*, *pulao*, *paratha*, *chaat*) using familiar desi cooking terms (*bhunai*, *tadka*, *dum*), with automatic validation against non-food inputs.
- **Pakistani Truck-Art UI (`CustomPainter`):** Hand-crafted 4-layer folk-art border strip (hot-pink scalloped lace, marigold sunburst arches with 6-petal flower medallions, 3D split-facet green prism triangles, and maroon dotted trim), corner-filigree ingredient tiles, scalloped lace navigation divider, and custom clay *handi* launcher icon.
- **Visual Kitchen Grid & Filters:** 15 common Pakistani staples (`Aloo`, `Pyaz`, `Tamatar`, `Anda`, `Chicken`, `Daal`, `Chawal`, `Dahi`, `Hari Mirch`, `Keema`, `Palak`, `Matar`, `Shimla Mirch`, `Adrak Lehsan`, `Lemon`), custom ingredient search/add bar, **Meal Type** pills (`Nashta`, `Lunch`, `Dinner`, `Chai Time`), and a 3-segment **Spice Level** bar (`Mild`, `Medium`, `Tez`).
- **Structured JSON Recipes:** Calls Gemini with `responseMimeType: "application/json"` and parses responses into strongly typed `Recipe` objects (prep/cook times, servings, interactive ingredient checklist, basic pantry masalas, numbered steps, and a *Desi Chef Tip* callout).
- **Offline Saved Recipes & Local Caching (`shared_preferences`):** Bookmark favorite generated recipes directly to local device storage so they open instantly offline without re-calling the API.
- **Accessibility & Privacy Sheet:** WCAG AA+ high-contrast palette, screen-reader `Semantics` / `ExcludeSemantics` support, keyboard `Done` submission, no login or tracking SDKs, and an in-app **About, Privacy & Local Data Deletion** bottom sheet.

---

## Tech Stack

- **Framework & Language:** [Flutter](https://flutter.dev/) & [Dart](https://dart.dev/) (Material 3, `StatefulWidget` state management)
- **AI Model:** [Google Gemini REST API](https://ai.google.dev/) (`gemini-3.5-flash-lite` via `generateContent`)
- **Packages:**
  - [`http`](https://pub.dev/packages/http) — Direct HTTPS REST requests to the Gemini API
  - [`shared_preferences`](https://pub.dev/packages/shared_preferences) — On-device offline persistence for saved recipes
  - [`flutter_dotenv`](https://pub.dev/packages/flutter_dotenv) — Secure runtime loading of `GEMINI_API_KEY` from `.env`
  - [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) — Adaptive Android & iOS clay *handi* launcher icons

---

## Folder Structure

```text
lib/
├── main.dart                       # App entry point, Truck-Art color tokens, Material 3 theme, 2-tab navigation
├── models/
│   └── recipe.dart                 # Recipe data model (fromJson/toJson) & SharedPreferences offline helpers
├── services/
│   └── gemini_service.dart         # Pakistani chef system prompt, prompt builder, Gemini REST call & error handling
├── screens/
│   ├── home_screen.dart            # 3-column visual staple grid, custom ingredient bar, Meal/Spice filters & CTA
│   ├── recipe_screen.dart          # Formatted recipe cards, interactive checklist, Chef Tip & bookmark toggle
│   └── saved_screen.dart           # Offline saved recipes list with tap-to-view & delete
└── widgets/
    ├── truck_art_strip.dart        # CustomPainter 4-layer Truck-Art strip, corner filigree, lace divider & CTA button
    └── about_legal_sheet.dart      # About WTFood, Privacy Policy, AI Disclaimer & "Delete All Saved Recipes" flow
```

---

## How to Run Locally

### 1. Clone the Repository

```bash
git clone https://github.com/<your-username>/wtfood.git
cd wtfood
```

### 2. Configure Your Free Gemini API Key

1. Visit [Google AI Studio](https://aistudio.google.com/apikey) and create a free API key.
2. Copy `.env.example` to `.env` in the project root:
   ```bash
   # macOS / Linux / Git Bash
   cp .env.example .env

   # Windows PowerShell
   Copy-Item .env.example .env
   ```
3. Open `.env` and paste your key:
   ```env
   GEMINI_API_KEY=your_actual_gemini_api_key
   ```
   > **Security Note:** `.env` is ignored by `.gitignore` and must never be committed to GitHub.

### 3. Install Dependencies & Launch

```bash
flutter pub get
flutter run
```

---

## Testing & Release Build

Run static analysis and the unit/widget test suite:

```bash
flutter analyze
flutter test
```

Build a release Android APK:

```bash
flutter build apk --release
```

---

## Disclaimer

Recipes in **WTFood** are AI-generated for everyday home-cooking inspiration and have not been individually tested in a commercial kitchen. Always check ingredients for food allergies or dietary restrictions, handle hot oil and cookware safely, and ensure meat, poultry, and eggs are cooked thoroughly before serving.

---

## License

Distributed under the [MIT License](LICENSE).
