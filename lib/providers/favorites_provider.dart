import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_model.dart';
import 'app_providers.dart';

/// Favorite models, persisted as full JSON objects in SharedPreferences.
class FavoritesNotifier extends Notifier<List<AiModel>> {
  @override
  List<AiModel> build() {
    return ref.watch(localStorageServiceProvider).readFavorites();
  }

  bool isFavorite(String modelId) {
    return state.any((model) => model.id == modelId);
  }

  Future<void> toggle(AiModel model) async {
    final updated = isFavorite(model.id)
        ? state.where((item) => item.id != model.id).toList(growable: false)
        : <AiModel>[model, ...state];
    await _save(updated);
  }

  Future<void> remove(String modelId) async {
    final updated = state
        .where((model) => model.id != modelId)
        .toList(growable: false);
    await _save(updated);
  }

  Future<void> _save(List<AiModel> favorites) async {
    state = favorites;
    await ref.read(localStorageServiceProvider).saveFavorites(favorites);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<AiModel>>(
  FavoritesNotifier.new,
);
