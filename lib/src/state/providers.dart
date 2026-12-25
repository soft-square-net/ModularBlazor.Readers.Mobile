import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/blocks.dart';
import '../api/models.dart';
import '../api/readers_api.dart';
import '../config/app_config.dart';
import '../data/local_db.dart';

/// Overridden in `main` (and in tests).
final configProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());

final preferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('set in main'));

final dbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb();
  ref.onDispose(db.close);
  return db;
});

final apiProvider = Provider<ReadersApi>((ref) {
  final config = ref.watch(configProvider);
  final db = ref.watch(dbProvider);
  return ReadersApi(
    dio: Dio(BaseOptions(baseUrl: config.apiBaseUrl.toString())),
    siteHost: config.siteHost,
    store: DbResponseStore(db),
    evictImage: (url) async {
      await CachedNetworkImage.evictFromCache(url);
    },
    onWithdrawn: db.withdrawSavedMedia,
  );
});

/// The reading language: the reader's choice, else the build's default (Arabic unless the tenant says otherwise).
class CultureController extends Notifier<String> {
  static const _key = 'culture';

  @override
  String build() =>
      ref.watch(preferencesProvider).getString(_key) ?? ref.watch(configProvider).defaultLocale.languageCode;

  Future<void> set(String culture) async {
    state = culture;
    await ref.read(preferencesProvider).setString(_key, culture);
  }
}

final cultureProvider = NotifierProvider<CultureController, String>(CultureController.new);

final localeProvider = Provider<Locale>((ref) => Locale(ref.watch(cultureProvider)));

final siteProvider = FutureProvider<Fetched<SiteInfo>>(
  (ref) => ref.watch(apiProvider).site(ref.watch(cultureProvider)),
);

final sectionsProvider = FutureProvider<List<SectionEntry>>(
  (ref) async => (await ref.watch(apiProvider).sections(ref.watch(cultureProvider))).value,
);

/// The app's colour: the site's branding when it has one, else the build's.
final seedColorProvider = Provider<Color>((ref) {
  final fromSite = parseColor(ref.watch(siteProvider).valueOrNull?.value.branding?.primaryColor);
  return fromSite ?? ref.watch(configProvider).seedColor;
});

/// A list read page by page (`home`, `sections/{id}`, `categories/{id}`, `topics/{id}`, `authors/{id}`).
class PostListState {
  const PostListState({
    this.items = const [],
    this.next,
    this.loading = false,
    this.error,
    this.offline = false,
    this.done = false,
  });
  final List<PostCard> items;
  final String? next;
  final bool loading;
  final Object? error;
  final bool offline;
  final bool done;

  PostListState copyWith({
    List<PostCard>? items,
    String? next,
    bool? loading,
    Object? error,
    bool? offline,
    bool? done,
  }) => PostListState(
    items: items ?? this.items,
    next: next ?? this.next,
    loading: loading ?? this.loading,
    error: error,
    offline: offline ?? this.offline,
    done: done ?? this.done,
  );
}

class PostListController extends FamilyNotifier<PostListState, String> {
  @override
  PostListState build(String source) {
    ref.watch(cultureProvider);
    Future.microtask(more);
    return const PostListState(loading: true);
  }

  Future<void> refresh() async {
    state = const PostListState(loading: true);
    await _load(null);
  }

  /// The next page, if any and none is loading.
  Future<void> more() async {
    if (state.done || (state.loading && state.items.isNotEmpty)) return;
    await _load(state.next);
  }

  Future<void> _load(String? cursor) async {
    state = state.copyWith(loading: true);
    try {
      final page = await ref.read(apiProvider).list(arg, ref.read(cultureProvider), cursor: cursor);
      final seen = state.items.map((p) => p.publicId).toSet();
      state = PostListState(
        items: [...state.items, ...page.value.items.where((p) => seen.add(p.publicId))],
        next: page.value.next,
        offline: page.offline,
        done: page.value.next == null,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e);
    }
  }
}

final postListProvider = NotifierProvider.family<PostListController, PostListState, String>(PostListController.new);

/// Who an author is, in the reading language; null when the API does not know them.
final authorProvider = FutureProvider.family<Author?, String>(
  (ref, id) => ref.watch(apiProvider).author(id, ref.watch(cultureProvider)),
);

/// A post, its body and what to read next.
class PostView {
  const PostView(this.post, this.blocks, this.html, this.related, {this.offline = false});
  final ReaderPost post;
  final List<Block> blocks;
  final String? html;
  final List<PostCard> related;
  final bool offline;
}

final postProvider = FutureProvider.family<PostView, (String, String)>((ref, key) async {
  final (publicId, culture) = key;
  final api = ref.watch(apiProvider);
  final post = await api.post(publicId, culture);
  final blocks = await api.blocks(publicId, culture).catchError((_) => const <Block>[]);
  final html = blocks.isEmpty ? await api.html(publicId, culture).catchError((_) => null) : null;
  final related = await api.related(publicId, culture).catchError((_) => const <PostCard>[]);
  return PostView(post.value, blocks, html, related, offline: post.offline);
});

final savedProvider = StreamProvider<List<PostCard>>(
  (ref) => ref
      .watch(dbProvider)
      .watchSaved(ref.watch(cultureProvider))
      .map(
        (rows) => rows
            .map((r) => PostCard.fromJson((jsonDecode(r.card) as Map).cast<String, dynamic>()))
            .whereType<PostCard>()
            .toList(),
      ),
);

final isSavedProvider = StreamProvider.family<bool, (String, String)>(
  (ref, key) => ref.watch(dbProvider).watchIsSaved(key.$1, key.$2),
);
