import 'models.dart';

// The post body as structured blocks (`GET /v1/posts/{id}/blocks`, version 1). The app draws the types it knows and
// skips the others, so a newer exporter never breaks an older app.

/// A run of text with its marks. [href] is an http(s)/mailto address or a path of the site.
class Span {
  const Span(this.text, {this.bold = false, this.italic = false, this.href});
  final String text;
  final bool bold;
  final bool italic;
  final String? href;

  static List<Span> listFromJson(Object? json) => json is List
      ? json
            .whereType<Map<dynamic, dynamic>>()
            .where((s) => s['text'] is String)
            .map(
              (s) => Span(
                s['text'] as String,
                bold: s['bold'] == true,
                italic: s['italic'] == true,
                href: s['href'] is String ? s['href'] as String : null,
              ),
            )
            .toList()
      : const [];
}

sealed class Block {
  const Block();

  /// The block, or null for a type this app does not know (or one missing what it needs).
  static Block? fromJson(Json json) {
    String? text(String key) => json[key] is String && (json[key] as String).isNotEmpty ? json[key] as String : null;
    // A withdrawn file's image, video or audio block: its place, no address.
    if (json['withdrawn'] is Map && const ['image', 'video', 'audio'].contains(json['type'])) {
      final id = text('mediaId');
      int? size(String key) => json[key] is num ? (json[key] as num).toInt() : null;
      return id == null ? null : WithdrawnBlock(id, width: size('width'), height: size('height'));
    }
    switch (json['type']) {
      case 'heading':
        final value = text('text');
        if (value == null) return null;
        final level = json['level'] is num ? (json['level'] as num).toInt().clamp(2, 6) : 2;
        return HeadingBlock(level, value, anchor: text('anchor'));
      case 'paragraph':
        final spans = Span.listFromJson(json['spans']);
        return spans.isEmpty ? null : ParagraphBlock(spans);
      case 'quote':
        final value = text('text');
        return value == null ? null : QuoteBlock(value, cite: text('cite'));
      case 'list':
        final items = json['items'] is List
            ? (json['items'] as List).map(Span.listFromJson).where((i) => i.isNotEmpty).toList()
            : <List<Span>>[];
        return items.isEmpty ? null : ListBlock(items, ordered: json['ordered'] == true);
      case 'image':
        final id = text('mediaId');
        return id == null
            ? null
            : ImageBlock(id, url: text('url'), alt: text('alt'), caption: text('caption'), credit: text('credit'));
      case 'gallery':
        final ids = json['mediaIds'] is List ? (json['mediaIds'] as List).whereType<String>().toList() : <String>[];
        return ids.isEmpty ? null : GalleryBlock(ids, caption: text('caption'));
      case 'embed':
        final url = text('url');
        return url == null ? null : EmbedBlock(url, provider: text('provider') ?? 'web', title: text('title'));
      case 'video':
        final url = text('url');
        return url == null ? null : VideoBlock(url, title: text('title'), posterMediaId: text('posterMediaId'));
      case 'audio':
        final url = text('url');
        return url == null ? null : AudioBlock(url, title: text('title'));
      case 'divider':
        return const DividerBlock();
      default:
        return null;
    }
  }

  /// The blocks of a `{v, blocks}` document; empty for a version this app cannot read.
  static List<Block> listFromJson(Json json) {
    final version = json['v'];
    if (version is! num || version.toInt() != 1) return const [];
    final items = json['blocks'];
    if (items is! List) return const [];
    return items
        .whereType<Map<dynamic, dynamic>>()
        .map((b) => Block.fromJson(b.cast<String, dynamic>()))
        .whereType<Block>()
        .toList();
  }
}

class HeadingBlock extends Block {
  const HeadingBlock(this.level, this.text, {this.anchor});
  final int level;
  final String text;
  final String? anchor;
}

class ParagraphBlock extends Block {
  const ParagraphBlock(this.spans);
  final List<Span> spans;
}

class QuoteBlock extends Block {
  const QuoteBlock(this.text, {this.cite});
  final String text;
  final String? cite;
}

class ListBlock extends Block {
  const ListBlock(this.items, {required this.ordered});
  final List<List<Span>> items;
  final bool ordered;
}

class ImageBlock extends Block {
  const ImageBlock(this.mediaId, {this.url, this.alt, this.caption, this.credit});
  final String mediaId;
  final String? url;
  final String? alt;
  final String? caption;
  final String? credit;
}

class WithdrawnBlock extends Block {
  const WithdrawnBlock(this.mediaId, {this.width, this.height});
  final String mediaId;
  final int? width;
  final int? height;
}

class GalleryBlock extends Block {
  const GalleryBlock(this.mediaIds, {this.caption});
  final List<String> mediaIds;
  final String? caption;
}

class EmbedBlock extends Block {
  const EmbedBlock(this.url, {required this.provider, this.title});
  final String url;
  final String provider;
  final String? title;
}

class VideoBlock extends Block {
  const VideoBlock(this.url, {this.title, this.posterMediaId});
  final String url;
  final String? title;
  final String? posterMediaId;
}

class AudioBlock extends Block {
  const AudioBlock(this.url, {this.title});
  final String url;
  final String? title;
}

class DividerBlock extends Block {
  const DividerBlock();
}
