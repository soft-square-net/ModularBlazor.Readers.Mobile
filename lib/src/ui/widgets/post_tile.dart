import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../api/models.dart';
import '../../routing/router.dart';
import 'common.dart';

/// One post in a list: picture (sized to the screen), section, title, summary, date, reading time.
class PostTile extends StatelessWidget {
  const PostTile(this.card, {super.key, this.large = false});
  final PostCard card;

  /// The first post of the home page: full-width picture.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final media = card.leadMedia;
    final meta = [
      if (card.section != null) card.section!.name,
      DateFormat.yMMMd(locale).format(card.publishedAt.toLocal()),
      if (card.readingMinutes != null) context.l10n.readingMinutes(card.readingMinutes!),
    ].join(' · ');

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (card.archived)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              context.l10n.archived,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.tertiary),
            ),
          ),
        Text(
          card.title,
          style: large ? theme.textTheme.titleLarge : theme.textTheme.titleMedium,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (large && card.summary != null) ...[
          const SizedBox(height: 6),
          Text(card.summary!, style: theme.textTheme.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
        const SizedBox(height: 6),
        Text(meta, style: theme.textTheme.bodySmall),
      ],
    );

    return InkWell(
      onTap: () => context.openPost(card),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (media != null && media.withdrawn)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: WithdrawnBox(aspectRatio: media.aspectRatio),
                    )
                  else if (media != null)
                    LayoutBuilder(
                      builder: (_, box) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AspectRatio(
                          aspectRatio: media.aspectRatio ?? 16 / 9,
                          child: CachedNetworkImage(
                            imageUrl: media.urlFor(box.maxWidth * ratio),
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => const SizedBox(),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  text,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: text),
                  if (media != null) ...[
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: media.withdrawn
                          ? const WithdrawnBox(width: 110, height: 80)
                          : CachedNetworkImage(
                              imageUrl: media.urlFor(110 * ratio),
                              width: 110,
                              height: 80,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => const SizedBox(width: 110, height: 80),
                            ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
