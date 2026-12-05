// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get sections => 'Sections';

  @override
  String get search => 'Search';

  @override
  String get saved => 'Saved';

  @override
  String get offline => 'Offline: showing the last saved copy';

  @override
  String get retry => 'Retry';

  @override
  String get loadFailed => 'Could not load';

  @override
  String get related => 'Read next';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count min read', one: '1 min read');
    return '$_temp0';
  }

  @override
  String postCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
      zero: 'No posts',
    );
    return '$_temp0';
  }

  @override
  String get archived => 'From the archive';

  @override
  String get imageWithdrawn => 'Image withdrawn';

  @override
  String get notFound => 'Page not found';

  @override
  String get gone => 'This content was removed';

  @override
  String get share => 'Share';

  @override
  String get save => 'Save';

  @override
  String get unsave => 'Remove from saved';

  @override
  String get searchHint => 'Search news, articles and the archive';

  @override
  String get noSaved => 'You have not saved anything yet';

  @override
  String get noPosts => 'No posts';

  @override
  String get language => 'Language';

  @override
  String by(String names) {
    return 'By $names';
  }

  @override
  String get searchUnavailable => 'Search is not available right now';

  @override
  String noResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get similarWords => 'Few posts had these exact words, so these match similar words';

  @override
  String get scopeAll => 'All';

  @override
  String get scopeCurrent => 'Current';

  @override
  String get scopeArchive => 'Archive';

  @override
  String get topic => 'Topic';
}
