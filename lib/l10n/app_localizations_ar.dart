// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get home => 'الرئيسية';

  @override
  String get sections => 'الأقسام';

  @override
  String get search => 'بحث';

  @override
  String get saved => 'المحفوظات';

  @override
  String get offline => 'لا يوجد اتصال، تعرض آخر نسخة محفوظة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loadFailed => 'تعذر التحميل';

  @override
  String get related => 'اقرأ أيضًا';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة قراءة',
      few: '$count دقائق قراءة',
      two: 'دقيقتا قراءة',
      one: 'دقيقة قراءة',
    );
    return '$_temp0';
  }

  @override
  String postCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقالًا',
      few: '$count مقالات',
      two: 'مقالان',
      one: 'مقال واحد',
      zero: 'لا مقالات',
    );
    return '$_temp0';
  }

  @override
  String get archived => 'من الأرشيف';

  @override
  String get notFound => 'الصفحة غير موجودة';

  @override
  String get gone => 'أزيل هذا المحتوى';

  @override
  String get share => 'مشاركة';

  @override
  String get save => 'حفظ';

  @override
  String get unsave => 'إزالة من المحفوظات';

  @override
  String get searchHint => 'ابحث في الأخبار والمقالات والأرشيف';

  @override
  String get searchSoon => 'البحث قادم قريبًا';

  @override
  String get noSaved => 'لم تحفظ أي مقال بعد';

  @override
  String get noPosts => 'لا توجد مقالات';

  @override
  String get language => 'اللغة';

  @override
  String by(String names) {
    return 'بقلم $names';
  }
}
