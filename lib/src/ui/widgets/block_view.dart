import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/blocks.dart';
import '../../api/models.dart';
import '../../routing/router.dart';
import 'common.dart';

/// Opens a link from a post: site paths stay in the app, web addresses go to the browser.
void openLink(BuildContext context, String href) {
  if (href.startsWith('/')) {
    context.openSitePath(href);
  } else {
    final uri = Uri.tryParse(href);
    if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// Draws the post body from its blocks, natively (no web view). Text follows the app's direction (RTL for Arabic).
class BlockView extends StatefulWidget {
  const BlockView({super.key, required this.blocks, required this.post});
  final List<Block> blocks;
  final ReaderPost post;

  @override
  State<BlockView> createState() => _BlockViewState();
}

class _BlockViewState extends State<BlockView> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _tap(BuildContext context, String href) {
    final recognizer = TapGestureRecognizer()..onTap = () => openLink(context, href);
    _recognizers.add(recognizer);
    return recognizer;
  }

  TextSpan _spans(BuildContext context, List<Span> spans, TextStyle? style) {
    final link = Theme.of(context).colorScheme.primary;
    return TextSpan(
      style: style,
      children: [
        for (final s in spans)
          TextSpan(
            text: s.text,
            style: TextStyle(
              fontWeight: s.bold ? FontWeight.bold : null,
              fontStyle: s.italic ? FontStyle.italic : null,
              color: s.href != null ? link : null,
              decoration: s.href != null ? TextDecoration.underline : null,
            ),
            recognizer: s.href == null ? null : _tap(context, s.href!),
          ),
      ],
    );
  }

  Widget _image(BuildContext context, String mediaId, {String? url, String? alt, String? caption, String? credit}) {
    final media = widget.post.mediaById(mediaId);
    final theme = Theme.of(context);
    if (media?.withdrawn ?? false) return WithdrawnBox(aspectRatio: media!.aspectRatio);
    return LayoutBuilder(
      builder: (context, box) {
        final src = media?.urlFor(box.maxWidth * MediaQuery.devicePixelRatioOf(context)) ?? url;
        if (src == null) return const SizedBox.shrink();
        final note = [?caption, ?credit].join(' — ');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: alt ?? media?.alt,
              image: true,
              child: AspectRatio(
                aspectRatio: media?.aspectRatio ?? 16 / 9,
                child: CachedNetworkImage(imageUrl: src, fit: BoxFit.cover, errorWidget: (_, _, _) => const SizedBox()),
              ),
            ),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(note, style: theme.textTheme.bodySmall),
              ),
          ],
        );
      },
    );
  }

  Widget _block(BuildContext context, Block block) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.7);
    return switch (block) {
      HeadingBlock(:final level, :final text) => Text(
        text,
        style: switch (level) {
          2 => theme.textTheme.headlineSmall,
          3 => theme.textTheme.titleLarge,
          _ => theme.textTheme.titleMedium,
        },
      ),
      ParagraphBlock(:final spans) => Text.rich(_spans(context, spans, body)),
      QuoteBlock(:final text, :final cite) => Container(
        padding: const EdgeInsetsDirectional.only(start: 16),
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: theme.colorScheme.primary, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: body?.copyWith(fontStyle: FontStyle.italic)),
            if (cite != null) Text('— $cite', style: theme.textTheme.bodySmall),
          ],
        ),
      ),
      ListBlock(:final items, :final ordered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 28, child: Text(ordered ? '${i + 1}.' : '•', style: body)),
                  Expanded(child: Text.rich(_spans(context, items[i], body))),
                ],
              ),
            ),
        ],
      ),
      ImageBlock(:final mediaId, :final url, :final alt, :final caption, :final credit) => _image(
        context,
        mediaId,
        url: url,
        alt: alt,
        caption: caption,
        credit: credit,
      ),
      WithdrawnBlock(:final width, :final height) => WithdrawnBox(
        aspectRatio: width != null && height != null && height > 0 ? width / height : null,
      ),
      GalleryBlock(:final mediaIds, :final caption) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 240,
            child: PageView(
              children: [
                for (final id in mediaIds)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    // The page has a fixed height: a placeholder fills it, whatever its picture's shape was.
                    child: (widget.post.mediaById(id)?.withdrawn ?? false)
                        ? const WithdrawnBox.fill()
                        : _image(context, id),
                  ),
              ],
            ),
          ),
          if (caption != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(caption, style: theme.textTheme.bodySmall),
            ),
        ],
      ),
      EmbedBlock(:final url, :final title, :final provider) => _external(
        context,
        provider == 'youtube' || provider == 'vimeo' ? Icons.play_circle : Icons.open_in_new,
        title ?? url,
        url,
      ),
      VideoBlock(:final url, :final title) => _external(context, Icons.play_circle, title ?? url, url),
      AudioBlock(:final url, :final title) => _external(context, Icons.headphones, title ?? url, url),
      DividerBlock() => const Divider(),
    };
  }

  Widget _external(BuildContext context, IconData icon, String label, String url) => Card(
    child: ListTile(
      leading: Icon(icon, size: 36),
      title: Text(label, maxLines: 2),
      onTap: () => openLink(context, url),
    ),
  );

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in widget.blocks)
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: _block(context, block)),
      ],
    );
  }
}
