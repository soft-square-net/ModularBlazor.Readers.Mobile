import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @sections.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get sections;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظات'**
  String get saved;

  /// No description provided for @offline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال، تعرض آخر نسخة محفوظة'**
  String get offline;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @loadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحميل'**
  String get loadFailed;

  /// No description provided for @related.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ أيضًا'**
  String get related;

  /// No description provided for @readingMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دقيقة قراءة} =2{دقيقتا قراءة} few{{count} دقائق قراءة} other{{count} دقيقة قراءة}}'**
  String readingMinutes(int count);

  /// No description provided for @postCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا مقالات} =1{مقال واحد} =2{مقالان} few{{count} مقالات} other{{count} مقالًا}}'**
  String postCount(int count);

  /// No description provided for @archived.
  ///
  /// In ar, this message translates to:
  /// **'من الأرشيف'**
  String get archived;

  /// No description provided for @imageWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'صورة محجوبة'**
  String get imageWithdrawn;

  /// No description provided for @notFound.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة غير موجودة'**
  String get notFound;

  /// No description provided for @gone.
  ///
  /// In ar, this message translates to:
  /// **'أزيل هذا المحتوى'**
  String get gone;

  /// No description provided for @share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get share;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @unsave.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المحفوظات'**
  String get unsave;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الأخبار والمقالات والأرشيف'**
  String get searchHint;

  /// No description provided for @noSaved.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ أي مقال بعد'**
  String get noSaved;

  /// No description provided for @noPosts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مقالات'**
  String get noPosts;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @by.
  ///
  /// In ar, this message translates to:
  /// **'بقلم {names}'**
  String by(String names);

  /// No description provided for @searchUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'البحث غير متاح الآن'**
  String get searchUnavailable;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج لـ «{query}»'**
  String noResults(String query);

  /// No description provided for @similarWords.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد الكلمات كما كُتبت، فهذه نتائج لكلمات قريبة منها'**
  String get similarWords;

  /// No description provided for @scopeAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get scopeAll;

  /// No description provided for @scopeCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالي'**
  String get scopeCurrent;

  /// No description provided for @scopeArchive.
  ///
  /// In ar, this message translates to:
  /// **'الأرشيف'**
  String get scopeArchive;

  /// No description provided for @topic.
  ///
  /// In ar, this message translates to:
  /// **'موضوع'**
  String get topic;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
