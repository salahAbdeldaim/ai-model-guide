import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../core/utils/model_links.dart';
import '../models/ai_model.dart';
import '../models/model_category.dart';

/// A reusable model row used by Home, Explore, and Favorites.
class ModelCard extends StatelessWidget {
  const ModelCard({
    super.key,
    required this.model,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoritePressed,
  });

  final AiModel model;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
                child: const Icon(Icons.smart_toy_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          model.id,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        Chip(
                          avatar: const Icon(Icons.task_alt, size: 16),
                          label: Text(ModelCategory.taskLabel(model.task)),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        if (model.supportsArabic)
                          const Chip(
                            avatar: Icon(Icons.language, size: 16),
                            label: Text('يدعم العربية'),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: <Widget>[
                        _Stat(
                          icon: Icons.download_outlined,
                          label:
                              '${Formatters.compactNumber(model.downloads)} تحميل',
                        ),
                        _Stat(
                          icon: Icons.favorite_border,
                          label:
                              '${Formatters.compactNumber(model.likes)} إعجاب',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    tooltip: isFavorite ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
                    onPressed: onFavoritePressed,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? colorScheme.tertiary : null,
                    ),
                  ),
                  IconButton(
                    tooltip: 'افتح على Hugging Face',
                    onPressed: () => ModelLinks.openModelPage(context, model),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.open_in_new, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
