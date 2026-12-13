import 'package:flutter/material.dart';

import '../models/model_category.dart';
import '../models/model_query.dart';

/// Arabic filters for Explore, in three stacked rows.
///
/// الاستخدام / اللغة / الترتيب each get their own horizontally scrollable
/// chip row. The whole panel can be collapsed from its header to give the
/// results more room; the header always shows a one-line summary of the
/// active filters, expanded or not. This widget only draws choices and
/// reports taps; ExploreScreen owns the selected values.
class ExploreFilterGroups extends StatefulWidget {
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
  State<ExploreFilterGroups> createState() => _ExploreFilterGroupsState();
}

class _ExploreFilterGroupsState extends State<ExploreFilterGroups> {
  // Filters are the core of the app, so the panel starts open; the student
  // can fold it away once the choices are set.
  bool _expanded = true;

  String get _summary {
    final parts = <String>[
      if (widget.keyword.isNotEmpty) 'بحث: ${widget.keyword}',
      widget.task == null
          ? 'كل الاستخدامات'
          : ModelCategory.taskLabel(widget.task),
      switch (widget.language) {
        'ar' => 'العربية',
        'en' => 'الإنجليزية',
        _ => 'كل اللغات',
      },
      widget.sort.label,
    ];
    return parts.join('  •  ');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(context),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Divider(height: 12),
                        _ChipRow(
                          label: 'الاستخدام',
                          children: ExploreFilterGroups._taskOptions
                              .map(
                                (option) => _FilterChip(
                                  label: option.label,
                                  selected: widget.task == option.value,
                                  onSelected: () =>
                                      widget.onTaskSelected(option.value),
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 8),
                        _ChipRow(
                          label: 'اللغة',
                          children: ExploreFilterGroups._languageOptions
                              .map(
                                (option) => _FilterChip(
                                  label: option.label,
                                  selected: widget.language == option.value,
                                  onSelected: () =>
                                      widget.onLanguageSelected(option.value),
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 8),
                        _ChipRow(
                          label: 'الترتيب',
                          children: ModelSort.values
                              .map(
                                (option) => _FilterChip(
                                  label: option.label,
                                  selected: widget.sort == option,
                                  onSelected: () =>
                                      widget.onSortSelected(option),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  /// Always-visible header: title, active-filter summary, reset, and the
  /// expand/collapse chevron. Tapping anywhere on it toggles the panel.
  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => setState(() => _expanded = !_expanded),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        child: Row(
          children: <Widget>[
            Icon(Icons.tune, size: 18, color: colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              'الفلاتر',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'مسح الفلاتر',
              onPressed: widget.onClear,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.restart_alt, size: 20),
            ),
            AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 250),
              child: const Icon(Icons.expand_more, size: 22),
            ),
            const SizedBox(width: 4),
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
