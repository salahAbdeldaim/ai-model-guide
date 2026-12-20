# دلّني | دليل نماذج AI

تطبيق Flutter عربي يساعد طالب الذكاء الاصطناعي يكتشف نماذج Hugging Face حسب **الاستخدام**، مش حسب الاسم التقني. بدل ما الطالب يدور باسم نموذج هو أصلًا مش عارفه، يختار «حوّل الكلام لنص» أو «لخّص نص» أو «نماذج عربية»، والتطبيق يفلتر النماذج المناسبة ويعرض الأكثر تحميلًا أو إعجابًا.

An Arabic Flutter app for discovering Hugging Face AI models by plain-language use case, with prominent filters, model details, and persistent favorites.

## جرّب التطبيق / Try it

- **نسخة الويب:** https://ai-model-guide-mu.vercel.app
- **تحميل APK (Android):** [app-release.apk](https://github.com/salahAbdeldaim/ai-model-guide/releases/download/v1.0.0/app-release.apk) من [إصدار v1.0.0](https://github.com/salahAbdeldaim/ai-model-guide/releases/tag/v1.0.0)

## Team

- Salah Abdeldaim
- Abdelaziz Elbanna
- Tarek Dorgam

Suggested ownership (everyone reviews and can explain the whole project):

- **Salah Abdeldaim:** UI, navigation, forms, and use-case categories.
- **Abdelaziz Elbanna:** Hugging Face API service, Riverpod providers, filters, and pagination.
- **Tarek Dorgam:** favorites, local storage, theme, and tests.

## Screens

1. **Onboarding:** student name, study level, and main interest with form validation.
2. **Home:** greeting, use-case category grid with local images, and trending models.
3. **Explore:** optional keyword search plus a compact filter panel (horizontally scrollable Arabic chips for use case, language, and sort order, a one-line active-filter summary, and reset) fixed above the scrolling results, with pagination.
4. **Model details:** downloads, likes, task, library, license, creation date, tags, favorite toggle, an «افتح على Hugging Face» button, a copyable `hf download <modelId>` command, and a short Python usage snippet.
5. **Favorites:** models saved locally and restored after restarting the app.
6. **Profile:** edit student data, switch dark mode, and see the favorites count.

## Use cases

- حوّل الكلام لنص — `automatic-speech-recognition`
- حوّل النص لصوت — `text-to-speech`
- لخّص نص — `summarization`
- ترجم — `translation`
- ولّد نص / شات — `text-generation`
- صنّف صور — `image-classification`
- ولّد صور — `text-to-image`
- نماذج عربية — Hugging Face `filter=ar`

## Packages

| Package | Why we use it |
| --- | --- |
| `go_router` | Named routes, bottom-navigation shell, passing a model object with `extra`, category filters through query parameters, and an onboarding redirect guard. |
| `dio` | Real Hugging Face API calls with timeouts and typed `DioException` handling. |
| `flutter_riverpod` | State management. It keeps networking and business logic out of widgets, makes providers easy to override in tests, and exposes loading/error/data states cleanly. |
| `shared_preferences` | Persists the student profile, favorite models as JSON, and theme mode after the app closes. |
| `flutter_localizations` | Arabic locale and right-to-left layout support. |
| `url_launcher` | Opens the model's Hugging Face page from the details screen and model cards. |

### Why Riverpod?

Riverpod is the preferred state-management choice in the course requirements. In this app:

- `Provider` creates Dio, the API service, and the local-storage service.
- `FutureProvider` loads trending models and a model opened by direct link.
- `NotifierProvider` owns profile, favorites, theme, and explore pagination state.
- Widgets use `ref.watch` for state they draw and `ref.read` inside button callbacks.

This keeps API calls and persistence logic in services/providers instead of inside screens.

## API

The app uses the public Hugging Face models API. No API key is required.

```text
GET https://huggingface.co/api/models
  ?pipeline_tag=automatic-speech-recognition
  &filter=ar
  &sort=downloads
  &direction=-1
  &limit=20
  &skip=0
```

All HTTP calls live in `lib/services/hugging_face_service.dart`. Responses are converted with `AiModel.fromJson`, and `DioException` types are mapped to clear Arabic messages for no connection, timeout, rate limit, server error, and not found.

## Architecture

```text
lib/
  main.dart                 App startup and SharedPreferences loading
  app.dart                  MaterialApp.router, Arabic locale, themes
  core/
    router/app_router.dart  Routes and onboarding redirect guard
    theme/app_theme.dart    Central light/dark ThemeData
    utils/                  Validators and display formatters
  models/                   AiModel, StudentProfile, ModelQuery, categories
  services/                 Hugging Face API and local storage
  providers/                Riverpod state and dependency providers
  screens/                  Onboarding, Home, Explore, Details, Favorites, Profile
  widgets/                  Reusable cards, forms, shell, and state views
assets/images/              Local category illustrations used with Image.asset
test/                       Model, provider, and widget tests
docs/TEAM_GUIDE_AR.md       Arabic team explanation and practical Q&A
```

## Course requirements coverage

| Requirement | Where it is implemented |
| --- | --- |
| 3-4+ screens with `go_router` | Six screens in `lib/core/router/app_router.dart`. |
| Data passing | Category filters use query parameters; model details receives the model id in the path and the full model through `extra`. |
| Redirect guard | No saved profile redirects to `/onboarding`; a saved profile redirects away from onboarding to `/home`. |
| Responsive layouts | `Row`, `Column`, `Stack`, `ListView.builder`, `GridView.builder`, `Wrap`, and `LayoutBuilder` column changes by width. |
| Form and validation | `ProfileForm` and Explore search use `Form`, `TextFormField`, `GlobalKey<FormState>`, and validators with Arabic messages. |
| `dio` in a service | `HuggingFaceService` is the only place that calls the API. |
| Model `fromJson` | `AiModel.fromJson` handles missing fields safely; `toJson` supports favorites storage. |
| Loading/error/empty/retry | Shared state views plus Explore and Home retry actions. |
| Pagination | Explore loads 20 models at a time with `skip`, automatic load-more on scroll, and a visible load-more button. |
| `shared_preferences` | Student profile, favorites, and theme mode persist after restart. |
| `ThemeData` | Central light/dark themes; widgets read colors/text styles from `Theme.of(context)`. |
| `Image.asset` | Category and hero illustrations in `assets/images/`, registered in `pubspec.yaml`. |
| Riverpod | Providers, FutureProvider, and NotifierProviders as described above. |
| Code quality | Small reusable widgets, organized folders, `const`, `super.key`, private State classes, disposed controllers, and Dart naming conventions. |
| Tests | Model/query/validator tests, favorites persistence test, onboarding guard/validation widget test, and category-to-explore widget test. |

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Build the web version:

```bash
flutter build web --release
```

Build an Android release APK when the Android SDK is available:

```bash
flutter build apk --release
```

## Screenshots

| Onboarding | Home categories | Explore filters |
| --- | --- | --- |
| <img src="docs/screenshots/01-onboarding.png" alt="Onboarding screen" width="240"> | <img src="docs/screenshots/02-home-categories.png" alt="Home use-case categories" width="240"> | <img src="docs/screenshots/03-explore-filters.png" alt="Explore filters and model results" width="240"> |

| Model details | Favorites |
| --- | --- |
| <img src="docs/screenshots/04-model-details.png" alt="Model details screen" width="240"> | <img src="docs/screenshots/05-favorites.png" alt="Favorites screen" width="240"> |

These screenshots are rendered from the real Flutter widgets at phone size
(390x844) with realistic sample data. Regenerate them after UI changes with:

```bash
flutter test test/screenshot_test.dart --update-goldens
```

## Future enhancement

Smart Arabic search could be added later: a student writes a sentence such as «عاوز موديل يحول صوتي العربي لنص», and the app converts it to the same use-case/language/sort filters already used by Explore. It is **not implemented in v1**. If an LLM is used later, it should run behind a backend proxy; an API key must not be embedded in the APK.
