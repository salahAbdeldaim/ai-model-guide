import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_model.dart';
import '../models/model_query.dart';
import '../services/hugging_face_service.dart';
import 'app_providers.dart';

/// Everything the Explore screen needs to draw itself.
class ExploreState {
  const ExploreState({
    this.query = const ModelQuery(),
    this.models = const <AiModel>[],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.hasLoaded = false,
    this.errorMessage,
  });

  final ModelQuery query;
  final List<AiModel> models;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final bool hasLoaded;
  final String? errorMessage;

  ExploreState copyWith({
    ModelQuery? query,
    List<AiModel>? models,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    bool? hasLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExploreState(
      query: query ?? this.query,
      models: models ?? this.models,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

/// Search, filters, retry, and pagination logic for Explore.
///
/// The screen only sends user actions here and draws the resulting state.
class ExploreNotifier extends Notifier<ExploreState> {
  static const int pageSize = 20;

  @override
  ExploreState build() => const ExploreState();

  Future<void> search(ModelQuery query) async {
    state = ExploreState(query: query, isLoading: true);
    await _loadFirstPage(query);
  }

  Future<void> retry() => search(state.query);

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final nextPage = await ref
          .read(huggingFaceServiceProvider)
          .fetchModels(state.query, limit: pageSize, skip: state.models.length);
      state = state.copyWith(
        models: <AiModel>[...state.models, ...nextPage],
        isLoadingMore: false,
        hasMore: nextPage.length == pageSize,
      );
    } on AppException catch (error) {
      state = state.copyWith(isLoadingMore: false, errorMessage: error.message);
    }
  }

  Future<void> _loadFirstPage(ModelQuery query) async {
    try {
      final models = await ref
          .read(huggingFaceServiceProvider)
          .fetchModels(query, limit: pageSize);
      state = ExploreState(
        query: query,
        models: models,
        hasMore: models.length == pageSize,
        hasLoaded: true,
      );
    } on AppException catch (error) {
      state = ExploreState(
        query: query,
        hasLoaded: true,
        errorMessage: error.message,
      );
    }
  }
}

final exploreProvider = NotifierProvider<ExploreNotifier, ExploreState>(
  ExploreNotifier.new,
);
