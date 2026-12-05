import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readers_mobile/src/api/models.dart';
import 'package:readers_mobile/src/api/media_cache.dart';
import 'package:readers_mobile/src/api/readers_api.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;
  late MemoryResponseStore store;
  late ReadersApi api;

  setUp(() {
    server = FakeServer((_) => const Reply(404));
    store = MemoryResponseStore();
    api = ReadersApi(dio: server.dio(), siteHost: 'news.test', store: store);
  });

  test('every request names the site and the culture', () async {
    server.handler = (_) => Reply.json({
      'items': [card('p1')],
      'next': null,
    });
    await api.list('sections/sports', 'ar');
    final seen = server.seen.single;
    expect(seen.path, '/v1/sections/sports/posts');
    expect(seen.headers['X-Readers-Site'], 'news.test');
    expect(seen.query['culture'], 'ar');
  });

  test('a stored answer is revalidated with its ETag and served on 304', () async {
    server.handler = (_) => Reply.json({
      'items': [card('p1')],
    }, etag: '"v1"');
    await api.list('home', 'ar');

    server.handler = (r) => r.headers['If-None-Match'] == '"v1"' ? const Reply(304) : const Reply(500);
    final again = await api.list('home', 'ar');
    expect(again.value.items.single.publicId, 'p1');
    expect(again.offline, isFalse);
    expect(server.seen.last.headers['If-None-Match'], '"v1"');
  });

  test('offline, the stored answer is served and says so; with nothing stored it fails', () async {
    server.handler = (_) => Reply.json({
      'items': [card('p1')],
    }, etag: '"v1"');
    await api.list('home', 'ar');

    server.handler = (r) => throw offline(r);
    final got = await api.list('home', 'ar');
    expect(got.offline, isTrue);
    expect(got.value.items.single.publicId, 'p1');

    await expectLater(api.list('home', 'en'), throwsA(isA<ReadersUnavailable>()));
  });

  test('each culture is stored on its own', () async {
    server.handler = (r) => Reply.json({
      'items': [card(r.queryParameters['culture'] as String)],
    });
    await api.list('home', 'ar');
    await api.list('home', 'en');
    // Besides the answers, the store keeps the addresses of media they name (for withdrawals).
    expect(store.entries.keys.where((k) => !k.startsWith(MediaCache.keyPrefix)), hasLength(2));
  });

  test('a removed post is not found and says it is gone', () async {
    server.handler = (_) => const Reply(410);
    await expectLater(api.post('p1', 'ar'), throwsA(isA<ReadersNotFound>().having((e) => e.gone, 'gone', isTrue)));
  });

  test('a post without body blocks has none; related posts are cards', () async {
    server.handler = (r) => r.path.endsWith('/related')
        ? Reply.json({
            'items': [card('p2')],
          })
        : const Reply(404);
    expect(await api.blocks('p1', 'ar'), isEmpty);
    expect((await api.related('p1', 'ar')).single.publicId, 'p2');
  });

  test('resolve tells a post, an earlier address, a removed post and nothing apart', () async {
    server.handler = (r) => switch (r.queryParameters['path']) {
      '/news/p1' => Reply.json({'publicId': 'p1', 'culture': 'ar'}),
      '/old' => const Reply(
        301,
        headers: {
          'location': ['/news/p1'],
        },
      ),
      '/removed' => const Reply(410),
      _ => const Reply(404),
    };
    expect(await api.resolve('/news/p1', 'ar'), isA<ResolvedPost>().having((p) => p.publicId, 'id', 'p1'));
    expect(await api.resolve('/old', 'ar'), isA<MovedTo>().having((m) => m.path, 'path', '/news/p1'));
    expect(await api.resolve('/removed', 'ar'), isA<GonePost>());
    expect(await api.resolve('/nothing', 'ar'), isA<NotFoundPath>());
  });

  test('a server error with nothing stored is unavailable', () async {
    server.handler = (r) => throw DioException.badResponse(
      statusCode: 503,
      requestOptions: r,
      response: Response(requestOptions: r, statusCode: 503),
    );
    await expectLater(api.site('ar'), throwsA(isA<ReadersUnavailable>()));
  });
}
