/// One AI model returned by the Hugging Face API.
///
/// The API does not guarantee that every field exists, so [AiModel.fromJson]
/// uses safe default values instead of force-unwrapping nullable data.
class AiModel {
  const AiModel({
    required this.id,
    required this.downloads,
    required this.likes,
    required this.tags,
    this.task,
    this.libraryName,
    this.createdAt,
    this.isPrivate = false,
  });

  final String id;
  final int downloads;
  final int likes;
  final List<String> tags;
  final String? task;
  final String? libraryName;
  final DateTime? createdAt;
  final bool isPrivate;

  factory AiModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final createdAtText = json['createdAt']?.toString();

    return AiModel(
      id: (json['id'] ?? json['modelId'] ?? 'unknown-model').toString(),
      downloads: _readInt(json['downloads']),
      likes: _readInt(json['likes']),
      tags: rawTags is List
          ? rawTags.map((tag) => tag.toString()).toList(growable: false)
          : const <String>[],
      task: _readNullableText(json['pipeline_tag']),
      libraryName: _readNullableText(json['library_name']),
      createdAt: createdAtText == null
          ? null
          : DateTime.tryParse(createdAtText),
      isPrivate: json['private'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'downloads': downloads,
      'likes': likes,
      'tags': tags,
      'pipeline_tag': task,
      'library_name': libraryName,
      'createdAt': createdAt?.toIso8601String(),
      'private': isPrivate,
    };
  }

  /// The short model name after the owner, for example `bert-base-arabert`.
  String get shortName {
    final parts = id.split('/');
    return parts.length > 1 ? parts.sublist(1).join('/') : id;
  }

  /// The owner or organization before the slash, if the id contains one.
  String? get owner {
    final parts = id.split('/');
    return parts.length > 1 ? parts.first : null;
  }

  /// Hugging Face stores the license as a tag such as `license:mit`.
  String? get license {
    for (final tag in tags) {
      if (tag.startsWith('license:')) {
        return tag.substring('license:'.length);
      }
    }
    return null;
  }

  bool get supportsArabic => tags.contains('ar');

  static int _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _readNullableText(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
