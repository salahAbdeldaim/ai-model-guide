import 'model_query.dart';

/// A plain-Arabic use case that opens Explore with ready-made filters.
///
/// The wording is intentionally task-first: a student chooses what they want
/// to build, not a Hugging Face pipeline name they may not know yet.
class ModelCategory {
  const ModelCategory({
    required this.title,
    required this.subtitle,
    required this.example,
    required this.assetPath,
    required this.query,
  });

  final String title;
  final String subtitle;
  final String example;
  final String assetPath;
  final ModelQuery query;

  static const List<ModelCategory> all = <ModelCategory>[
    ModelCategory(
      title: 'حوّل الكلام لنص',
      subtitle: 'اسمع الصوت واكتبه تلقائيًا',
      example: 'مثال: تفريغ محاضرة أو اجتماع صوتي.',
      assetPath: 'assets/images/speech_recognition.png',
      query: ModelQuery(task: 'automatic-speech-recognition'),
    ),
    ModelCategory(
      title: 'حوّل النص لصوت',
      subtitle: 'خلي التطبيق ينطق النص',
      example: 'مثال: قارئ صوتي للمقالات والكتب.',
      assetPath: 'assets/images/text_to_speech.png',
      query: ModelQuery(task: 'text-to-speech'),
    ),
    ModelCategory(
      title: 'لخّص نص',
      subtitle: 'اختصر الكلام الطويل في نقاط',
      example: 'مثال: تلخيص مقال أو بحث قبل المذاكرة.',
      assetPath: 'assets/images/summarization.png',
      query: ModelQuery(task: 'summarization'),
    ),
    ModelCategory(
      title: 'ترجم',
      subtitle: 'انقل النص بين اللغات',
      example: 'مثال: ترجمة وصف منتج أو فقرة من بحث.',
      assetPath: 'assets/images/translation.png',
      query: ModelQuery(task: 'translation'),
    ),
    ModelCategory(
      title: 'ولّد نص / شات',
      subtitle: 'اكتب وحاور وولّد أفكار',
      example: 'مثال: مساعد يكتب مسودة أو يرد على أسئلة.',
      assetPath: 'assets/images/text_generation.png',
      query: ModelQuery(task: 'text-generation'),
    ),
    ModelCategory(
      title: 'صنّف صور',
      subtitle: 'اعرف الصورة دي فيها إيه',
      example: 'مثال: التفرقة بين صور القطط والكلاب.',
      assetPath: 'assets/images/image_classification.png',
      query: ModelQuery(task: 'image-classification'),
    ),
    ModelCategory(
      title: 'ولّد صور',
      subtitle: 'حوّل الوصف المكتوب لصورة',
      example: 'مثال: صورة توضيحية لعرض تقديمي.',
      assetPath: 'assets/images/image_generation.png',
      query: ModelQuery(task: 'text-to-image'),
    ),
    ModelCategory(
      title: 'نماذج عربية',
      subtitle: 'نماذج تدعم اللغة العربية',
      example: 'مثال: نموذج يفهم تعليقات عربية.',
      assetPath: 'assets/images/arabic_models.png',
      query: ModelQuery(language: 'ar'),
    ),
  ];

  /// Picks a suitable local illustration for a model details header.
  static String assetForTask(String? task, {bool supportsArabic = false}) {
    if (supportsArabic) return 'assets/images/arabic_models.png';
    return switch (task) {
      'text-to-image' => 'assets/images/image_generation.png',
      'image-classification' => 'assets/images/image_classification.png',
      'automatic-speech-recognition' ||
      'audio-classification' => 'assets/images/speech_recognition.png',
      'text-to-speech' => 'assets/images/text_to_speech.png',
      'translation' => 'assets/images/translation.png',
      'summarization' => 'assets/images/summarization.png',
      _ => 'assets/images/text_generation.png',
    };
  }

  /// Friendly Arabic names for the tasks used in this project.
  static String taskLabel(String? task) {
    return switch (task) {
      'text-generation' => 'توليد النصوص',
      'text-classification' => 'تصنيف النصوص',
      'text-to-image' => 'توليد الصور',
      'image-classification' => 'تصنيف الصور',
      'automatic-speech-recognition' => 'تحويل الكلام إلى نص',
      'text-to-speech' => 'تحويل النص إلى صوت',
      'translation' => 'الترجمة',
      'summarization' => 'التلخيص',
      'question-answering' => 'الإجابة عن الأسئلة',
      null || '' => 'مهمة غير محددة',
      _ => task,
    };
  }
}
