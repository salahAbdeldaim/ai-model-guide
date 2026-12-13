import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/ai_model.dart';

/// Links and copyable commands for using a model outside the app.
///
/// Keeping this in one small file means the model card and the details
/// screen build the Hugging Face URL and the download command the same way.
class ModelLinks {
  const ModelLinks._();

  /// The model's page on Hugging Face, e.g.
  /// `https://huggingface.co/openai/whisper-large-v3`.
  static Uri huggingFaceUri(AiModel model) {
    return Uri.https('huggingface.co', '/${model.id}');
  }

  /// Command that downloads the model files with the Hugging Face CLI.
  static String downloadCommand(AiModel model) => 'hf download ${model.id}';

  /// A short Python snippet for running the model, when we know enough
  /// about its task/library to write one that makes sense.
  static String? usageSnippet(AiModel model) {
    final task = model.task;
    if (task == null) return null;

    if (model.libraryName == 'diffusers' || task == 'text-to-image') {
      return 'from diffusers import DiffusionPipeline\n'
          '\n'
          'pipe = DiffusionPipeline.from_pretrained("${model.id}")\n'
          'image = pipe("a cat sitting on a chair").images[0]';
    }

    if (model.libraryName == 'transformers' || model.libraryName == null) {
      return 'from transformers import pipeline\n'
          '\n'
          'pipe = pipeline("$task", model="${model.id}")\n'
          'result = pipe("your input here")';
    }

    return null;
  }

  /// Opens the model page in the browser, with a clear message on failure.
  static Future<void> openModelPage(BuildContext context, AiModel model) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        huggingFaceUri(model),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('مش قادرين نفتح صفحة النموذج دلوقتي. جرّب تاني.'),
        ),
      );
    }
  }

  /// Copies [text] to the clipboard and confirms with a snackbar.
  static Future<void> copyText(
    BuildContext context,
    String text,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
