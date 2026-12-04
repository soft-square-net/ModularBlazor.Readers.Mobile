import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [preferencesProvider.overrideWithValue(preferences)]);
  // Keep the local copy bounded.
  container.read(dbProvider).trimCache().ignore();
  runApp(UncontrolledProviderScope(container: container, child: const ReadersApp()));
}
