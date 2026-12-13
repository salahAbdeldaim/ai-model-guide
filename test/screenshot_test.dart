/// Golden tests that double as the README screenshot generator.
///
/// Regenerate the submission screenshots with:
///
/// ```bash
/// flutter test test/screenshot_test.dart --update-goldens
/// ```
///
/// The fake service below returns realistic sample models, so generating
/// screenshots never depends on the network. Arabic and icon fonts are loaded
/// from the host system when available; on a machine without those fonts the
/// screenshot tests are skipped instead of producing tofu-box images.
@Tags(<String>['screenshots'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:ai_model_guide/app.dart';
import 'package:ai_model_guide/models/ai_model.dart';
import 'package:ai_model_guide/models/model_query.dart';
import 'package:ai_model_guide/models/student_profile.dart';
import 'package:ai_model_guide/providers/app_providers.dart';
import 'package:ai_model_guide/services/hugging_face_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _arabicFontPaths = <String>[
  '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
  '/usr/share/fonts/truetype/noto/NotoSansArabic-Medium.ttf',
  '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
  '/usr/share/fonts/truetype/noto/NotoSansArabic-ExtraBold.ttf',
  '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf',
];

const List<String> _latinFontPaths = <String>[
  '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
  '/usr/share/fonts/truetype/noto/NotoSans-Medium.ttf',
  '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf',
];

bool get _screenshotFontsAvailable =>
    _arabicFontPaths.every((path) => File(path).existsSync()) &&
    _latinFontPaths.every((path) => File(path).existsSync());

final List<AiModel> _sampleModels = <AiModel>[
  AiModel(
    id: 'openai/whisper-large-v3',
    downloads: 12400000,
    likes: 3200,
    tags: const <String>[
      'automatic-speech-recognition',
      'transformers',
      'ar',
      'en',
      'license:mit',
    ],
    task: 'automatic-speech-recognition',
    libraryName: 'transformers',
    createdAt: DateTime(2023, 11, 6),
  ),
  AiModel(
    id: 'jonatasgrosman/wav2vec2-large-xlsr-53-arabic',
    downloads: 691248,
    likes: 58,
    tags: const <String>[
      'automatic-speech-recognition',
      'wav2vec2',
      'ar',
      'license:apache-2.0',
    ],
    task: 'automatic-speech-recognition',
    libraryName: 'transformers',
    createdAt: DateTime(2022, 3, 2),
  ),
  AiModel(
    id: 'aubmindlab/bert-base-arabertv02',
    downloads: 1850000,
    likes: 420,
    tags: const <String>['fill-mask', 'bert', 'ar', 'license:apache-2.0'],
    task: 'fill-mask',
    libraryName: 'transformers',
    createdAt: DateTime(2021, 10, 18),
  ),
  AiModel(
    id: 'facebook/mms-tts-ara',
    downloads: 960000,
    likes: 310,
    tags: const <String>[
      'text-to-speech',
      'vits',
      'ar',
      'license:cc-by-nc-4.0',
    ],
    task: 'text-to-speech',
    libraryName: 'transformers',
    createdAt: DateTime(2023, 5, 22),
  ),
  AiModel(
    id: 'Helsinki-NLP/opus-mt-ar-en',
    downloads: 740000,
    likes: 190,
    tags: const <String>[
      'translation',
      'marian',
      'ar',
      'en',
      'license:apache-2.0',
    ],
    task: 'translation',
    libraryName: 'transformers',
    createdAt: DateTime(2020, 12, 16),
  ),
];

class FakeScreenshotService extends HuggingFaceService {
  FakeScreenshotService() : super(Dio());

  @override
  Future<List<AiModel>> fetchTrending({int limit = 8}) async {
    return _sampleModels.take(limit).toList(growable: false);
  }

  @override
  Future<List<AiModel>> fetchModels(
    ModelQuery query, {
    int limit = 20,
    int skip = 0,
  }) async {
    if (skip > 0) return const <AiModel>[];

    var models = _sampleModels;
    if (query.task != null) {
      models = models
          .where((model) => model.task == query.task)
          .toList(growable: false);
    }
    if (query.language != null) {
      models = models
          .where((model) => model.tags.contains(query.language))
          .toList(growable: false);
    }
    if (query.search.trim().isNotEmpty) {
      final keyword = query.search.trim().toLowerCase();
      models = models
          .where((model) => model.id.toLowerCase().contains(keyword))
          .toList(growable: false);
    }
    return models.take(limit).toList(growable: false);
  }

  @override
  Future<AiModel> fetchModelById(String id) async {
    return _sampleModels.firstWhere((model) => model.id == id);
  }
}

Future<void> _loadScreenshotFonts() async {
  if (!_screenshotFontsAvailable) return;

  // The app theme uses Roboto for Latin text and names Noto Sans Arabic as
  // a fallback. Load both families so Arabic, model ids, and numbers all
  // render in golden tests instead of showing tofu boxes.
  final arabicFontLoader = FontLoader('Noto Sans Arabic');
  for (final path in _arabicFontPaths.take(4)) {
    final bytes = await File(path).readAsBytes();
    arabicFontLoader.addFont(
      Future<ByteData>.value(ByteData.sublistView(bytes)),
    );
  }
  await arabicFontLoader.load();

  final emojiBytes = await File(_arabicFontPaths.last).readAsBytes();
  final emojiFontLoader = FontLoader('Noto Color Emoji')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(emojiBytes)));
  await emojiFontLoader.load();

  final latinFontLoader = FontLoader('Roboto');
  for (final path in _latinFontPaths) {
    final bytes = await File(path).readAsBytes();
    latinFontLoader.addFont(
      Future<ByteData>.value(ByteData.sublistView(bytes)),
    );
  }
  await latinFontLoader.load();

  // Code blocks use a monospace font; load one so they render in goldens.
  const monoPath = '/usr/share/fonts/truetype/noto/NotoSansMono-Regular.ttf';
  if (File(monoPath).existsSync()) {
    final monoBytes = await File(monoPath).readAsBytes();
    final monoFontLoader = FontLoader('monospace')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(monoBytes)));
    await monoFontLoader.load();
  }

  final iconFontLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await iconFontLoader.load();
}

