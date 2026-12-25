import 'dart:convert';

import 'package:dio/dio.dart';

import 'blocks.dart';
import 'media_cache.dart';
import 'models.dart';
import 'search.dart';

/// A stored answer: its ETag and body, kept to revalidate (304) and to read offline.
class StoredResponse {
  const StoredResponse(this.etag, this.body, this.storedAt);
  final String? etag;
  final String body;
  final DateTime storedAt;
}

/// Where answers are kept between runs (SQLite in the app, memory in tests).
abstract interface class ResponseStore {
  Future<StoredResponse?> read(String key);
  Future<void> write(String key, StoredResponse response);
}

class MemoryResponseStore implements ResponseStore {
  final Map<String, StoredResponse> entries = {};

  @override
  Future<StoredResponse?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, StoredResponse response) async => entries[key] = response;
}

/// The API could not answer and nothing was kept for this request.
class ReadersUnavailable implements Exception {
  const ReadersUnavailable(this.message);
  final String message;
  @override
  String toString() => 'ReadersUnavailable: $message';
}

/// Search is switched off or its cluster is away (503).
class SearchUnavailable implements Exception {
  const SearchUnavailable();
}

/// The thing asked for does not exist (404) or was removed (410).
class ReadersNotFound implements Exception {
  const ReadersNotFound({this.gone = false});
  final bool gone;
}

/// An answer, and whether it came from the store because the network failed.
class Fetched<T> {
  const Fetched(this.value, {this.offline = false});
  final T value;
  final bool offline;
}

