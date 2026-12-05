import 'package:flutter_test/flutter_test.dart';
import 'package:readers_mobile/src/api/media_cache.dart';
import 'package:readers_mobile/src/api/models.dart';
import 'package:readers_mobile/src/api/readers_api.dart';

import 'fake_server.dart';

void main() {
  Map<String, Object?> post({required bool withdrawn}) => {
    'publicId': 'p1',
    'title': 't',
    'media': [
      withdrawn
          ? {
              'id': 'f-1',
              'url': null,
              'width': 1200,
              'height': 675,
              'withdrawn': {'reason': 'legal', 'at': '2026-12-05T10:00:00Z'},
            }
          : {
              'id': 'f-1',
              'url': 'https://m.test/1.jpg',
              'sizes': [
                {'width': 320, 'height': 180, 'url': 'https://m.test/1-320.webp'},
              ],
            },
    ],
  };

  test('a withdrawal evicts every address the app was given for the file', () async {
    var gone = false;
    final evicted = <String>[];
    final withdrawn = <String>[];
    final store = MemoryResponseStore();
    final api = ReadersApi(
      dio: FakeServer((_) => Reply.json(post(withdrawn: gone))).dio(),
      siteHost: 'news.test',
      store: store,
      evictImage: (url) async => evicted.add(url),
      onWithdrawn: (id) async => withdrawn.add(id),
    );

    await api.post('p1', 'ar');
    expect(evicted, isEmpty);

    gone = true;
    final answer = await api.post('p1', 'ar');

    expect(evicted, unorderedEquals(['https://m.test/1.jpg', 'https://m.test/1-320.webp']));
    expect(withdrawn, ['f-1']);
    final media = answer.value.media.single;
    expect(media.withdrawn, isTrue);
    expect(media.url, isEmpty);
    expect(media.aspectRatio, closeTo(16 / 9, 0.01));
  });

  test('addresses kept before the app tracked them are taken from the answer being replaced', () async {
    final evicted = <String>[];
    final store = MemoryResponseStore();
    var gone = false;
    ReadersApi make({Future<void> Function(String)? evict}) => ReadersApi(
      dio: FakeServer((_) => Reply.json(post(withdrawn: gone))).dio(),
      siteHost: 'news.test',
      store: store,
      evictImage: evict,
    );
    await make().post('p1', 'ar');
    store.entries.removeWhere((key, _) => key.startsWith(MediaCache.keyPrefix));

    gone = true;
    await make(evict: (url) async => evicted.add(url)).post('p1', 'ar');

    expect(evicted, hasLength(2));
  });

  test('an entry without an address and not withdrawn is still ignored', () {
    expect(Media.fromJson({'id': 'f-1'}), isNull);
  });
}
