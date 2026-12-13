import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/validators.dart';
import '../models/ai_model.dart';
import '../models/model_query.dart';
import '../providers/explore_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/explore_filters.dart';
import '../widgets/model_card.dart';
import '../widgets/state_views.dart';

/// Explore: optional keyword search plus prominent use-case filters.
///
/// The important discovery path is the Arabic chips. A student can choose
/// «حوّل الكلام لنص» or «نماذج عربية» without knowing a model name or a
/// Hugging Face pipeline name.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery, this.title});

  final ModelQuery? initialQuery;
  final String? title;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _task;
  String? _language;
  ModelSort _sort = ModelSort.downloads;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery;
    _task = initial?.task;
    _language = initial?.language;
    _sort = initial?.sort ?? ModelSort.downloads;
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(exploreProvider);
      if (initial != null) {
        ref.read(exploreProvider.notifier).search(initial);
      } else if (!state.hasLoaded && !state.isLoading) {
        ref.read(exploreProvider.notifier).search(const ModelQuery());
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      ref.read(exploreProvider.notifier).loadMore();
    }
  }

  ModelQuery get _currentQuery {
    return ModelQuery(
      search: _searchController.text.trim(),
      task: _task,
      language: _language,
      sort: _sort,
    );
  }

  void _applyFilters() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(exploreProvider.notifier).search(_currentQuery);
  }

  void _clearFilters() {
    setState(() {
      _task = null;
      _language = null;
      _sort = ModelSort.downloads;
      _searchController.clear();
    });
    ref.read(exploreProvider.notifier).search(const ModelQuery());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exploreProvider);
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? 'اكتشف النماذج')),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: <Widget>[
          _buildSearchForm(context),
          const SizedBox(height: 16),
          ExploreFilterGroups(
            task: _task,
            language: _language,
            sort: _sort,
            onTaskSelected: (value) {
              setState(() => _task = value);
              _applyFilters();
            },
            onLanguageSelected: (value) {
              setState(() => _language = value);
              _applyFilters();
            },
            onSortSelected: (value) {
              setState(() => _sort = value);
              _applyFilters();
            },
          ),
          const SizedBox(height: 12),
          SelectedFiltersSummary(
            task: _task,
            language: _language,
            sort: _sort,
            keyword: _searchController.text.trim(),
            onClear: _clearFilters,
          ),
          const SizedBox(height: 12),
          _buildResults(context, state, favorites),
        ],
      ),
    );
  }

  Widget _buildSearchForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => _applyFilters(),
              decoration: const InputDecoration(
                labelText: 'كلمة بحث اختيارية',
                hintText: 'مثال: whisper أو arabic أو bert',
                prefixIcon: Icon(Icons.search),
              ),
              validator: Validators.searchText,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _applyFilters,
              icon: const Icon(Icons.search),
              label: const Text('ابحث'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    ExploreState state,
    List<AiModel> favorites,
  ) {
    if (state.isLoading && state.models.isEmpty) {
      return const SizedBox(
        height: 320,
        child: LoadingView(message: 'جاري البحث عن نماذج مناسبة...'),
      );
    }

    if (state.errorMessage != null && state.models.isEmpty) {
      return SizedBox(
        height: 340,
        child: ErrorView(
          message: state.errorMessage!,
          onRetry: () => ref.read(exploreProvider.notifier).retry(),
        ),
      );
    }

    if (state.hasLoaded && state.models.isEmpty) {
      return SizedBox(
        height: 340,
        child: EmptyView(
          title: 'لا توجد نتائج مطابقة',
          message: 'جرّب كلمة بحث مختلفة، أو امسح الفلاتر وابدأ من جديد.',
          actionLabel: 'مسح الفلاتر',
          onAction: _clearFilters,
        ),
      );
    }

    return Column(
      children: <Widget>[
        if (state.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MaterialBanner(
              content: Text(state.errorMessage!),
              actions: <Widget>[
                TextButton(
                  onPressed: () => ref.read(exploreProvider.notifier).retry(),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.models.length + 1,
          itemBuilder: (context, index) {
            if (index == state.models.length) {
              return _LoadMoreFooter(
                isLoading: state.isLoadingMore,
                hasMore: state.hasMore,
                onPressed: () => ref.read(exploreProvider.notifier).loadMore(),
              );
            }
            final model = state.models[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ModelCard(
                model: model,
                isFavorite: favorites.any((item) => item.id == model.id),
                onTap: () => context.push(
                  '/model/${Uri.encodeComponent(model.id)}',
                  extra: model,
                ),
                onFavoritePressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(model),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoading,
    required this.hasMore,
    required this.onPressed,
  });

  final bool isLoading;
  final bool hasMore;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text('وصلت لنهاية النتائج.')),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.expand_more),
        label: const Text('تحميل المزيد'),
      ),
    );
  }
}
