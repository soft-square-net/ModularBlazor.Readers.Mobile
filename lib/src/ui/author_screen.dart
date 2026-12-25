import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/providers.dart';
import 'widgets/post_list_view.dart';

/// An author: their photo, name, biography and links, then their posts, newest first, loaded page by page.
class AuthorScreen extends ConsumerWidget {
  const AuthorScreen({super.key, required this.id, required this.name});
  final String id;

  /// The name as the post shows it, until (and unless) the author's record answers.
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = ref.watch(authorProvider(id)).valueOrNull;
    final shown = author == null || author.name.isEmpty ? name : author.name;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: PostListView(
        source: 'authors/$id',
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    foregroundImage: author?.photoUrl == null ? null : CachedNetworkImageProvider(author!.photoUrl!),
                    child: const Icon(Icons.person, size: 36),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Semantics(header: true, child: Text(shown, style: theme.textTheme.headlineSmall)),
                  ),
                ],
              ),
              if (author?.bio != null) ...[
                const SizedBox(height: 12),
                Text(author!.bio!, style: theme.textTheme.bodyLarge),
              ],
              if (author != null && author.links.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final link in author.links)
                      ActionChip(
                        avatar: const Icon(Icons.open_in_new, size: 18),
                        label: Text(link.label),
                        onPressed: () => launchUrl(link.url, mode: LaunchMode.externalApplication),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
