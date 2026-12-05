import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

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

  testWidgets('a withdrawn picture shows a placeholder and loads nothing', (tester) async {
    await pumpApp(
      tester,
      handler: (r) => switch (r.path) {
        '/v1/posts/p1' => Reply.json({
          'publicId': 'p1',
          'culture': 'ar',
          'title': 'عنوان المقال',
          'permalink': '/news/p1',
          'publishedAt': '2026-12-01T10:00:00Z',
          'media': [
            {
              'id': 'f-1',
              'url': null,
              'role': 'lead',
              'width': 1200,
              'height': 675,
              'withdrawn': {'reason': 'legal', 'at': '2026-12-05T10:00:00Z'},
            },
          ],
        }),
        '/v1/posts/p1/blocks' => Reply.json({
          'v': 1,
          'blocks': [
            {
              'type': 'video',
              'mediaId': 'f-2',
              'url': null,
              'withdrawn': {'reason': 'rights', 'at': '2026-12-05T10:00:00Z'},
            },
          ],
        }),
        '/v1/posts/p1/related' => Reply.json({'items': <Object>[]}),
        _ => site(r),
      },
    );

    await tester.tap(find.text('عنوان p1'));
    await tester.pumpAndSettle();

    expect(find.text('صورة محجوبة'), findsNWidgets(2));
    expect(find.byType(CachedNetworkImage), findsNothing);
  });
}
