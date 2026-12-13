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
import '../widgets/theme_toggle_button.dart';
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
      appBar: AppBar(
        title: const Text('دليل نماذج AI'),
        actions: const <Widget>[ThemeToggleButton()],
      ),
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

/// Clean greeting card.
///
/// The greeting text sits on a plain themed surface so it stays readable;
/// the illustration is a small separate thumbnail beside the text instead
/// of a busy background behind it.
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            colorScheme.primaryContainer,
            colorScheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // On very narrow screens the thumbnail would squeeze the text,
            // so the greeting gets the full card width instead.
            final showThumbnail = constraints.maxWidth >= 290;
            return Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'أهلًا يا $name 👋',
                        style: textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'اكتشف نموذج AI حسب اللي عاوز تعمله، '
                        'مش حسب اسمه التقني.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showThumbnail) ...<Widget>[
                  const SizedBox(width: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/hero.png',
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
