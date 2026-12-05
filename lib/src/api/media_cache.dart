import 'dart:convert';

import 'readers_api.dart';

/// Knows where each media file's bytes may be cached (the addresses the app was given, by media id), so a withdrawn
/// file can be removed from the phone. The addresses are kept in the [ResponseStore] under `media:` keys.
///
/// A withdrawn entry (`withdrawn: {reason, at}` in `media`, `leadMedia` or a block) has no address of its own: the
/// remembered ones are evicted.
class MediaCache {
  MediaCache({required this.store, required this.siteHost, required this.evict, this.onWithdrawn});

  /// Keys of the store that hold addresses, not answers: trimming the answers keeps them.
  static const keyPrefix = 'media:';

  /// The most addresses kept for one file (renditions of several versions).
  static const _maxUrls = 60;

  final ResponseStore store;
  final String siteHost;

  /// Removes one address from the image caches.
  final Future<void> Function(String url) evict;

  /// Called for each withdrawn media id, e.g. to update saved posts.
  final Future<void> Function(String mediaId)? onWithdrawn;

  /// Reads an API answer: remembers the addresses it names, then evicts the files it says were withdrawn. A failure
  /// here never fails the request.
  Future<void> observe(String body) async {
    try {
      final live = <String, Set<String>>{};
      final withdrawn = <String>{};
      _walk(jsonDecode(body), live, withdrawn);
      for (final MapEntry(key: id, value: urls) in live.entries) {
        final known = await _urls(id);
        if (known.containsAll(urls)) continue;
        final all = [...known, ...urls.difference(known)];
        await _write(id, all.length > _maxUrls ? all.sublist(all.length - _maxUrls) : all);
      }
      for (final id in withdrawn) {
        final known = await _urls(id);
        for (final url in known) {
          await evict(url);
        }
        if (known.isNotEmpty) await _write(id, const []);
        await onWithdrawn?.call(id);
      }
    } catch (_) {
      // Not JSON, or the cache could not be reached: the next answer that names the file tries again.
    }
  }

  void _walk(Object? json, Map<String, Set<String>> live, Set<String> withdrawn) {
    if (json is List) {
      for (final item in json) {
        _walk(item, live, withdrawn);
      }
      return;
    }
    if (json is! Map) return;
    // A media entry has `id`, a block `mediaId`.
    final id = json['mediaId'] ?? json['id'];
    if (id is String && id.isNotEmpty) {
      if (json['withdrawn'] is Map) {
        withdrawn.add(id);
      } else {
        final urls = <String>{
          if (json['url'] case final String url when url.isNotEmpty) url,
          if (json['sizes'] case final List<dynamic> sizes)
            for (final size in sizes)
              if (size case {'url': final String url}) url,
        };
        if (urls.isNotEmpty) (live[id] ??= {}).addAll(urls);
      }
    }
    for (final value in json.values) {
      _walk(value, live, withdrawn);
    }
  }

  String _key(String id) => '$keyPrefix$siteHost/$id';

  Future<Set<String>> _urls(String id) async {
    final stored = await store.read(_key(id));
    final json = stored == null ? null : jsonDecode(stored.body);
    return json is List ? json.whereType<String>().toSet() : <String>{};
  }

  Future<void> _write(String id, List<String> urls) =>
      store.write(_key(id), StoredResponse(null, jsonEncode(urls), DateTime.now().toUtc()));
}
