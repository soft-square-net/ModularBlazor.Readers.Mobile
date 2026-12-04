import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api/models.dart';
import '../state/providers.dart';
import 'widgets/common.dart';

/// Opens a site path (a shared permalink, a push, a link in a post): asks `/v1/resolve` what it is and shows the post,
/// following one earlier address at most.
class LinkScreen extends ConsumerStatefulWidget {
  const LinkScreen({super.key, required this.path});
  final String path;

  @override
  ConsumerState<LinkScreen> createState() => _LinkScreenState();
}

class _LinkScreenState extends ConsumerState<LinkScreen> {
  late Future<Resolution> _resolution = _resolve();

  Future<Resolution> _resolve() async {
    final api = ref.read(apiProvider);
    final culture = ref.read(cultureProvider);
    var answer = await api.resolve(widget.path, culture);
    if (answer case MovedTo(:final path)) answer = await api.resolve(Uri.parse(path).path, culture);
    return answer is MovedTo ? const NotFoundPath() : answer;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Resolution>(
        future: _resolution,
        builder: (context, snapshot) {
          final answer = snapshot.data;
          if (answer is ResolvedPost) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                context.pushReplacement('/app/post/${Uri.encodeComponent(answer.publicId)}?culture=${answer.culture}');
              }
            });
          }
          return Scaffold(
            appBar: AppBar(),
            body: switch (snapshot) {
              AsyncSnapshot(hasError: true) => Failed(onRetry: () => setState(() => _resolution = _resolve())),
              AsyncSnapshot(data: GonePost()) => Empty(context.l10n.gone),
              AsyncSnapshot(data: NotFoundPath()) => Empty(context.l10n.notFound),
              _ => const Loading(),
            },
          );
        },
      );
}
