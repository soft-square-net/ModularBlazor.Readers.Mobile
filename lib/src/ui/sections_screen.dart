import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routing/router.dart';
import '../state/providers.dart';
import 'widgets/common.dart';

class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(sectionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.sections)),
      body: sections.when(
        loading: () => const Loading(),
        error: (_, _) => Failed(onRetry: () => ref.invalidate(sectionsProvider)),
        data: (items) => items.isEmpty
            ? Empty(context.l10n.noPosts)
            : RefreshIndicator(
                onRefresh: () => ref.refresh(sectionsProvider.future),
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    title: Text(items[i].name),
                    subtitle: Text(context.l10n.postCount(items[i].posts)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.openList('sections', items[i].id, items[i].name),
                  ),
                ),
              ),
      ),
    );
  }
}