Future<void> _precacheScreenshotAssets(WidgetTester tester) async {
  final context = tester.element(find.byType(AiModelGuideApp));
  const assetPaths = <String>[
    'assets/images/hero.png',
    'assets/images/speech_recognition.png',
    'assets/images/text_to_speech.png',
    'assets/images/summarization.png',
    'assets/images/translation.png',
    'assets/images/text_generation.png',
    'assets/images/image_classification.png',
    'assets/images/image_generation.png',
    'assets/images/arabic_models.png',
  ];

  await tester.runAsync(() async {
    for (final path in assetPaths) {
      await precacheImage(AssetImage(path), context);
    }
  });
  await tester.pumpAndSettle();
}

Future<void> _pumpScreenshotApp(
  WidgetTester tester,
  Map<String, Object> initialValues,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        huggingFaceServiceProvider.overrideWithValue(FakeScreenshotService()),
      ],
      child: const AiModelGuideApp(),
    ),
  );
  await tester.pumpAndSettle();
  await _precacheScreenshotAssets(tester);
}

Map<String, Object> _savedStudentValues({bool withFavorites = false}) {
  const profile = StudentProfile(
    name: 'صلاح',
    level: 'طالب جامعي',
    interest: 'الصوت والكلام',
  );

  return <String, Object>{
    'student_profile': jsonEncode(profile.toJson()),
    'theme_mode': 'light',
    if (withFavorites)
      'favorite_models': jsonEncode(
        _sampleModels
            .take(3)
            .map((model) => model.toJson())
            .toList(growable: false),
      ),
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadScreenshotFonts);

  testWidgets('screenshot: onboarding', (tester) async {
    await _pumpScreenshotApp(tester, <String, Object>{'theme_mode': 'light'});

    await tester.enterText(find.byType(TextFormField).first, 'صلاح');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(AiModelGuideApp),
      matchesGoldenFile('../docs/screenshots/01-onboarding.png'),
    );
  }, skip: !_screenshotFontsAvailable);

  testWidgets('screenshot: home categories', (tester) async {
    await _pumpScreenshotApp(tester, _savedStudentValues());

    await expectLater(
      find.byType(AiModelGuideApp),
      matchesGoldenFile('../docs/screenshots/02-home-categories.png'),
    );
  }, skip: !_screenshotFontsAvailable);

  testWidgets('screenshot: explore filters and results', (tester) async {
    await _pumpScreenshotApp(tester, _savedStudentValues());

    await tester.tap(find.text('اكتشف'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'حوّل الكلام لنص'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'العربية'));
    await tester.pumpAndSettle();

    // Compact filter panel: summary and first result are already visible.

    await expectLater(
      find.byType(AiModelGuideApp),
      matchesGoldenFile('../docs/screenshots/03-explore-filters.png'),
    );
  }, skip: !_screenshotFontsAvailable);

  testWidgets('screenshot: model details', (tester) async {
    await _pumpScreenshotApp(tester, _savedStudentValues(withFavorites: true));

    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('openai/whisper-large-v3'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AiModelGuideApp),
      matchesGoldenFile('../docs/screenshots/04-model-details.png'),
    );
  }, skip: !_screenshotFontsAvailable);

  testWidgets('screenshot: favorites', (tester) async {
    await _pumpScreenshotApp(tester, _savedStudentValues(withFavorites: true));

    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AiModelGuideApp),
      matchesGoldenFile('../docs/screenshots/05-favorites.png'),
    );
  }, skip: !_screenshotFontsAvailable);
}
