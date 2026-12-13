import 'package:flutter/material.dart';

import '../models/model_category.dart';
import '../models/model_query.dart';

/// Compact Arabic filters for Explore.
///
/// The choices live in two horizontally scrollable chip rows inside one
/// panel, so the results stay visible instead of hiding below a wall of
/// stacked chips. This widget only draws choices and reports taps;
/// ExploreScreen owns the selected values.
class ExploreFilterGroups extends StatelessWidget {
  const ExploreFilterGroups({
    super.key,
    required this.task,
    required this.language,
    required this.sort,
    required this.keyword,
    required this.onTaskSelected,
    required this.onLanguageSelected,
    required this.onSortSelected,
    required this.onClear,
  });

  final String? task;
  final String? language;
  final ModelSort sort;
  final String keyword;
  final ValueChanged<String?> onTaskSelected;
  final ValueChanged<String?> onLanguageSelected;
  final ValueChanged<ModelSort> onSortSelected;
  final VoidCallback onClear;

  static const List<ExploreFilterOption> _taskOptions = <ExploreFilterOption>[
    ExploreFilterOption(label: 'الكل', value: null),
    ExploreFilterOption(
      label: 'حوّل الكلام لنص',
      value: 'automatic-speech-recognition',
    ),
    ExploreFilterOption(label: 'حوّل النص لصوت', value: 'text-to-speech'),
    ExploreFilterOption(label: 'لخّص نص', value: 'summarization'),
    ExploreFilterOption(label: 'ترجم', value: 'translation'),
    ExploreFilterOption(label: 'ولّد نص / شات', value: 'text-generation'),
    ExploreFilterOption(label: 'صنّف صور', value: 'image-classification'),
    ExploreFilterOption(label: 'ولّد صور', value: 'text-to-image'),
  ];

  static const List<ExploreFilterOption> _languageOptions =
      <ExploreFilterOption>[
        ExploreFilterOption(label: 'الكل', value: null),
        ExploreFilterOption(label: 'العربية', value: 'ar'),
        ExploreFilterOption(label: 'الإنجليزية', value: 'en'),
      ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _ChipRow(
              label: 'الاستخدام',
              children: _taskOptions
                  .map(
                    (option) => _FilterChip(
                      label: option.label,
                      selected: task == option.value,
                      onSelected: () => onTaskSelected(option.value),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 8),
            _ChipRow(
              label: 'اللغة',
              children: <Widget>[
                ..._languageOptions.map(
                  (option) => _FilterChip(
                    label: option.label,
                    selected: language == option.value,
                    onSelected: () => onLanguageSelected(option.value),
                  ),
                ),
                _RowDivider(),
                const _RowLabel('الترتيب'),
                ...ModelSort.values.map(
                  (option) => _FilterChip(
                    label: option.label,
                    selected: sort == option,
                    onSelected: () => onSortSelected(option),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            _ActiveSummary(
              task: task,
              language: language,
              sort: sort,
              keyword: keyword,
              onClear: onClear,
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreFilterOption {
  const ExploreFilterOption({required this.label, required this.value});

  final String label;
  final String? value;
}

/// One labelled, horizontally scrollable row of chips.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(width: 68, child: _RowLabel(label)),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (var i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 6),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// Small chip with a clear selected state in both themes.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
      ),
      selectedColor: colorScheme.primary,
      backgroundColor: colorScheme.surface,
      side: BorderSide(
        color: selected ? colorScheme.primary : colorScheme.outlineVariant,
      ),
    );
  }
}

/// One-line summary of the active filters, with a reset button.
class _ActiveSummary extends StatelessWidget {
  const _ActiveSummary({
    required this.task,
    required this.language,
    required this.sort,
    required this.keyword,
    required this.onClear,
  });

  final String? task;
  final String? language;
  final ModelSort sort;
  final String keyword;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      if (keyword.isNotEmpty) 'بحث: $keyword',
      task == null ? 'كل الاستخدامات' : ModelCategory.taskLabel(task),
      switch (language) {
        'ar' => 'العربية',
        'en' => 'الإنجليزية',
        _ => 'كل اللغات',
      },
      sort.label,
    ];
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: <Widget>[
        Icon(Icons.tune, size: 16, color: colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            parts.join('  •  '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'مسح الفلاتر',
          onPressed: onClear,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.restart_alt, size: 20),
        ),
      ],
    );
  }
}
