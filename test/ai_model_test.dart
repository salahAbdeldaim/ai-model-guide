import 'package:ai_model_guide/core/utils/formatters.dart';
import 'package:ai_model_guide/core/utils/validators.dart';
import 'package:ai_model_guide/models/ai_model.dart';
import 'package:ai_model_guide/models/model_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiModel.fromJson', () {
    test('reads a normal Hugging Face response', () {
      final model = AiModel.fromJson(<String, dynamic>{
        'id': 'openai/whisper-large-v3',
        'downloads': 123456,
        'likes': 789,
        'tags': <String>['ar', 'license:mit'],
        'pipeline_tag': 'automatic-speech-recognition',
        'library_name': 'transformers',
        'createdAt': '2023-11-01T00:00:00.000Z',
        'private': false,
      });

      expect(model.owner, 'openai');
      expect(model.shortName, 'whisper-large-v3');
      expect(model.downloads, 123456);
      expect(model.license, 'mit');
      expect(model.supportsArabic, isTrue);
      expect(model.createdAt?.year, 2023);
    });

    test('uses safe defaults when fields are missing', () {
      final model = AiModel.fromJson(<String, dynamic>{'modelId': 'a/b'});

      expect(model.id, 'a/b');
      expect(model.downloads, 0);
      expect(model.likes, 0);
      expect(model.tags, isEmpty);
      expect(model.task, isNull);
      expect(model.license, isNull);
    });

    test('toJson can be read back for favorites storage', () {
      const original = AiModel(
        id: 'owner/model',
        downloads: 10,
        likes: 2,
        tags: <String>['ar'],
        task: 'translation',
      );

      final restored = AiModel.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.downloads, original.downloads);
      expect(restored.task, original.task);
      expect(restored.supportsArabic, isTrue);
    });
  });

  group('ModelQuery', () {
    test('builds Hugging Face query parameters from filters', () {
      const query = ModelQuery(
        search: 'whisper',
        task: 'automatic-speech-recognition',
        language: 'ar',
        sort: ModelSort.likes,
      );

      expect(query.toQueryParameters(limit: 20, skip: 40), <String, dynamic>{
        'search': 'whisper',
        'pipeline_tag': 'automatic-speech-recognition',
        'filter': 'ar',
        'sort': 'likes',
        'direction': -1,
        'limit': 20,
        'skip': 40,
      });
    });
  });

  group('Validators and formatters', () {
    test('validates the student name', () {
      expect(Validators.studentName(''), isNotNull);
      expect(Validators.studentName('س'), isNotNull);
      expect(Validators.studentName('صلاح'), isNull);
    });

    test('formats compact numbers', () {
      expect(Formatters.compactNumber(950), '950');
      expect(Formatters.compactNumber(12500), '12.5K');
      expect(Formatters.compactNumber(2400000), '2.4M');
    });
  });
}
