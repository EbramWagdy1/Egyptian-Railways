import 'package:egyptianrailways/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AppL10n {
  AppL10n._();

  static Locale _locale = const Locale('ar');
  static AppLocalizations _current = lookupAppLocalizations(_locale);

  static Locale get locale => _locale;
  static AppLocalizations get current => _current;
  static bool get isArabic => _locale.languageCode == 'ar';

  static String get routeArrow => isArabic ? '←' : '→';
  static String get chevron => isArabic ? '‹' : '›';

  static void setLocale(Locale locale) {
    final normalized = locale.languageCode == 'en'
        ? const Locale('en')
        : const Locale('ar');
    _locale = normalized;
    _current = lookupAppLocalizations(normalized);
  }

  static const List<String> _arMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _enMonthsFull = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _enMonthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _arWeekdaysFull = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _enWeekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _arWeekdaysShort = [
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
    'أحد',
  ];

  static const List<String> _arCalendarWeekdays = [
    'سبت',
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
  ];

  static const List<String> _enCalendarWeekdays = [
    'Sat',
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
  ];

  static List<String> get calendarHeaderWeekdays =>
      isArabic ? _arCalendarWeekdays : _enCalendarWeekdays;

  static String shortWeekday(int weekday) {
    final idx = (weekday - 1).clamp(0, 6);
    return isArabic ? _arWeekdaysShort[idx] : _enWeekdaysShort[idx];
  }

  static String formatFullDate(DateTime date) {
    final idx = (date.weekday - 1).clamp(0, 6);
    if (isArabic) {
      return '${_arWeekdaysFull[idx]} ${date.day} ${_arMonths[date.month - 1]}';
    }
    return '${_enWeekdaysShort[idx]}, ${_enMonthsShort[date.month - 1]} ${date.day}';
  }

  static String formatShortMonthDay(DateTime date) {
    if (isArabic) {
      return '${date.day} ${_arMonths[date.month - 1]}';
    }
    return '${_enMonthsShort[date.month - 1]} ${date.day}';
  }

  static String formatMonthYear(DateTime date) {
    if (isArabic) {
      return '${_arMonths[date.month - 1]} ${date.year}';
    }
    return '${_enMonthsFull[date.month - 1]} ${date.year}';
  }

  static String formatDayMonthYear(DateTime date) {
    if (isArabic) {
      return '${date.day} ${_arMonths[date.month - 1]} ${date.year}';
    }
    return '${date.day} ${_enMonthsShort[date.month - 1]} ${date.year}';
  }

  static String formatHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatStartsIn(DateTime? startsAt) {
    if (startsAt == null) return '';
    final diff = startsAt.difference(DateTime.now());
    if (diff.isNegative) return current.departed;
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    if (isArabic) {
      if (days > 0) return hours > 0 ? '$days ي $hours س' : '$days ي';
      if (hours > 0) return mins > 0 ? '$hours س $mins د' : '$hours س';
      return '$mins د';
    }
    if (days > 0) return hours > 0 ? '${days}d ${hours}h' : '${days}d';
    if (hours > 0) return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    return '${mins}m';
  }

  static String formatDuration(int minutes) {
    if (minutes <= 0) return '';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (isArabic) {
      if (h > 0 && m > 0) return '$h س $m د';
      if (h > 0) return '$h س';
      return '$m د';
    }
    if (h > 0 && m > 0) return '${h}h ${m}m';
    if (h > 0) return '${h}h';
    return '${m}m';
  }

  static String localizeRecurringDay(String day) {
    const arDays = <String, String>{
      'saturday': 'كل سبت',
      'sunday': 'كل أحد',
      'monday': 'كل إثنين',
      'tuesday': 'كل ثلاثاء',
      'wednesday': 'كل أربعاء',
      'thursday': 'كل خميس',
      'friday': 'كل جمعة',
    };
    const enDays = <String, String>{
      'saturday': 'Every Sat',
      'sunday': 'Every Sun',
      'monday': 'Every Mon',
      'tuesday': 'Every Tue',
      'wednesday': 'Every Wed',
      'thursday': 'Every Thu',
      'friday': 'Every Fri',
    };
    final key = day.trim().toLowerCase();
    return isArabic ? (arDays[key] ?? day) : (enDays[key] ?? day);
  }

  static const Map<String, ({String ar, String en})> _stationMap = {
    'cairo': (ar: 'القاهرة', en: 'Cairo'),
    'cairo station': (ar: 'القاهرة', en: 'Cairo'),
    'cairo ramses': (ar: 'القاهرة', en: 'Cairo'),
    'ramses': (ar: 'القاهرة', en: 'Cairo'),
    'القاهرة': (ar: 'القاهرة', en: 'Cairo'),
    'رمسيس': (ar: 'القاهرة', en: 'Cairo'),
    'bashtil': (ar: 'بشتيل', en: 'Bashtil'),
    'upper egypt': (ar: 'بشتيل', en: 'Bashtil'),
    'upper egypt railway station': (ar: 'بشتيل', en: 'Bashtil'),
    'بشتيل': (ar: 'بشتيل', en: 'Bashtil'),
    'محطة قطارات صعيد مصر بمنطقة بشتيل': (ar: 'بشتيل', en: 'Bashtil'),
    'alexandria': (ar: 'الأسكندرية', en: 'Alexandria'),
    'alexandria station': (ar: 'الأسكندرية', en: 'Alexandria'),
    'الأسكندرية': (ar: 'الأسكندرية', en: 'Alexandria'),
    'الإسكندرية': (ar: 'الإسكندرية', en: 'Alexandria'),
    'محطة الأسكندرية': (ar: 'الأسكندرية', en: 'Alexandria'),
    'sidi gaber': (ar: 'سيدي جابر', en: 'Sidi Gaber'),
    'sidi gaber railway station': (ar: 'سيدي جابر', en: 'Sidi Gaber'),
    'سيدي جابر': (ar: 'سيدي جابر', en: 'Sidi Gaber'),
    'assiut': (ar: 'أسيوط', en: 'Assiut'),
    'assiut station': (ar: 'أسيوط', en: 'Assiut'),
    'أسيوط': (ar: 'أسيوط', en: 'Assiut'),
    'محطة أسيوط': (ar: 'أسيوط', en: 'Assiut'),
    'aswan': (ar: 'أسوان', en: 'Aswan'),
    'aswan station': (ar: 'أسوان', en: 'Aswan'),
    'أسوان': (ar: 'أسوان', en: 'Aswan'),
    'luxor': (ar: 'الأقصر', en: 'Luxor'),
    'luxor station': (ar: 'الأقصر', en: 'Luxor'),
    'الأقصر': (ar: 'الأقصر', en: 'Luxor'),
    'sohag': (ar: 'سوهاج', en: 'Sohag'),
    'sohag station': (ar: 'سوهاج', en: 'Sohag'),
    'سوهاج': (ar: 'سوهاج', en: 'Sohag'),
    'minya': (ar: 'المنيا', en: 'Minya'),
    'minya station': (ar: 'المنيا', en: 'Minya'),
    'المنيا': (ar: 'المنيا', en: 'Minya'),
    'qena': (ar: 'قنا', en: 'Qena'),
    'qena station': (ar: 'قنا', en: 'Qena'),
    'قنا': (ar: 'قنا', en: 'Qena'),
    'beni suef': (ar: 'بني سويف', en: 'Beni Suef'),
    'beni suef station': (ar: 'بني سويف', en: 'Beni Suef'),
    'بني سويف': (ar: 'بني سويف', en: 'Beni Suef'),
    'بنى سويف': (ar: 'بني سويف', en: 'Beni Suef'),
    'fayoum': (ar: 'الفيوم', en: 'Fayoum'),
    'fayoum station': (ar: 'الفيوم', en: 'Fayoum'),
    'الفيوم': (ar: 'الفيوم', en: 'Fayoum'),
    'tanta': (ar: 'طنطا', en: 'Tanta'),
    'tanta station': (ar: 'طنطا', en: 'Tanta'),
    'طنطا': (ar: 'طنطا', en: 'Tanta'),
    'banha': (ar: 'بنها', en: 'Banha'),
    'banha station': (ar: 'بنها', en: 'Banha'),
    'بنها': (ar: 'بنها', en: 'Banha'),
    'mansoura': (ar: 'المنصورة', en: 'Mansoura'),
    'mansoura station': (ar: 'المنصورة', en: 'Mansoura'),
    'المنصورة': (ar: 'المنصورة', en: 'Mansoura'),
    'zagazig': (ar: 'الزقازيق', en: 'Zagazig'),
    'zagazig station': (ar: 'الزقازيق', en: 'Zagazig'),
    'الزقازيق': (ar: 'الزقازيق', en: 'Zagazig'),
    'ismailia': (ar: 'الإسماعيلية', en: 'Ismailia'),
    'ismailia station': (ar: 'الإسماعيلية', en: 'Ismailia'),
    'الإسماعيلية': (ar: 'الإسماعيلية', en: 'Ismailia'),
    'port said': (ar: 'بورسعيد', en: 'Port Said'),
    'port said station': (ar: 'بورسعيد', en: 'Port Said'),
    'بورسعيد': (ar: 'بورسعيد', en: 'Port Said'),
    'suez': (ar: 'السويس', en: 'Suez'),
    'suez station': (ar: 'السويس', en: 'Suez'),
    'السويس': (ar: 'السويس', en: 'Suez'),
    'damanhour': (ar: 'دمنهور', en: 'Damanhour'),
    'damanhour station': (ar: 'دمنهور', en: 'Damanhour'),
    'دمنهور': (ar: 'دمنهور', en: 'Damanhour'),
    'shebin el-kom': (ar: 'شبين الكوم', en: 'Shebin El-Kom'),
    'shebin el-kom station': (ar: 'شبين الكوم', en: 'Shebin El-Kom'),
    'شبين الكوم': (ar: 'شبين الكوم', en: 'Shebin El-Kom'),
    'marsa matrouh': (ar: 'مرسى مطروح', en: 'Marsa Matrouh'),
    'marsa matrouh station': (ar: 'مرسى مطروح', en: 'Marsa Matrouh'),
    'مرسى مطروح': (ar: 'مرسى مطروح', en: 'Marsa Matrouh'),
    'giza': (ar: 'الجيزة', en: 'Giza'),
    'giza station': (ar: 'الجيزة', en: 'Giza'),
    'الجيزة': (ar: 'الجيزة', en: 'Giza'),
  };

  static String localizeStation(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return s;
    final lower = s.toLowerCase();
    final direct = _stationMap[lower];
    if (direct != null) {
      return isArabic ? direct.ar : direct.en;
    }

    var stripped = lower;
    if (stripped.startsWith('محطة ')) {
      stripped = stripped.replaceFirst('محطة ', '').trim();
    } else if (stripped.endsWith(' railway station')) {
      stripped =
          stripped.substring(0, stripped.length - ' railway station'.length).trim();
    } else if (stripped.endsWith(' station')) {
      stripped =
          stripped.substring(0, stripped.length - ' station'.length).trim();
    }
    final entry = _stationMap[stripped];
    if (entry != null) {
      return isArabic ? entry.ar : entry.en;
    }
    return s;
  }
}
