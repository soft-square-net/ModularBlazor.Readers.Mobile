import 'package:material_ui/material_ui.dart';

import 'widgets/post_list_view.dart';

/// A section, category, topic or author.
class ListScreen extends StatelessWidget {
  const ListScreen({super.key, required this.source, required this.title});
  final String source;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: PostListView(source: source),
  );
}
