import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../api/search.dart';
import '../routing/router.dart';
import '../state/search_state.dart';
import 'widgets/common.dart';

/// One search over the site's posts and its archive: suggestions while typing (topics first), then results with the
/// matched words marked, scope and section/year filters from the facets, and the topics the query names.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initial = ''});
  final String initial;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _text = TextEditingController(text: widget.initial);
  final _focus = FocusNode();
  Timer? _debounce;
  String _typed = '';

  @override
  void initState() {
    super.initState();
    if (widget.initial.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _submit(widget.initial));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _typed = value);
    });
  }

  void _submit(String value) {
    final q = value.trim();
    if (q.isEmpty) return;
    _debounce?.cancel();
    _focus.unfocus();
    setState(() => _typed = '');
    ref.read(searchProvider.notifier).run(SearchQuery(q));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final suggesting = _typed.trim().length >= 2 && _typed.trim() != state.query?.q;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('search-field'),
          controller: _text,
          focusNode: _focus,
          autofocus: widget.initial.isEmpty,
          textInputAction: TextInputAction.search,
          onChanged: _changed,
          onSubmitted: _submit,
          decoration: InputDecoration(hintText: context.l10n.searchHint, border: InputBorder.none),
        ),
        actions: [
          if (_text.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _text.clear();
                setState(() => _typed = '');
                ref.read(searchProvider.notifier).clear();
                _focus.requestFocus();
              },
            ),
        ],
      ),
      body: suggesting
          ? _Suggestions(
              _typed,
              onSearch: (q) {
                _text.text = q;
                _submit(q);
              },
            )
          : _Results(state),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions(this.typed, {required this.onSearch});
  final String typed;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(suggestionsProvider(typed)).valueOrNull ?? Suggestions.empty;
    return ListView(
      children: [
        ListTile(leading: const Icon(Icons.search), title: Text(typed), onTap: () => onSearch(typed)),
        for (final topic in suggestions.topics)
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text(topic.label),
            subtitle: Text(context.l10n.topic),
            onTap: () => context.openList('topics', '${topic.id}', topic.label),
          ),
        for (final post in suggestions.posts)
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => context.push('/app/post/${Uri.encodeComponent(post.publicId)}'),
          ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results(this.state);
  final SearchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = state.query;
    final controller = ref.read(searchProvider.notifier);
    if (query == null) return Empty(context.l10n.searchHint);
    if (state.items.isEmpty) {
      if (state.loading) return const Loading();
      if (isUnavailable(state.error)) return Empty(context.l10n.searchUnavailable);
      if (state.error != null) return Failed(onRetry: () => controller.run(query));
    }

    final header = <Widget>[
      _Filters(state),
      if (state.fuzzy)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(context.l10n.similarWords, style: Theme.of(context).textTheme.bodySmall),
        ),
      if (state.topics.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            children: [
              for (final topic in state.topics)
                ActionChip(
                  avatar: const Icon(Icons.sell_outlined, size: 18),
                  label: Text(topic.label),
                  onPressed: () => context.openList('topics', '${topic.id}', topic.label),
                ),
            ],
          ),
        ),
    ];

    if (state.items.isEmpty) {
      return ListView(children: [...header, Empty(context.l10n.noResults(query.q))]);
    }
    return ListView.separated(
      itemCount: header.length + state.items.length + (state.done ? 0 : 1),
      separatorBuilder: (_, i) =>
          i < header.length ? const SizedBox.shrink() : const Divider(height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        if (index < header.length) return header[index];
        final i = index - header.length;
        if (i >= state.items.length) {
          if (state.error != null) return Failed(onRetry: controller.more);
          WidgetsBinding.instance.addPostFrameCallback((_) => controller.more());
          return const Loading();
        }
        return _HitTile(state.items[i]);
      },
    );
  }
}

/// Scope (with counts), then sections and years from the facets; choosing one runs the search again.
class _Filters extends ConsumerWidget {
  const _Filters(this.state);
  final SearchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = state.query!;
    final facets = state.facets;
    final controller = ref.read(searchProvider.notifier);
    void run(SearchQuery q) => controller.run(q);

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
    );

    final number = NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag());
    String counted(String label, int? count) => count == null ? label : '$label (${number.format(count)})';

    return SizedBox(
      height: 52,
      child: ListView(
        key: const Key('search-filters'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          chip(
            counted(context.l10n.scopeAll, facets == null ? null : facets.current + facets.archive),
            query.scope == SearchScope.all,
            () => run(query.withScope(SearchScope.all)),
          ),
          chip(
            counted(context.l10n.scopeCurrent, facets?.current),
            query.scope == SearchScope.current,
            () => run(query.withScope(SearchScope.current)),
          ),
          chip(
            counted(context.l10n.scopeArchive, facets?.archive),
            query.scope == SearchScope.archive,
            () => run(query.withScope(SearchScope.archive)),
          ),
          for (final section in facets?.sections ?? const <Facet>[])
            chip(
              counted(section.name, section.count),
              query.section == section.id,
              () => run(query.withSection(query.section == section.id ? null : section.id)),
            ),
          for (final year in facets?.years ?? const <Facet>[])
            chip(counted(year.name, year.count), '${query.year}' == year.id, () {
              final value = int.tryParse(year.id);
              run(query.withYear(query.year == value ? null : value));
            }),
        ],
      ),
    );
  }
}

class _HitTile extends StatelessWidget {
  const _HitTile(this.hit);
  final SearchHit hit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final mark = theme.colorScheme.primary;

    TextSpan runs(List<Run> runs, TextStyle? style) => TextSpan(
      style: style,
      children: [
        for (final run in runs)
          TextSpan(
            text: run.text,
            style: run.hit ? TextStyle(fontWeight: FontWeight.bold, color: mark) : null,
          ),
      ],
    );

    final meta = [
      if (hit.post.section != null) hit.post.section!.name,
      DateFormat.yMMMd(locale).format(hit.post.publishedAt.toLocal()),
      if (hit.post.archived) context.l10n.archived,
    ].join(' · ');

    return InkWell(
      onTap: () => context.openPost(hit.post),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(runs(hit.title, theme.textTheme.titleMedium), maxLines: 3, overflow: TextOverflow.ellipsis),
            if (hit.snippet.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text.rich(runs(hit.snippet, theme.textTheme.bodyMedium), maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 6),
            Text(meta, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
