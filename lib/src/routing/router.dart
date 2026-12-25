import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api/models.dart';
import '../state/providers.dart';
import '../ui/author_screen.dart';
import '../ui/home_shell.dart';
import '../ui/link_screen.dart';
import '../ui/list_screen.dart';
import '../ui/post_screen.dart';
import '../ui/saved_screen.dart';
import '../ui/search_screen.dart';
import '../ui/sections_screen.dart';
import '../ui/home_screen.dart';

/// App routes. Anything that is not an app route is a site path (a permalink from a shared link or a push), which
/// [LinkScreen] resolves through `/v1/resolve`; so the site's own URLs open in the app.
final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/app/sections', builder: (_, _) => const SectionsScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/search',
                builder: (_, state) => SearchScreen(initial: state.uri.queryParameters['q'] ?? ''),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/app/saved', builder: (_, _) => const SavedScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/app/list/:kind/:id',
        builder: (_, state) {
          final kind = state.pathParameters['kind']!;
          final id = state.pathParameters['id']!;
          final title = state.uri.queryParameters['title'] ?? '';
          return kind == 'authors' ? AuthorScreen(id: id, name: title) : ListScreen(source: '$kind/$id', title: title);
        },
      ),
      GoRoute(
        path: '/app/link',
        builder: (_, state) => LinkScreen(path: state.uri.queryParameters['path'] ?? '/'),
      ),
      GoRoute(
        path: '/app/post/:id',
        builder: (_, state) =>
            PostScreen(publicId: state.pathParameters['id']!, culture: state.uri.queryParameters['culture']),
      ),
    ],
    // Any other path is the site's: resolve it.
    errorBuilder: (_, state) => LinkScreen(path: state.uri.path),
  ),
);

extension ReaderNavigation on BuildContext {
  void openPost(PostCard card) => push('/app/post/${Uri.encodeComponent(card.publicId)}');

  void openList(String kind, String id, String title) =>
      push('/app/list/$kind/${Uri.encodeComponent(id)}?title=${Uri.encodeQueryComponent(title)}');

  /// A path of the site (a link inside a post): resolved like a deep link.
  void openSitePath(String path) => push('/app/link?path=${Uri.encodeQueryComponent(path)}');
}

/// The `kind` of a navigation entry as a list route (`section` → `sections`).
String listKind(String kind) => switch (kind) {
  'section' => 'sections',
  'category' => 'categories',
  'topic' => 'topics',
  'author' => 'authors',
  _ => kind,
};

Widget culturePicker(WidgetRef ref, List<String> cultures) => PopupMenuButton<String>(
  icon: const Icon(Icons.translate),
  onSelected: (c) => ref.read(cultureProvider.notifier).set(c),
  itemBuilder: (_) => [
    for (final c in cultures)
      PopupMenuItem(
        value: c,
        child: Text(
          c == 'ar'
              ? 'العربية'
              : c == 'en'
              ? 'English'
              : c,
        ),
      ),
  ],
);
