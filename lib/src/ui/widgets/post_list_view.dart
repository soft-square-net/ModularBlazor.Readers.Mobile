import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/providers.dart';
import 'common.dart';
import 'post_tile.dart';

/// A list of posts that loads the next page near the end and refreshes on pull.
class PostListView extends ConsumerWidget {
  const PostListView({super.key, required this.source, this.leadLarge = false, this.header});
  final String source;
  final bool leadLarge;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postListProvider(source));
    final controller = ref.read(postListProvider(source).notifier);

    if (state.items.isEmpty) {
      if (state.loading) return const Loading();
      if (state.error != null) return Failed(onRetry: controller.refresh);
      final empty = Empty(context.l10n.noPosts);
      return header == null ? empty : ListView(children: [header!, empty]);
    }

    final extra = (header != null ? 1 : 0) + (state.offline ? 1 : 0);
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView.separated(
        itemCount: extra + state.items.length + (state.done ? 0 : 1),
        separatorBuilder: (_, i) =>
            i < extra ? const SizedBox.shrink() : const Divider(height: 1, indent: 16, endIndent: 16),
        itemBuilder: (context, index) {
          if (state.offline && index == 0) return const OfflineBanner();
          if (header != null && index == (state.offline ? 1 : 0)) return header!;
          final i = index - extra;
          if (i >= state.items.length) {
            if (state.error != null) return Failed(onRetry: controller.more);
            WidgetsBinding.instance.addPostFrameCallback((_) => controller.more());
            return const Loading();
          }
          return PostTile(state.items[i], large: leadLarge && i == 0);
        },
      ),
    );
  }
}
