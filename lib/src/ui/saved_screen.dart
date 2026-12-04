import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/providers.dart';
import 'widgets/common.dart';
import 'widgets/post_tile.dart';

/// Posts the reader saved; the cards are kept on the phone so the list shows offline.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.saved)),
      body: saved.when(
        loading: () => const Loading(),
        error: (_, _) => Failed(onRetry: () => ref.invalidate(savedProvider)),
        data: (items) => items.isEmpty
            ? Empty(context.l10n.noSaved)
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 16, endIndent: 16),
                itemBuilder: (_, i) => PostTile(items[i]),
              ),
      ),
    );
  }
}
