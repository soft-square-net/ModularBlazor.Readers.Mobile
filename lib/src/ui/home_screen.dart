import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routing/router.dart';
import '../state/providers.dart';
import 'widgets/post_list_view.dart';

/// The site's front page: its newest posts, and the navigation the newsroom chose as chips.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final site = ref.watch(siteProvider).valueOrNull?.value;
    final config = ref.watch(configProvider);
    final logo = site?.branding?.logoUrl;
    final navigation = site?.navigation ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: logo != null
            ? CachedNetworkImage(
                imageUrl: logo,
                height: 32,
                errorWidget: (_, _, _) => Text(site?.name ?? config.appName),
              )
            : Text(site?.name.isNotEmpty == true ? site!.name : config.appName),
        actions: [if (site != null && site.cultures.length > 1) culturePicker(ref, site.cultures)],
      ),
      body: PostListView(
        source: 'home',
        leadLarge: true,
        header: navigation.isEmpty
            ? null
            : SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    for (final entry in navigation)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          label: Text(entry.name),
                          onPressed: () => context.openList(listKind(entry.kind), entry.id, entry.name),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