/// The public Readers API (read only). Every request names the site in `X-Readers-Site` and the culture in the query
/// (so CDN and output caches key on it), revalidates with the stored ETag, and falls back to the stored answer when
/// the network fails.
class ReadersApi {
  ReadersApi({
    required this.dio,
    required this.siteHost,
    required this.store,
    Future<void> Function(String url)? evictImage,
    Future<void> Function(String mediaId)? onWithdrawn,
  }) : media = MediaCache(
         store: store,
         siteHost: siteHost,
         evict: evictImage ?? (_) async {},
         onWithdrawn: onWithdrawn,
       ) {
    dio.options
      ..headers['X-Readers-Site'] = siteHost
      ..headers['Accept'] = 'application/json'
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 20)
      // 3xx and 4xx are answers here, not errors.
      ..validateStatus = ((status) => status != null && status < 500)
      ..followRedirects = false;
  }

  final Dio dio;
  final String siteHost;
  final ResponseStore store;

  /// Evicts withdrawn files from the phone's caches.
  final MediaCache media;

  Future<Fetched<SiteInfo>> site(String culture) async {
    final got = await _getJson('/v1/site', {'culture': culture});
    return Fetched(SiteInfo.fromJson(got.value), offline: got.offline);
  }

  Future<Fetched<List<SectionEntry>>> sections(String culture) async {
    final got = await _getJson('/v1/sections', {'culture': culture});
    return Fetched(SectionEntry.listFromJson(got.value), offline: got.offline);
  }

  /// A list: `home`, `sections/{id}`, `categories/{id}`, `topics/{id}` or `authors/{id}`.
  Future<Fetched<PostPage>> list(String source, String culture, {String? cursor, int take = 20}) async {
    final path = source == 'home' ? '/v1/home' : '/v1/$source/posts';
    final got = await _getJson(path, {'culture': culture, 'take': '$take', 'cursor': ?cursor});
    return Fetched(PostPage.fromJson(got.value), offline: got.offline);
  }

  /// An author's name, biography, photo and links; null when the API does not know them (or is an older one).
  Future<Author?> author(String id, String culture) async {
    try {
      return Author.fromJson((await _getJson('/v1/authors/${Uri.encodeComponent(id)}', {'culture': culture})).value);
    } on ReadersNotFound {
      return null;
    }
  }

  Future<Fetched<ReaderPost>> post(String publicId, String culture) async {
    final got = await _getJson('/v1/posts/${Uri.encodeComponent(publicId)}', {'culture': culture});
    return Fetched(ReaderPost.fromJson(got.value), offline: got.offline);
  }

  /// The body as blocks; empty when the post has none (the app then shows [html]).
  Future<List<Block>> blocks(String publicId, String culture) async {
    try {
      final got = await _getJson('/v1/posts/${Uri.encodeComponent(publicId)}/blocks', {'culture': culture});
      return Block.listFromJson(got.value);
    } on ReadersNotFound {
      return const [];
    }
  }

  /// The rendered body; null when there is none.
  Future<String?> html(String publicId, String culture) async {
    try {
      return (await _get('/v1/posts/${Uri.encodeComponent(publicId)}/html', {'culture': culture})).value;
    } on ReadersNotFound {
      return null;
    }
  }

  Future<List<PostCard>> related(String publicId, String culture, {int take = 6}) async {
    try {
      final got = await _getJson('/v1/posts/${Uri.encodeComponent(publicId)}/related', {
        'culture': culture,
        'take': '$take',
      });
      return PostPage.fromJson(got.value).items;
    } on ReadersNotFound {
      return const [];
    }
  }

  /// One page of a search; never stored (answers are `no-store` and change with every post).
  Future<SearchPage> search(SearchQuery query, String culture, {String? cursor, int take = 20}) async {
    final Response<String> response;
    try {
      response = await dio.post<String>(
        '/v1/search',
        data: query.toJson(culture, cursor: cursor, take: take),
        options: Options(responseType: ResponseType.plain, contentType: Headers.jsonContentType),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 503) throw const SearchUnavailable();
      throw ReadersUnavailable(e.message ?? 'network');
    }
    if (response.statusCode == 503) throw const SearchUnavailable();
    if (response.statusCode != 200) throw ReadersUnavailable('HTTP ${response.statusCode}');
    final json = jsonDecode(response.data ?? '{}');
    if (json is! Map) throw const ReadersUnavailable('unexpected answer');
    await media.observe(response.data ?? '{}');
    return SearchPage.fromJson(json.cast<String, dynamic>());
  }

  /// Topics and titles for what the reader has typed so far; empty when it cannot tell.
  Future<Suggestions> suggest(String typed, String culture) async {
    try {
      final response = await dio.get<String>(
        '/v1/search/suggest',
        queryParameters: {'q': typed, 'culture': culture},
        options: Options(responseType: ResponseType.plain),
      );
      if (response.statusCode != 200) return Suggestions.empty;
      final json = jsonDecode(response.data ?? '{}');
      return json is Map ? Suggestions.fromJson(json.cast<String, dynamic>()) : Suggestions.empty;
    } on DioException {
      return Suggestions.empty;
    }
  }

  /// What a site path is: a post, an earlier address of one (follow [MovedTo] once), removed, or nothing.
  Future<Resolution> resolve(String path, String culture) async {
    final Response<String> response;
    try {
      response = await dio.get<String>(
        '/v1/resolve',
        queryParameters: {'path': path, 'culture': culture},
        options: Options(responseType: ResponseType.plain),
      );
    } on DioException catch (e) {
      throw ReadersUnavailable(e.message ?? 'network');
    }
    switch (response.statusCode) {
      case 200:
        final json = jsonDecode(response.data ?? '{}') as Map<String, dynamic>;
        return ResolvedPost(json['publicId'] as String, json['culture'] as String? ?? culture);
      case 301:
        final location = response.headers.value('location');
        return location == null ? const NotFoundPath() : MovedTo(Uri.decodeFull(location));
      case 410:
        return const GonePost();
      default:
        return const NotFoundPath();
    }
  }

  Future<Fetched<Map<String, dynamic>>> _getJson(String path, Map<String, String> query) async {
    final got = await _get(path, query);
    final decoded = jsonDecode(got.value);
    if (decoded is! Map) throw const ReadersUnavailable('unexpected answer');
    return Fetched(decoded.cast<String, dynamic>(), offline: got.offline);
  }

  Future<Fetched<String>> _get(String path, Map<String, String> query) async {
    final key = '$siteHost$path?${(query.keys.toList()..sort()).map((k) => '$k=${query[k]}').join('&')}';
    final stored = await store.read(key);
    final Response<String> response;
    try {
      response = await dio.get<String>(
        path,
        queryParameters: query,
        options: Options(
          responseType: ResponseType.plain,
          headers: {if (stored?.etag != null) 'If-None-Match': stored!.etag},
        ),
      );
    } on DioException catch (e) {
      if (stored != null) return Fetched(stored.body, offline: true);
      throw ReadersUnavailable(e.message ?? 'network');
    }

    switch (response.statusCode) {
      case 304 when stored != null:
        return Fetched(stored.body);
      case 200:
        final body = response.data ?? '';
        // The answer being replaced may name addresses the new one withdraws.
        if (stored != null) await media.observe(stored.body);
        await media.observe(body);
        await store.write(key, StoredResponse(response.headers.value('etag'), body, DateTime.now().toUtc()));
        return Fetched(body);
      case 404:
        throw const ReadersNotFound();
      case 410:
        throw const ReadersNotFound(gone: true);
      default:
        if (stored != null) return Fetched(stored.body, offline: true);
        throw ReadersUnavailable('HTTP ${response.statusCode}');
    }
  }
}
