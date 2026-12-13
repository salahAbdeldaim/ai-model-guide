/// Filters sent to the Hugging Face models endpoint.
///
/// Keeping the filters in one small object makes the explore screen and the
/// service easier to explain: the UI changes this object, and the service
/// converts it to query parameters.
class ModelQuery {
  const ModelQuery({
    this.search = '',
    this.task,
    this.language,
    this.sort = ModelSort.downloads,
  });

  final String search;
  final String? task;
  final String? language;
  final ModelSort sort;

  ModelQuery copyWith({
    String? search,
    String? task,
    bool clearTask = false,
    String? language,
    bool clearLanguage = false,
    ModelSort? sort,
  }) {
    return ModelQuery(
      search: search ?? this.search,
      task: clearTask ? null : task ?? this.task,
      language: clearLanguage ? null : language ?? this.language,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toQueryParameters({
    required int limit,
    required int skip,
  }) {
    return <String, dynamic>{
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (task != null) 'pipeline_tag': task,
      if (language != null) 'filter': language,
      'sort': sort.apiValue,
      'direction': -1,
      'limit': limit,
      'skip': skip,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is ModelQuery &&
        other.search == search &&
        other.task == task &&
        other.language == language &&
        other.sort == sort;
  }

  @override
  int get hashCode => Object.hash(search, task, language, sort);
}

enum ModelSort {
  downloads('downloads', 'الأكثر تحميلًا'),
  likes('likes', 'الأكثر إعجابًا');

  const ModelSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}
