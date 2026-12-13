import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/ai_model.dart';
import '../models/model_category.dart';
import '../providers/app_providers.dart';
import '../providers/favorites_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/model_card.dart';
import '../widgets/section_title.dart';
import '../widgets/state_views.dart';

/// Home: greeting, plain-Arabic use cases, and trending models.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final trending = ref.watch(trendingModelsProvider);
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('دليل نماذج AI')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(trendingModelsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: <Widget>[
            _HeroHeader(name: profile?.name ?? 'صديقنا'),
            const SizedBox(height: 22),
            const SectionTitle(
              title: 'عاوز تبني إيه؟',
              subtitle: 'اختر الاستخدام، وهنفلتر النماذج المناسبة لك.',
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900
                    ? 4
                    : constraints.maxWidth >= 600
                    ? 3
                    : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ModelCategory.all.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    // Wider cards on phones: less vertical space, and the
                    // title/subtitle still fit without overflow.
                    childAspectRatio: columns == 2 ? 0.98 : 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final category = ModelCategory.all[index];
                    return CategoryCard(
                      category: category,
                      onTap: () => _openCategory(context, category),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 26),
            SectionTitle(
              title: 'نماذج مشهورة دلوقتي',
              subtitle: 'مرتبة حسب عدد التحميلات على Hugging Face.',
              actionLabel: 'اكتشف الكل',
              onAction: () => context.go('/explore'),
            ),
            const SizedBox(height: 16),
            trending.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: LoadingView(message: 'جاري تحميل النماذج المشهورة...'),
              ),
              error: (error, stackTrace) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: ErrorView(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(trendingModelsProvider),
                ),
              ),
              data: (models) {
                if (models.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد نماذج حاليًا',
                    message: 'جرّب تحديث الصفحة بعد قليل.',
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: models.length,
                  itemBuilder: (context, index) {
                    final model = models[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ModelCard(
                        model: model,
                        isFavorite: favorites.any(
                          (item) => item.id == model.id,
                        ),
                        onTap: () => _openModel(context, model),
                        onFavoritePressed: () =>
                            ref.read(favoritesProvider.notifier).toggle(model),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openCategory(BuildContext context, ModelCategory category) {
    final parameters = <String, String>{
      if (category.query.task != null) 'task': category.query.task!,
      if (category.query.language != null) 'language': category.query.language!,
      'title': category.title,
    };
    context.go(Uri(path: '/explore', queryParameters: parameters).toString());
  }

  void _openModel(BuildContext context, AiModel model) {
    context.push('/model/${Uri.encodeComponent(model.id)}', extra: model);
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (screenHeight * 0.24).clamp(150.0, 220.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: <Widget>[
          Image.asset(
            'assets/images/hero.png',
            height: heroHeight,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: <Color>[
                    colorScheme.primary.withValues(alpha: 0.88),
                    colorScheme.primary.withValues(alpha: 0.18),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 22,
            left: 22,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أهلًا يا $name 👋',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: colorScheme.onPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'اكتشف نموذج AI حسب اللي عاوز تعمله، مش حسب اسمه التقني.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colorScheme.onPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
