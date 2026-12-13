import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/formatters.dart';
import '../core/utils/model_links.dart';
import '../models/ai_model.dart';
import '../models/model_category.dart';
import '../providers/app_providers.dart';
import '../providers/favorites_provider.dart';
import '../widgets/state_views.dart';

/// Model details. Normally receives the model through go_router `extra`;
/// if opened by a direct link, it loads the model by the id in the path.
class ModelDetailsScreen extends ConsumerWidget {
  const ModelDetailsScreen({super.key, required this.modelId, this.model});

  final String modelId;
  final AiModel? model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (model != null) return _DetailsBody(model: model!);

    final asyncModel = ref.watch(modelByIdProvider(modelId));
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل النموذج')),
      body: asyncModel.when(
        loading: () => const LoadingView(message: 'جاري تحميل النموذج...'),
        error: (error, stackTrace) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(modelByIdProvider(modelId)),
        ),
        data: (loadedModel) => _DetailsBody(model: loadedModel),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  const _DetailsBody({required this.model});

  final AiModel model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((item) => item.id == model.id);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل النموذج')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: <Widget>[
                Image.asset(
                  ModelCategory.assetForTask(
                    model.task,
                    supportsArabic: model.supportsArabic,
                  ),
                  height: (MediaQuery.sizeOf(context).height * 0.24).clamp(
                    160.0,
                    220.0,
                  ),
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  right: 18,
                  left: 18,
                  bottom: 18,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          model.id,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Chip(
                avatar: const Icon(Icons.task_alt, size: 18),
                label: Text(ModelCategory.taskLabel(model.task)),
              ),
              if (model.supportsArabic)
                const Chip(
                  avatar: Icon(Icons.language, size: 18),
                  label: Text('يدعم العربية'),
                ),
              if (model.libraryName != null)
                Chip(
                  avatar: const Icon(Icons.code, size: 18),
                  label: Text(model.libraryName!),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _ModelActions(model: model),
          const SizedBox(height: 16),
          _InstallSection(model: model),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: <Widget>[
                  _StatCard(
                    icon: Icons.download_outlined,
                    label: 'التحميلات',
                    value: Formatters.compactNumber(model.downloads),
                  ),
                  _StatCard(
                    icon: Icons.favorite_border,
                    label: 'الإعجاب',
                    value: Formatters.compactNumber(model.likes),
                  ),
                  _StatCard(
                    icon: Icons.calendar_month_outlined,
                    label: 'تاريخ الإنشاء',
                    value: Formatters.date(model.createdAt),
                  ),
                  _StatCard(
                    icon: Icons.verified_user_outlined,
                    label: 'الترخيص',
                    value: model.license ?? 'غير مذكور',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text('عن هذا النموذج', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'هذا النموذج مخصص لمهمة «${ModelCategory.taskLabel(model.task)}». '
            'عدد التحميلات والإعجاب يساعدك تقارن شعبيته، لكن قبل استخدامه في مشروعك '
            'راجع الترخيص والوسوم وتأكد إنه مناسب للغتك وبياناتك.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (model.owner != null) ...<Widget>[
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                const Icon(Icons.account_circle_outlined),
                const SizedBox(width: 8),
                const Text('الناشر:'),
                const SizedBox(width: 6),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      model.owner!,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('الوسوم', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (model.tags.isEmpty)
            const Text('لا توجد وسوم متاحة لهذا النموذج.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: model.tags
                  .take(24)
                  .map((tag) => Chip(label: Text(tag)))
                  .toList(growable: false),
            ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(model),
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            label: Text(isFavorite ? 'إزالة من المفضلة' : 'حفظ في المفضلة'),
          ),
        ],
      ),
    );
  }
}

/// Open the model page, or copy the download command, without scrolling.
class _ModelActions extends StatelessWidget {
  const _ModelActions({required this.model});

  final AiModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: () => ModelLinks.openModelPage(context, model),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: const Text(
            'افتح على Hugging Face',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => ModelLinks.copyText(
            context,
            ModelLinks.downloadCommand(model),
            'اتنسخ أمر التحميل. الصقه في الـTerminal.',
          ),
          icon: const Icon(Icons.content_copy, size: 18),
          label: const Text('نسخ أمر التحميل', maxLines: 1, softWrap: false),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: <String>['Noto Sans Arabic'],
            ),
            minimumSize: const Size(64, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}

/// Download command and a short usage snippet, each copyable.
class _InstallSection extends StatelessWidget {
  const _InstallSection({required this.model});

  final AiModel model;

  @override
  Widget build(BuildContext context) {
    final snippet = ModelLinks.usageSnippet(model);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'حمّل واستخدم النموذج',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'نزّل ملفات النموذج على جهازك بالأمر ده (محتاج Hugging Face CLI):',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            _CodeBlock(
              code: ModelLinks.downloadCommand(model),
              copyMessage: 'اتنسخ أمر التحميل. الصقه في الـTerminal.',
            ),
            if (snippet != null) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                'مثال استخدام سريع في Python:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              _CodeBlock(code: snippet, copyMessage: 'اتنسخ مثال الاستخدام.'),
            ],
          ],
        ),
      ),
    );
  }
}

/// Left-to-right monospace code with a copy button.
class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code, required this.copyMessage});

  final String code;
  final String copyMessage;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  code,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontFamily: 'monospace', height: 1.45),
                ),
              ),
            ),
            IconButton(
              tooltip: 'نسخ',
              onPressed: () => ModelLinks.copyText(context, code, copyMessage),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.content_copy, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
