import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_model.dart';
import '../services/hugging_face_service.dart';
import '../services/local_storage_service.dart';

/// Overridden in `main()` after SharedPreferences has finished loading.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences must be provided in main().');
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://huggingface.co',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const <String, Object>{'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final huggingFaceServiceProvider = Provider<HuggingFaceService>((ref) {
  return HuggingFaceService(ref.watch(dioProvider));
});

/// Home-screen trending models. FutureProvider exposes loading/error/data.
final trendingModelsProvider = FutureProvider<List<AiModel>>((ref) {
  return ref.watch(huggingFaceServiceProvider).fetchTrending();
});

/// Used only when the details route is opened without an `extra` object.
final modelByIdProvider = FutureProvider.family<AiModel, String>((ref, id) {
  return ref.watch(huggingFaceServiceProvider).fetchModelById(id);
});
