import 'package:flutter/material.dart';

import '../models/model_category.dart';
import '../models/model_query.dart';

/// Prominent Arabic filter chips for Explore.
///
/// This widget only draws choices and reports taps. ExploreScreen owns the
/// selected values and ExploreNotifier owns loading the results.
class ExploreFilterGroups extends StatelessWidget {
  const ExploreFilterGroups({
    super.key,
    required this.task,
    required this.language,
    required this.sort,
    required this.onTaskSelected,
    required this.onLanguageSelected,
    required this.onSortSelected,
  });

  final String? task;
  final String? language;
  final ModelSort sort;
  final ValueChanged<String?> onTaskSelected;
  final ValueChanged<String?> onLanguageSelected;
  final ValueChanged<ModelSort> onSortSelected;

  static const List<ExploreFilterOption> _taskOptions = <ExploreFilterOption>[
    ExploreFilterOption(label: 'كل الاستخدامات', value: null),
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
        ExploreFilterOption(label: 'كل اللغات', value: null),
        ExploreFilterOption(label: 'العربية', value: 'ar'),
        ExploreFilterOption(label: 'الإنجليزية', value: 'en'),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FilterGroup(
          title: 'عاوز النموذج يعمل إيه؟',
          options: _taskOptions,
          selectedValue: task,
          onSelected: onTaskSelected,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _FilterGroup(
                title: 'اللغة',
                options: _languageOptions,
                selectedValue: language,
                onSelected: onLanguageSelected,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SortFilterGroup(
                selectedSort: sort,
                onSelected: onSortSelected,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ExploreFilterOption {
  const ExploreFilterOption({required this.label, required this.value});

  final String label;
  final String? value;
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final String title;
  final List<ExploreFilterOption> options;
  final String? selectedValue;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options
              .map(
                (option) => ChoiceChip(
                  label: Text(option.label),
                  selected: selectedValue == option.value,
                  onSelected: (_) => onSelected(option.value),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _SortFilterGroup extends StatelessWidget {
  const _SortFilterGroup({
    required this.selectedSort,
    required this.onSelected,
  });

  final ModelSort selectedSort;
  final ValueChanged<ModelSort> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('الترتيب', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ModelSort.values
              .map(
                (sort) => ChoiceChip(
                  label: Text(sort.label),
                  selected: selectedSort == sort,
                  onSelected: (_) => onSelected(sort),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class SelectedFiltersSummary extends StatelessWidget {
  const SelectedFiltersSummary({
    super.key,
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
    final labels = <String>[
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'الفلاتر الحالية:',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  ...labels.map((label) => Chip(label: Text(label))),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.restart_alt),
              label: const Text('مسح'),
            ),
          ],
        ),
      ),
    );
  }
}
