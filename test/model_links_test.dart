import 'package:ai_model_guide/core/utils/model_links.dart';
import 'package:ai_model_guide/models/ai_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const whisper = AiModel(
    id: 'openai/whisper-large-v3',
    downloads: 1,
    likes: 1,
    tags: <String>['ar'],
    task: 'automatic-speech-recognition',
    libraryName: 'transformers',
  );

  test('builds the Hugging Face page URL and download command', () {
    expect(
      ModelLinks.huggingFaceUri(whisper).toString(),
      'https://huggingface.co/openai/whisper-large-v3',
    );
    expect(
      ModelLinks.downloadCommand(whisper),
      'hf download openai/whisper-large-v3',
    );
  });

  test('usage snippet uses the pipeline task and model id', () {
    final snippet = ModelLinks.usageSnippet(whisper);
    expect(snippet, contains('from transformers import pipeline'));
    expect(
      snippet,
      contains(
        'pipeline("automatic-speech-recognition", '
        'model="openai/whisper-large-v3")',
      ),
    );
  });

  test('no snippet when the task is unknown', () {
    const unknown = AiModel(
      id: 'someone/mystery',
      downloads: 0,
      likes: 0,
      tags: <String>[],
    );
    expect(ModelLinks.usageSnippet(unknown), isNull);
  });
}
