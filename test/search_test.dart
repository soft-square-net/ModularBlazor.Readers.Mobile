import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:readers_mobile/src/api/readers_api.dart';
import 'package:readers_mobile/src/api/search.dart';
import 'package:readers_mobile/src/ui/search_screen.dart';

import 'harness.dart';

Map<String, dynamic> page(List<String> ids, {String? next, bool fuzzy = false, bool facets = true}) => {
  'query': 'q',
  'culture': 'ar',
  'total': 3,
  'fuzzy': fuzzy,
  'items': [
    for (final id in ids)
      {
        'post': card(id, archived: id == 'old'),
        'title': [
          {'text': 'عن ', 'hit': false},
          {'text': 'برشلونة', 'hit': true},
        ],
        'snippet': [
          {'text': 'فاز ', 'hit': false},
          {'text': 'برشلونة', 'hit': true},
        ],
      },
  ],
  'next': next,
  'topics': [
    {'id': 7, 'label': 'برشلونة'},
  ],
  'facets': facets
      ? {
          'sections': [
            {'id': 'sports', 'name': 'رياضة', 'count': 2},
          ],
          'kinds': [],
          'topics': [],
          'years': [
            {'id': '2026', 'name': '2026', 'count': 3},
          ],
          'current': 2,
          'archive': 1,
        }
      : null,
};

void main() {
  test('a search page reads hits, runs, topics and facets', () {
    final p = SearchPage.fromJson(page(['a', 'old'], next: 'c1', fuzzy: true));
    expect(p.items.map((h) => h.post.publicId), ['a', 'old']);
    expect(p.items[0].title.where((r) => r.hit).single.text, 'برشلونة');
    expect(p.items[1].post.archived, isTrue);
    expect(p.fuzzy, isTrue);
    expect(p.next, 'c1');
    expect(p.topics.single.id, 7);
    expect(p.facets!.archive, 1);
    expect(p.facets!.sections.single.name, 'رياضة');
  });

  test('the query is sent with its filters, and 503 says search is unavailable', () async {
    final server = FakeServer((r) => r.path == '/v1/search' ? Reply.json(page(['a'])) : const Reply(404));
    final api = ReadersApi(dio: server.dio(), siteHost: 'news.test', store: MemoryResponseStore());
    await api.search(
      const SearchQuery('برشلونة', scope: SearchScope.archive).withSection('sports').withYear(2026),
      'ar',
      cursor: 'c1',
    );
    final sent = server.seen.single;
    expect(sent.headers['X-Readers-Site'], 'news.test');

    server.handler = (_) => const Reply(503);
    await expectLater(api.search(const SearchQuery('x'), 'ar'), throwsA(isA<SearchUnavailable>()));
    server.handler = (_) => const Reply(503);
    expect((await api.suggest('xy', 'ar')).posts, isEmpty);
  });

  test('a query sends only the filters chosen', () {
    final json = const SearchQuery('x').withSection('s').withSection(null).withYear(2025).toJson('ar', take: 10);
    expect(json, {'q': 'x', 'culture': 'ar', 'scope': 'all', 'year': 2025, 'take': 10});
  });

  testWidgets('searching shows marked results, scope counts and the named topic, right to left', (tester) async {
    final server = await pumpApp(tester);
    server.handler = (r) => switch (r.path) {
      '/v1/search' => Reply.json(page(['a', 'old'])),
      '/v1/search/suggest' => Reply.json({
        'topics': [
          {'id': 7, 'label': 'برشلونة'},
        ],
        'posts': [
          {'publicId': 'a', 'title': 'عن برشلونة'},
        ],
      }),
      _ => const Reply(404),
    };

    await tester.tap(find.text('بحث'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search-field')), 'برشلونة');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('موضوع'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final n = NumberFormat.decimalPattern('ar');
    // The filters scroll sideways (to the left, right to left).
    Future<void> reveal(String text) =>
        tester.dragUntilVisible(find.text(text), find.byKey(const Key('search-filters')), const Offset(150, 0));
    expect(find.text('الحالي (${n.format(2)})'), findsOneWidget);
    await reveal('رياضة (${n.format(2)})');
    expect(find.text('رياضة (${n.format(2)})'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'برشلونة'), findsOneWidget);
    expect(find.textContaining('فاز', findRichText: true), findsNWidgets(2));
    expect(Directionality.of(tester.element(find.byType(SearchScreen))), TextDirection.rtl);

    final searches = server.seen.where((s) => s.path == '/v1/search').length;
    await reveal('الأرشيف (${n.format(1)})');
    await tester.tap(find.text('الأرشيف (${n.format(1)})'));
    await tester.pumpAndSettle();
    expect(server.seen.where((s) => s.path == '/v1/search').length, searches + 1);
  });

  testWidgets('without search on the server the screen says so', (tester) async {
    final server = await pumpApp(tester);
    server.handler = (r) => r.path == '/v1/search' ? const Reply(503) : const Reply(404);
    await tester.tap(find.text('بحث'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search-field')), 'x');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('البحث غير متاح الآن'), findsOneWidget);
  });
}
