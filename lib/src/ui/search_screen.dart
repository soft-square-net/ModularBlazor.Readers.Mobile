import 'package:flutter/material.dart';

import 'widgets/common.dart';

/// Search arrives with M2 (federated search over posts and the archive); this holds its place in the navigation.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.initial = ''});
  final String initial;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: TextEditingController(text: initial),
            enabled: false,
            decoration: InputDecoration(hintText: context.l10n.searchHint, border: InputBorder.none),
          ),
        ),
        body: Empty(context.l10n.searchSoon),
      );
}
