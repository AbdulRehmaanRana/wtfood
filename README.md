# WTFood — Aaj Kya Pakayein? 🍲

*A fun little AI-powered Pakistani kitchen recipe app built because deciding dinner is harder than cooking it.*

Staring into the fridge seeing two *aloos*, half a *pyaz*, and a cup of *dahi* with zero clue what to make? **WTFood** turns whatever is sitting in your kitchen into an authentic, 100% halal Pakistani home-style recipe (*gharelu khana*) using the **Google Gemini API** — wrapped in a vibrant, hand-crafted **Pakistani Truck-Art** interface.

---

## Screenshots

| Kitchen (Home) | Generated Recipe | Saved Offline |
| :---: | :---: | :---: |
| ![Home Screen](docs/screenshots/home.png) | ![Recipe Screen](docs/screenshots/recipe.png) | ![Saved Recipes](docs/screenshots/saved.png) |

*(Drop your app screenshots into `docs/screenshots/home.png`, `docs/screenshots/recipe.png`, and `docs/screenshots/saved.png`.)*

---

## Features

- **Strictly Desi & 100% Halal:** System-prompted exclusively for traditional Pakistani home cooking (*salan*, *bhujia*, *karahi*, *daal*, *pulao*, *paratha*, *chaat*) with familiar kitchen lingo (*bhunai*, *tadka*, *dum*) — no random fusion pasta, and smart rejection of non-food inputs.
- **Pakistani Truck-Art UI (`CustomPainter`):** Custom 4-layer folk-art ribbon (hot-pink scalloped lace, marigold sunburst arches with 6-petal flower medallions, 3D split-facet green prism triangles, and maroon dotted trim), corner-filigree ingredient tiles, scalloped lace nav divider, and a custom clay *handi* app icon.
- **Tap-and-Go Kitchen Grid:** 15 everyday Pakistani staples (`Aloo`, `Pyaz`, `Tamatar`, `Anda`, `Chicken`, `Daal`, `Chawal`, `Dahi`, `Hari Mirch`, `Keema`, `Palak`, `Matar`, `Shimla Mirch`, `Adrak Lehsan`, `Lemon`), a quick custom ingredient bar, **Meal Type** pills (`Nashta`, `Lunch`, `Dinner`, `Chai Time`), and a 3-segment **Spice Level** bar (`Mild`, `Medium`, `Tez`).
- **Structured JSON Recipes:** Requests strict JSON output (`responseMimeType: "application/json"`) parsed into clean `Recipe` cards with prep/cook times, servings, an interactive ingredient checklist, assumed pantry *masalas*, numbered steps, and a *Desi Chef Tip* callout.
- **Offline Saved Recipes (`shared_preferences`):** Bookmark favorite recipes locally on your phone so your go-to *karahi* or *nashta* opens instantly offline without re-calling the API.
- **Accessible & Zero-Tracking:** WCAG AA+ high-contrast colors, screen-reader `Semantics` / `ExcludeSemantics`, smooth keyboard submission, no accounts or tracking SDKs, and an in-app **About, Privacy & Local Data Deletion** sheet.

---

## Tech Stack

- **Framework & Language:** [Flutter](https://flutter.dev/) & [Dart](https://dart.dev/) (Material 3, lightweight `StatefulWidget` state)
- **AI Model:** [Google Gemini REST API](https://ai.google.dev/) (`gemini-3.5-flash-lite` via `generateContent`)
- **Packages:**
  - [`http`](https://pub.dev/packages/http) — Direct HTTPS REST calls to the Gemini API
  - [`shared_preferences`](https://pub.dev/packages/shared_preferences) — On-device offline storage for saved recipes
  - [`flutter_dotenv`](https://pub.dev/packages/flutter_dotenv) — Runtime loading of `GEMINI_API_KEY` from `.env`
  - [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) — Adaptive Android & iOS clay *handi* launcher icons

---

## Folder Structure

```text
lib/
├── main.dart                       # App entry point, Truck-Art color tokens, Material 3 theme & 2-tab navigation
├── models/
│   └── recipe.dart                 # Recipe model (fromJson/toJson) & SharedPreferences offline storage helpers
├── services/
│   └── gemini_service.dart         # Pakistani chef system prompt, prompt builder, Gemini REST call & error handling
├── screens/
│   ├── home_screen.dart            # 3-column visual staple grid, custom ingredient bar, Meal/Spice filters & CTA
│   ├── recipe_screen.dart          # Recipe cards, interactive ingredient checklist, Chef Tip & bookmark toggle
│   └── saved_screen.dart           # Offline saved recipes list with tap-to-view & delete
└── widgets/
    ├── truck_art_strip.dart        # CustomPainter 4-layer Truck-Art strip, corner filigree, lace divider & CTA button
    └── about_legal_sheet.dart      # About WTFood, Privacy Policy, AI Disclaimer & "Delete All Saved Recipes" flow
```

---

## How to Run Locally

### 1. Clone the Repo

```bash
git clone https://github.com/<your-username>/wtfood.git
cd wtfood
```

### 2. Add Your Free Gemini API Key

1. Grab a free API key from [Google AI Studio](https://aistudio.google.com/apikey).
2. Copy `.env.example` to `.env` in the project root:
   ```bash
   # macOS / Linux / Git Bash
   cp .env.example .env

   # Windows PowerShell
   Copy-Item .env.example .env
   ```
3. Paste your key inside `.env`:
   ```env
   GEMINI_API_KEY=your_actual_gemini_api_key
   ```
   > **Heads up:** `.env` is gitignored so your personal key stays strictly on your machine.

### 3. Install Packages & Run

```bash
flutter pub get
flutter run
```

---

## Testing & Build APK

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

Recipes in **WTFood** are AI-generated for home-cooking inspiration and have not been individually kitchen-tested. Always double-check ingredients for food allergies or dietary needs, use care around hot oil and stoves, and make sure meat, poultry, and eggs are thoroughly cooked.

---

## License

Released under the [MIT License](LICENSE).
