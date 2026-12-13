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
  Map<String, Object> initialValues,
) async {
  tester.view.physicalSize = const Size(430, 932);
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

    expect(find.text('عاوز النموذج يعمل إيه؟'), findsOneWidget);
    expect(find.text('الفلاتر الحالية:'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('openai/whisper-large-v3'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('openai/whisper-large-v3'), findsOneWidget);
  });
}
