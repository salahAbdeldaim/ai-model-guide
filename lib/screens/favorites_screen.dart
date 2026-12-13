import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/favorites_provider.dart';
import '../widgets/model_card.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle_button.dart';

/// Persisted favorite models.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        actions: const <Widget>[ThemeToggleButton()],
      ),
      body: favorites.isEmpty
          ? EmptyView(
              icon: Icons.favorite_border,
              title: 'لسه مفيش نماذج محفوظة',
              message:
                  'اضغط قلب أي نموذج يعجبك، وهتلاقيه هنا حتى بعد قفل التطبيق.',
              actionLabel: 'اكتشف النماذج',
              onAction: () => context.go('/explore'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final model = favorites[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ModelCard(
                    model: model,
                    isFavorite: true,
                    onTap: () => context.push(
                      '/model/${Uri.encodeComponent(model.id)}',
                      extra: model,
                    ),
                    onFavoritePressed: () =>
                        ref.read(favoritesProvider.notifier).remove(model.id),
                  ),
                );
              },
            ),
    );
  }
}
