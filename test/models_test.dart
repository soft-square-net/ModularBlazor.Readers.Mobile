import 'package:flutter_test/flutter_test.dart';
import 'package:readers_mobile/src/api/blocks.dart';
import 'package:readers_mobile/src/api/models.dart';

import 'fake_server.dart';

void main() {
  test('a card reads every field and picks the smallest picture that fills the space', () {
    final c = PostCard.fromJson(card('p1', archived: true))!;
    expect(c.title, 'عنوان p1');
    expect(c.section!.name, 'رياضة');
    expect(c.readingMinutes, 3);
    expect(c.archived, isTrue);
    expect(c.leadMedia!.sizes.map((s) => s.width), [320, 640]);
    expect(c.leadMedia!.urlFor(300), 'https://cdn.test/320.webp');
    expect(c.leadMedia!.urlFor(500), 'https://cdn.test/640.webp');
    expect(c.leadMedia!.urlFor(2000), 'https://cdn.test/640.webp');
    expect(c.leadMedia!.aspectRatio, closeTo(16 / 9, 0.001));
  });

  test('a card missing what it needs is dropped from its page, unknown fields are ignored', () {
    final page = PostPage.fromJson({
      'items': [
        card('p1'),
        {'publicId': 'x'},
        {...card('p2'), 'future': true},
      ],
      'next': 'abc',
    });
    expect(page.items.map((p) => p.publicId), ['p1', 'p2']);
    expect(page.next, 'abc');
  });

  test('the site carries branding and navigation, with Arabic as the fallback', () {
    final site = SiteInfo.fromJson({
      'name': 'الموقع',
      'branding': {'logoUrl': 'https://cdn.test/logo.png', 'primaryColor': '#112233'},
      'navigation': [
        {'kind': 'section', 'id': 'sports', 'name': 'رياضة'},
        {'kind': 'topic'},
      ],
    });
    expect(site.culture, 'ar');
    expect(site.branding!.primaryColor, '#112233');
    expect(site.navigation.single.id, 'sports');
  });

  test('a post reads its keywords as topics and finds its media by id', () {
    final post = ReaderPost.fromJson({
      'publicId': 'p1',
      'culture': 'ar',
      'title': 'T',
      'permalink': '/news/p1',
      'publishedAt': '2026-12-01T10:00:00Z',
      'keywords': [
        {'conceptId': 40, 'label': 'كرة القدم'},
        {'label': 'no id'},
      ],
      'media': [
        {'id': 'f-1', 'url': 'https://cdn.test/a.jpg', 'role': 'lead'},
        {'id': 'f-2', 'url': 'https://cdn.test/b.jpg'},
      ],
      'seo': {'canonical': 'https://site.test/news/p1'},
    });
    expect(post.keywords.single.id, '40');
    expect(post.lead!.id, 'f-1');
    expect(post.mediaById('f-2')!.url, 'https://cdn.test/b.jpg');
    expect(post.canonical, 'https://site.test/news/p1');
  });

  test('blocks of version 1 are read; unknown or incomplete blocks are skipped', () {
    final blocks = Block.listFromJson({
      'v': 1,
      'blocks': [
        {'type': 'heading', 'level': 9, 'text': 'H'},
        {
          'type': 'paragraph',
          'spans': [
            {'text': 'a', 'bold': true},
            {'text': 'b', 'href': 'https://x.test'},
          ],
        },
        {'type': 'hologram', 'text': '?'},
        {'type': 'image'},
        {
          'type': 'list',
          'ordered': true,
          'items': [
            [
              {'text': 'one'},
            ],
            [],
          ],
        },
        {
          'type': 'gallery',
          'mediaIds': ['f-1', 2],
        },
        {'type': 'embed', 'url': 'https://youtube.test/e', 'provider': 'youtube'},
        {'type': 'divider'},
      ],
    });
    expect(blocks.map((b) => b.runtimeType), [
      HeadingBlock,
      ParagraphBlock,
      ListBlock,
      GalleryBlock,
      EmbedBlock,
      DividerBlock,
    ]);
    expect((blocks[0] as HeadingBlock).level, 6);
    final spans = (blocks[1] as ParagraphBlock).spans;
    expect(spans[0].bold, isTrue);
    expect(spans[1].href, 'https://x.test');
    expect((blocks[2] as ListBlock).items, hasLength(1));
    expect((blocks[3] as GalleryBlock).mediaIds, ['f-1']);
  });

  test('blocks of another version are not read', () {
    expect(
      Block.listFromJson({
        'v': 2,
        'blocks': [
          {'type': 'divider'},
        ],
      }),
      isEmpty,
    );
  });
}
