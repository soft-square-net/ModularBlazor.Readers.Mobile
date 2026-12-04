import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/readers_api.dart';
import '../api/search.dart';
import 'providers.dart';

class SearchState {
  const SearchState({
    this.query,
    this.items = const [],
    this.next,
    this.total = 0,
    this.fuzzy = false,
    this.topics = const [],
    this.facets,
    this.loading = false,
    this.error,
  });

  /// Null before the first search.
  final SearchQuery? query;
  final List<SearchHit> items;
  final String? next;
  final int total;
  final bool fuzzy;
  final List<Topic> topics;
  final SearchFacets? facets;
  final bool loading;
  final Object? error;

  bool get done => next == null;
}

/// The search screen's results: a new query starts over (facets come with its first page), [more] follows the cursor.
class SearchController extends Notifier<SearchState> {
  @override
  SearchState build() {
    ref.watch(cultureProvider);
    return const SearchState();
  }

  Future<void> run(SearchQuery query) async {
    if (query.q.trim().isEmpty) return;
    state = SearchState(query: query, loading: true, facets: state.query?.q == query.q ? state.facets : null);
    try {
      final page = await ref.read(apiProvider).search(query, ref.read(cultureProvider));
      if (state.query != query) return;
      state = SearchState(
        query: query,
        items: page.items,
        next: page.next,
        total: page.total,
        fuzzy: page.fuzzy,
        topics: page.topics,
        facets: page.facets,
      );
    } catch (e) {
      if (state.query == query) state = SearchState(query: query, error: e, facets: state.facets);
    }
  }

  Future<void> more() async {
    final query = state.query;
    if (query == null || state.loading || state.next == null) return;
    final before = state;
    state = SearchState(
      query: query,
      items: before.items,
      next: before.next,
      total: before.total,
      fuzzy: before.fuzzy,
      topics: before.topics,
      facets: before.facets,
      loading: true,
    );
    try {
      final page = await ref.read(apiProvider).search(query, ref.read(cultureProvider), cursor: before.next);
      if (state.query != query) return;
      final seen = before.items.map((h) => h.post.publicId).toSet();
      state = SearchState(
        query: query,
        items: [...before.items, ...page.items.where((h) => seen.add(h.post.publicId))],
        next: page.next,
        total: before.total,
        fuzzy: before.fuzzy,
        topics: before.topics,
        facets: before.facets,
      );
    } catch (e) {
      if (state.query == query) {
        state = SearchState(
          query: query,
          items: before.items,
          next: before.next,
          total: before.total,
          fuzzy: before.fuzzy,
          topics: before.topics,
          facets: before.facets,
          error: e,
        );
      }
    }
  }

  void clear() => state = const SearchState();
}

final searchProvider = NotifierProvider<SearchController, SearchState>(SearchController.new);

/// Suggestions for typed text (the screen debounces before asking).
final suggestionsProvider = FutureProvider.family<Suggestions, String>((ref, typed) async {
  if (typed.trim().length < 2) return Suggestions.empty;
  return ref.watch(apiProvider).suggest(typed.trim(), ref.watch(cultureProvider));
});

bool isUnavailable(Object? error) => error is SearchUnavailable;

bool isOffline(Object? error) => error is ReadersUnavailable;
