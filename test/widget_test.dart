import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:readers_mobile/src/api/models.dart';
import 'package:readers_mobile/src/api/readers_api.dart';
import 'package:readers_mobile/src/app.dart';
import 'package:readers_mobile/src/config/app_config.dart';
import 'package:readers_mobile/src/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';

Reply site(RequestOptions r) => switch (r.path) {
  '/v1/site' => Reply.json({
    'name': 'الموقع',
    'culture': r.queryParameters['culture'],
    'defaultCulture': 'ar',
    'cultures': ['ar', 'en'],
    'navigation': [
      {'kind': 'section', 'id': 'sports', 'name': 'رياضة'},
    ],
  }),
  '/v1/home' => Reply.json({
    'items': [card('p1'), card('p2')],
  }),
  '/v1/posts/p1' => Reply.json({
    'publicId': 'p1',
    'culture': 'ar',
    'title': 'عنوان المقال',
    'permalink': '/news/p1',
    'publishedAt': '2026-12-01T10:00:00Z',
    'readingMinutes': 2,
    'archived': true,
    'keywords': [
      {'conceptId': 40, 'label': 'كرة القدم'},
    ],
  }),
  '/v1/posts/p1/blocks' => Reply.json({
    'v': 1,
    'blocks': [
      {'type': 'heading', 'level': 2, 'text': 'خلفية'},
      {
        'type': 'paragraph',
        'spans': [
          {'text': 'فاز '},
          {'text': 'الفريق', 'bold': true},
        ],
      },
      {'type': 'quote', 'text': 'قول', 'cite': 'المدرب'},
    ],
  }),
  '/v1/posts/p1/related' => Reply.json({
    'items': [card('p3')],
  }),
  _ => const Reply(404),
};

Future<FakeServer> pumpApp(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  // A phone: 360 x 800 logical pixels.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await initializeDateFormatting();
  SharedPreferences.setMockInitialValues(prefs);
  final preferences = await SharedPreferences.getInstance();
  final server = FakeServer(site);
  final config = AppConfig(
    appName: 'Readers',
    apiBaseUrl: Uri.parse('https://api.test'),
    siteHost: 'news.test',
    defaultLocale: Locale('ar'),
    seedColor: Colors.teal,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        configProvider.overrideWithValue(config),
        preferencesProvider.overrideWithValue(preferences),
        apiProvider.overrideWithValue(
          ReadersApi(dio: server.dio(), siteHost: 'news.test', store: MemoryResponseStore()),
        ),
        isSavedProvider.overrideWith((ref, key) => Stream.value(false)),
        savedProvider.overrideWith((ref) => Stream.value(const <PostCard>[])),
      ],
      child: const ReadersApp(),
    ),
  );
  await tester.pumpAndSettle();
  return server;
}

void main() {
  testWidgets('the app opens in Arabic, right to left, on the site front page', (tester) async {
    await pumpApp(tester);

    expect(Directionality.of(tester.element(find.text('عنوان p1'))), TextDirection.rtl);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('عنوان p2'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'رياضة'), findsOneWidget);
    expect(find.text('الموقع'), findsOneWidget);
  });

  testWidgets('a reader who chose English gets the English interface, left to right', (tester) async {
    final server = await pumpApp(tester, prefs: {'culture': 'en'});

    expect(find.text('Home'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('عنوان p1'))), TextDirection.ltr);
    expect(server.seen.first.query['culture'], 'en');
  });

  testWidgets('a post shows its body natively, its archive state, keywords and what to read next', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('عنوان p1'));
    await tester.pumpAndSettle();

    expect(find.text('عنوان المقال'), findsOneWidget);
    expect(find.text('خلفية'), findsOneWidget);
    expect(find.text('من الأرشيف'), findsOneWidget);
    expect(find.text('— المدرب'), findsOneWidget);
    expect(find.textContaining('فاز', findRichText: true), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('خلفية'))), TextDirection.rtl);
    await tester.scrollUntilVisible(find.text('عنوان p3'), 200);
    expect(find.text('اقرأ أيضًا'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'كرة القدم'), findsOneWidget);
  });
}
