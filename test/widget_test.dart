import 'dart:convert';

import 'package:ai_model_guide/app.dart';
import 'package:ai_model_guide/models/ai_model.dart';
import 'package:ai_model_guide/models/model_query.dart';
import 'package:ai_model_guide/models/student_profile.dart';
import 'package:ai_model_guide/providers/app_providers.dart';
import 'package:ai_model_guide/services/hugging_face_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeHuggingFaceService extends HuggingFaceService {
  FakeHuggingFaceService() : super(Dio());

  static const AiModel sampleModel = AiModel(
    id: 'openai/whisper-large-v3',
    downloads: 100000,
    likes: 500,
    tags: <String>['ar', 'license:mit'],
    task: 'automatic-speech-recognition',
    libraryName: 'transformers',
  );

  @override
  Future<List<AiModel>> fetchTrending({int limit = 8}) async {
    return const <AiModel>[sampleModel];
  }

  @override
  Future<List<AiModel>> fetchModels(
    ModelQuery query, {
    int limit = 20,
    int skip = 0,
  }) async {
    return const <AiModel>[sampleModel];
  }
}

Future<void> pumpApp(
  WidgetTester tester,
  Map<String, Object> initialValues, {
  Size size = const Size(430, 932),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        huggingFaceServiceProvider.overrideWithValue(FakeHuggingFaceService()),
      ],
      child: const AiModelGuideApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guard sends a new student to onboarding and validates name', (
    tester,
  ) async {
    await pumpApp(tester, <String, Object>{});

    expect(find.text('دليل نماذج AI'), findsOneWidget);
    expect(find.text('ابدأ الاكتشاف'), findsOneWidget);

    await tester.tap(find.text('ابدأ الاكتشاف'));
    await tester.pumpAndSettle();

    expect(find.text('من فضلك اكتب اسمك.'), findsOneWidget);
  });

  testWidgets('saved profile opens home and category opens filtered explore', (
    tester,
  ) async {
    const profile = StudentProfile(
      name: 'صلاح',
      level: 'طالب جامعي',
      interest: 'الصوت والكلام',
    );
    await pumpApp(tester, <String, Object>{
      'student_profile': jsonEncode(profile.toJson()),
    });

    expect(find.textContaining('أهلًا يا صلاح'), findsOneWidget);
    expect(find.text('حوّل الكلام لنص'), findsOneWidget);

    await tester.tap(find.text('حوّل الكلام لنص'));
    await tester.pumpAndSettle();

    expect(find.text('الاستخدام'), findsOneWidget);
    // Compact filters: the first result is visible without scrolling.
    expect(find.text('openai/whisper-large-v3'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('openai/whisper-large-v3')).dy,
      lessThan(932 * 0.6),
    );
  });

  testWidgets('filter panel collapses and expands from its header', (
    tester,
  ) async {
    const profile = StudentProfile(
      name: 'صلاح',
      level: 'طالب جامعي',
      interest: 'الصوت والكلام',
    );
    await pumpApp(tester, <String, Object>{
      'student_profile': jsonEncode(profile.toJson()),
    });

    await tester.tap(find.text('اكتشف'));
    await tester.pumpAndSettle();

    // Three stacked rows, open by default.
    expect(find.text('الفلاتر'), findsOneWidget);
    expect(find.text('الاستخدام'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('الترتيب'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsWidgets);

    // Collapse: chips disappear, header and summary stay.
    await tester.tap(find.text('الفلاتر'));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('الفلاتر'), findsOneWidget);
    expect(find.textContaining('كل الاستخدامات'), findsOneWidget);

    // Expand again.
    await tester.tap(find.text('الفلاتر'));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('app bar theme button toggles dark mode', (tester) async {
    const profile = StudentProfile(
      name: 'صلاح',
      level: 'طالب جامعي',
      interest: 'الصوت والكلام',
    );
    await pumpApp(tester, <String, Object>{
      'student_profile': jsonEncode(profile.toJson()),
      'theme_mode': 'light',
    });

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.light);
    expect(find.byTooltip('الوضع الليلي'), findsOneWidget);

    await tester.tap(find.byTooltip('الوضع الليلي'));
    await tester.pumpAndSettle();

    expect(app().themeMode, ThemeMode.dark);
    expect(find.byTooltip('الوضع النهاري'), findsOneWidget);

    await tester.tap(find.byTooltip('الوضع النهاري'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.light);
  });

  testWidgets('onboarding fits a short phone screen without scrolling', (
    tester,
  ) async {
    await pumpApp(tester, <String, Object>{}, size: const Size(390, 700));

    final button = find.text('ابدأ الاكتشاف');
    expect(button, findsOneWidget);
    // Fully inside the 700px-high viewport, not cut off at the bottom.
    expect(tester.getBottomLeft(button).dy, lessThan(700));
    expect(tester.takeException(), isNull);
  });
}
