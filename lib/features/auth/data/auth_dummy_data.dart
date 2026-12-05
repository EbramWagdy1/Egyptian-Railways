import 'package:egyptianrailways/features/auth/model/auth_models.dart';

class AuthDummyData {
  AuthDummyData._();

  static const CountryCodeOption egyptCountry = CountryCodeOption(
    nameArabic: 'مصر',
    nameEnglish: 'Egypt',
    flag: '🇪🇬',
    dialCode: '+20',
  );

  static const List<CountryCodeOption> countries = [
    CountryCodeOption(
      nameArabic: 'المملكة المتحدة',
      nameEnglish: 'United Kingdom',
      flag: '🇬🇧',
      dialCode: '+44',
    ),
    CountryCodeOption(
      nameArabic: 'الولايات المتحدة',
      nameEnglish: 'United States',
      flag: '🇺🇸',
      dialCode: '+1',
    ),
    CountryCodeOption(
      nameArabic: 'ألمانيا',
      nameEnglish: 'Germany',
      flag: '🇩🇪',
      dialCode: '+49',
    ),
    CountryCodeOption(
      nameArabic: 'فرنسا',
      nameEnglish: 'France',
      flag: '🇫🇷',
      dialCode: '+33',
    ),
    CountryCodeOption(
      nameArabic: 'إيطاليا',
      nameEnglish: 'Italy',
      flag: '🇮🇹',
      dialCode: '+39',
    ),
    CountryCodeOption(
      nameArabic: 'إسبانيا',
      nameEnglish: 'Spain',
      flag: '🇪🇸',
      dialCode: '+34',
    ),
    CountryCodeOption(
      nameArabic: 'السعودية',
      nameEnglish: 'Saudi Arabia',
      flag: '🇸🇦',
      dialCode: '+966',
    ),
    CountryCodeOption(
      nameArabic: 'الإمارات',
      nameEnglish: 'UAE',
      flag: '🇦🇪',
      dialCode: '+971',
    ),
    CountryCodeOption(
      nameArabic: 'الكويت',
      nameEnglish: 'Kuwait',
      flag: '🇰🇼',
      dialCode: '+965',
    ),
    CountryCodeOption(
      nameArabic: 'قطر',
      nameEnglish: 'Qatar',
      flag: '🇶🇦',
      dialCode: '+974',
    ),
    CountryCodeOption(
      nameArabic: 'الأردن',
      nameEnglish: 'Jordan',
      flag: '🇯🇴',
      dialCode: '+962',
    ),
    CountryCodeOption(
      nameArabic: 'لبنان',
      nameEnglish: 'Lebanon',
      flag: '🇱🇧',
      dialCode: '+961',
    ),
    CountryCodeOption(
      nameArabic: 'اليابان',
      nameEnglish: 'Japan',
      flag: '🇯🇵',
      dialCode: '+81',
    ),
    CountryCodeOption(
      nameArabic: 'الصين',
      nameEnglish: 'China',
      flag: '🇨🇳',
      dialCode: '+86',
    ),
    CountryCodeOption(
      nameArabic: 'تركيا',
      nameEnglish: 'Turkey',
      flag: '🇹🇷',
      dialCode: '+90',
    ),
    CountryCodeOption(
      nameArabic: 'اليونان',
      nameEnglish: 'Greece',
      flag: '🇬🇷',
      dialCode: '+30',
    ),
    CountryCodeOption(
      nameArabic: 'هولندا',
      nameEnglish: 'Netherlands',
      flag: '🇳🇱',
      dialCode: '+31',
    ),
    CountryCodeOption(
      nameArabic: 'كندا',
      nameEnglish: 'Canada',
      flag: '🇨🇦',
      dialCode: '+1',
    ),
    CountryCodeOption(
      nameArabic: 'أستراليا',
      nameEnglish: 'Australia',
      flag: '🇦🇺',
      dialCode: '+61',
    ),
    egyptCountry,
  ];
}
