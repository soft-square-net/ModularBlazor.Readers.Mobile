import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../api/models.dart';
import '../routing/router.dart';
import '../state/providers.dart';
import 'widgets/block_view.dart';
import 'widgets/common.dart';
import 'widgets/post_tile.dart';

/// One post: lead picture, title, byline, body (blocks, or the rendered HTML when it has none), keywords and what to
/// read next. Save keeps the card on the phone; share sends the site's permalink.
class PostScreen extends ConsumerWidget {
  const PostScreen({super.key, required this.publicId, this.culture});
  final String publicId;

  /// The culture a link resolved to; else the reading language.
  final String? culture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final String culture = this.culture ?? ref.watch(cultureProvider);
    final key = (publicId, culture);
    final view = ref.watch(postProvider(key));
    final saved = ref.watch(isSavedProvider(key)).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (view.valueOrNull != null) ...[
            IconButton(
              tooltip: saved ? context.l10n.unsave : context.l10n.save,
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
              onPressed: () {
                final db = ref.read(dbProvider);
                final post = view.value!.post;
                if (saved) {
                  db.unsave(key.$1, key.$2);
                } else {
                  db.save(key.$1, key.$2, jsonEncode(_card(post)));
                }
              },
            ),
            IconButton(
              tooltip: context.l10n.share,
              icon: const Icon(Icons.share),
              onPressed: () {
                final post = view.value!.post;
                final link = post.canonical ?? 'https://${config.siteHost}${post.permalink}';
                SharePlus.instance.share(ShareParams(text: '${post.title}\n$link'));
              },
            ),
          ],
        ],
      ),
      body: view.when(
        loading: () => const Loading(),
        error: (e, _) => Failed(onRetry: () => ref.invalidate(postProvider(key))),
        data: (v) => _PostBody(v),
      ),
    );
  }

  /// What the saved list needs, in the API's card shape.
  static Map<String, dynamic> _card(ReaderPost post) => {
    'publicId': post.publicId,
    'title': post.title,
    'summary': post.summary,
    'permalink': post.permalink,
    'publishedAt': post.publishedAt.toIso8601String(),
    'kind': post.kind,
    'readingMinutes': post.readingMinutes,
    'archived': post.archived,
    if (post.section != null) 'section': {'id': post.section!.id, 'name': post.section!.name},
    if (post.lead != null)
      'leadMedia': {
        'id': post.lead!.id,
        'url': post.lead!.url,
        'alt': post.lead!.alt,
        if (post.lead!.withdrawn) 'withdrawn': <String, dynamic>{},
        'width': post.lead!.width,
        'height': post.lead!.height,
        'sizes': [
          for (final s in post.lead!.sizes) {'width': s.width, 'height': s.height, 'url': s.url},
        ],
      },
  };
}

class _PostBody extends StatelessWidget {
  const _PostBody(this.view);
  final PostView view;

  @override
  Widget build(BuildContext context) {
    final post = view.post;
    final theme = Theme.of(context);
    final lead = post.lead;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final meta = [
      DateFormat.yMMMMd(locale).add_jm().format(post.publishedAt.toLocal()),
      if (post.readingMinutes != null) context.l10n.readingMinutes(post.readingMinutes!),
    ].join(' · ');

    return ListView(
      children: [
        if (view.offline) const OfflineBanner(),
        if (lead != null && lead.withdrawn)
          WithdrawnBox(aspectRatio: lead.aspectRatio)
        else if (lead != null)
          LayoutBuilder(
            builder: (context, box) => AspectRatio(
              aspectRatio: lead.aspectRatio ?? 16 / 9,
              child: CachedNetworkImage(
                imageUrl: lead.urlFor(box.maxWidth * MediaQuery.devicePixelRatioOf(context)),
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox(),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.archived) Chip(label: Text(context.l10n.archived), visualDensity: VisualDensity.compact),
              if (post.section != null)
                InkWell(
                  onTap: () => context.openList('sections', post.section!.id, post.section!.name),
                  child: Text(
                    post.section!.name,
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              const SizedBox(height: 6),
              Text(post.title, style: theme.textTheme.headlineSmall),
              if (post.summary != null) ...[
                const SizedBox(height: 8),
                Text(
                  post.summary!,
                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 8),
              if (post.authors.isNotEmpty) _Byline(post),
              Text(meta, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: view.blocks.isNotEmpty
              ? BlockView(blocks: view.blocks, post: post)
              : view.html != null
              ? HtmlWidget(
                  view.html!,
                  textStyle: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
                  onTapUrl: (url) {
                    openLink(context, url);
                    return true;
                  },
                )
              : const SizedBox.shrink(),
        ),
        if (post.keywords.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final k in post.keywords.where((k) => k.name.isNotEmpty))
                  ActionChip(label: Text(k.name), onPressed: () => context.openList('topics', k.id, k.name)),
              ],
            ),
          ),
        if (view.related.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(context.l10n.related, style: theme.textTheme.titleLarge),
          ),
          for (final card in view.related) PostTile(card),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// "By A, B": each name opens its author's page.
class _Byline extends StatelessWidget {
  const _Byline(this.post);
  final ReaderPost post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold);
    // The words around the names, as the language orders them.
    final words = context.l10n.by('\u0000').split('\u0000');
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(words.first, style: style),
        for (final (i, author) in post.authors.indexed) ...[
          if (i > 0) Text(post.culture == 'ar' ? '، ' : ', ', style: style),
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => context.openList('authors', author.id, author.name),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(author.name, style: style?.copyWith(color: theme.colorScheme.primary)),
              ),
            ),
          ),
        ],
        if (words.last.isNotEmpty) Text(words.last, style: style),
      ],
    );
  }
}
