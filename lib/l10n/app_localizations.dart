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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'سكة حديد مصر'**
  String get appName;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @backToHome.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع للرئيسية'**
  String get backToHome;

  /// No description provided for @scanAnother.
  ///
  /// In ar, this message translates to:
  /// **'مسح تذكرة تانية'**
  String get scanAnother;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ar, this message translates to:
  /// **'احجز تذكرتك في دقايق'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In ar, this message translates to:
  /// **'ابحث اختار كرسيك وفعّل تذكرتك من شباك المحطة'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In ar, this message translates to:
  /// **'تابع قطرك لحظة بلحظة'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In ar, this message translates to:
  /// **'اعرف مكانه والمحطة الجاية وموعد وصوله بالظبط'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات توفر وقتك'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In ar, this message translates to:
  /// **'هنبعتلك لو القطر اتأخر أو الرصيف اتغير أو فضي مكان'**
  String get onboardingBody3;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get start;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @loginWithBiometric.
  ///
  /// In ar, this message translates to:
  /// **'الدخول بالبصمة'**
  String get loginWithBiometric;

  /// No description provided for @signup.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get signup;

  /// No description provided for @signupNow.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دلوقتي'**
  String get signupNow;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get fullName;

  /// No description provided for @mobile.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get mobile;

  /// No description provided for @nationalId.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي'**
  String get nationalId;

  /// No description provided for @agreeTerms.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط والأحكام'**
  String get agreeTerms;

  /// No description provided for @foreignerAccount.
  ///
  /// In ar, this message translates to:
  /// **'حساب للأجانب'**
  String get foreignerAccount;

  /// No description provided for @foreigner.
  ///
  /// In ar, this message translates to:
  /// **'أجنبي · Foreigner'**
  String get foreigner;

  /// No description provided for @egyptian.
  ///
  /// In ar, this message translates to:
  /// **'مصري'**
  String get egyptian;

  /// No description provided for @fullNamePassport.
  ///
  /// In ar, this message translates to:
  /// **'الاسم زي ما في الجواز · Full name'**
  String get fullNamePassport;

  /// No description provided for @nationality.
  ///
  /// In ar, this message translates to:
  /// **'الجنسية · Nationality'**
  String get nationality;

  /// No description provided for @selectNationality.
  ///
  /// In ar, this message translates to:
  /// **'اختار الجنسية · Select'**
  String get selectNationality;

  /// No description provided for @passportNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجواز · Passport number'**
  String get passportNumber;

  /// No description provided for @passportNote.
  ///
  /// In ar, this message translates to:
  /// **'هنستخدم رقم الجواز في التذكرة، وهتعرضه عند الركوب.'**
  String get passportNote;

  /// No description provided for @verifyMobile.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد رقم الموبايل'**
  String get verifyMobile;

  /// No description provided for @enterCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كود التأكيد'**
  String get enterCode;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الكود'**
  String get resendCode;

  /// No description provided for @changeMobile.
  ///
  /// In ar, this message translates to:
  /// **'تغيير رقم الموبايل'**
  String get changeMobile;

  /// No description provided for @codeSentToMobile.
  ///
  /// In ar, this message translates to:
  /// **'بعتنالك كود من 6 أرقام على رقم موبايلك المنتهي بـ {lastDigits}'**
  String codeSentToMobile(String lastDigits);

  /// No description provided for @resendAfter.
  ///
  /// In ar, this message translates to:
  /// **'ممكن تطلب كود جديد بعد {time}'**
  String resendAfter(String time);

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدك الإلكتروني وهنبعتلك كود لاستعادة حسابك.'**
  String get forgotPasswordHint;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الكود'**
  String get sendCode;

  /// No description provided for @backToLogin.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع لتسجيل الدخول'**
  String get backToLogin;

  /// No description provided for @resetPassword.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة السر'**
  String get resetPassword;

  /// No description provided for @codeSentToEmail.
  ///
  /// In ar, this message translates to:
  /// **'بعتنالك كود من 6 أرقام على بريدك الإلكتروني'**
  String get codeSentToEmail;

  /// No description provided for @changeEmail.
  ///
  /// In ar, this message translates to:
  /// **'تغيير البريد الإلكتروني'**
  String get changeEmail;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر جديدة'**
  String get newPassword;

  /// No description provided for @chooseNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة سر جديدة'**
  String get chooseNewPassword;

  /// No description provided for @passwordRules.
  ///
  /// In ar, this message translates to:
  /// **'لازم تكون 8 حروف على الأقل وفيها رقم.'**
  String get passwordRules;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get newPasswordLabel;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر'**
  String get confirmPassword;

  /// No description provided for @passwordStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوية'**
  String get passwordStrong;

  /// No description provided for @savePassword.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كلمة السر'**
  String get savePassword;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا يا {name}'**
  String greeting(String name);

  /// No description provided for @onTime.
  ///
  /// In ar, this message translates to:
  /// **'في الميعاد'**
  String get onTime;

  /// No description provided for @whereTo.
  ///
  /// In ar, this message translates to:
  /// **'رايح فين؟'**
  String get whereTo;

  /// No description provided for @from.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get from;

  /// No description provided for @to.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get to;

  /// No description provided for @oneWay.
  ///
  /// In ar, this message translates to:
  /// **'ذهاب'**
  String get oneWay;

  /// No description provided for @bookTicket.
  ///
  /// In ar, this message translates to:
  /// **'حجز تذكرة'**
  String get bookTicket;

  /// No description provided for @quickBook.
  ///
  /// In ar, this message translates to:
  /// **'حجز سريع'**
  String get quickBook;

  /// No description provided for @stations.
  ///
  /// In ar, this message translates to:
  /// **'المحطات'**
  String get stations;

  /// No description provided for @trackTrain.
  ///
  /// In ar, this message translates to:
  /// **'تتبع قطر'**
  String get trackTrain;

  /// No description provided for @myTicketsShort.
  ///
  /// In ar, this message translates to:
  /// **'تذاكري'**
  String get myTicketsShort;

  /// No description provided for @frequentTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلات بتكررها'**
  String get frequentTrips;

  /// No description provided for @startsIn.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ بعد {time}'**
  String startsIn(String time);

  /// No description provided for @nextTrip.
  ///
  /// In ar, this message translates to:
  /// **'رحلتك الجاية · قطار {train}'**
  String nextTrip(String train);

  /// No description provided for @delayedBy.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {minutes} د'**
  String delayedBy(String minutes);

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلاتي'**
  String get tabTrips;

  /// No description provided for @tabTrack.
  ///
  /// In ar, this message translates to:
  /// **'تتبع'**
  String get tabTrack;

  /// No description provided for @tabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabAccount;

  /// No description provided for @selectStation.
  ///
  /// In ar, this message translates to:
  /// **'اختار المحطة'**
  String get selectStation;

  /// No description provided for @searchStation.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن محطة...'**
  String get searchStation;

  /// No description provided for @popularStations.
  ///
  /// In ar, this message translates to:
  /// **'محطات بتبحث عنها'**
  String get popularStations;

  /// No description provided for @areaAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get areaAll;

  /// No description provided for @areaCairo.
  ///
  /// In ar, this message translates to:
  /// **'القاهرة'**
  String get areaCairo;

  /// No description provided for @areaUpperEgypt.
  ///
  /// In ar, this message translates to:
  /// **'الصعيد'**
  String get areaUpperEgypt;

  /// No description provided for @areaDelta.
  ///
  /// In ar, this message translates to:
  /// **'الدلتا'**
  String get areaDelta;

  /// No description provided for @selectDate.
  ///
  /// In ar, this message translates to:
  /// **'اختار التاريخ'**
  String get selectDate;

  /// No description provided for @oneWayOnly.
  ///
  /// In ar, this message translates to:
  /// **'ذهاب فقط'**
  String get oneWayOnly;

  /// No description provided for @roundTrip.
  ///
  /// In ar, this message translates to:
  /// **'ذهاب وعودة'**
  String get roundTrip;

  /// No description provided for @confirmDate.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التاريخ'**
  String get confirmDate;

  /// No description provided for @chooseSeat.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الكرسي'**
  String get chooseSeat;

  /// No description provided for @selectSeatTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار كرسيك'**
  String get selectSeatTitle;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBooking;

  /// No description provided for @addPassenger.
  ///
  /// In ar, this message translates to:
  /// **'إضافة راكب'**
  String get addPassenger;

  /// No description provided for @savedPassengers.
  ///
  /// In ar, this message translates to:
  /// **'الركاب المحفوظين'**
  String get savedPassengers;

  /// No description provided for @seatsLeft.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {n} كرسي'**
  String seatsLeft(int n);

  /// No description provided for @carAndSeat.
  ///
  /// In ar, this message translates to:
  /// **'عربة {car} · كرسي {seat}'**
  String carAndSeat(String car, String seat);

  /// No description provided for @trainNumber.
  ///
  /// In ar, this message translates to:
  /// **'قطر {n}'**
  String trainNumber(String n);

  /// No description provided for @activationTitle.
  ///
  /// In ar, this message translates to:
  /// **'لازم تفعّل تذكرتك من المحطة'**
  String get activationTitle;

  /// No description provided for @departureTime.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد القطر'**
  String get departureTime;

  /// No description provided for @activationDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر ميعاد للتفعيل'**
  String get activationDeadline;

  /// No description provided for @arriveAtStation.
  ///
  /// In ar, this message translates to:
  /// **'الوصول للمحطة'**
  String get arriveAtStation;

  /// No description provided for @activationRule1.
  ///
  /// In ar, this message translates to:
  /// **'كون موجود في المحطة قبل ميعاد القطر بساعة على الأقل.'**
  String get activationRule1;

  /// No description provided for @activationRule2.
  ///
  /// In ar, this message translates to:
  /// **'فعّل التذكرة من شباك المحطة عن طريق مسح الـ QR.'**
  String get activationRule2;

  /// No description provided for @activationRule3.
  ///
  /// In ar, this message translates to:
  /// **'لو التذكرة ماتفعلتش قبل الميعاد بـ 30 دقيقة، هتتلغي فورًا.'**
  String get activationRule3;

  /// No description provided for @activationFineNote.
  ///
  /// In ar, this message translates to:
  /// **'هتتحسب عليك غرامة بقيمة ثمن التذكرة (1/8)، وبتتدفع مع تذكرتك الجاية في الشباك.'**
  String get activationFineNote;

  /// No description provided for @understoodAndAgree.
  ///
  /// In ar, this message translates to:
  /// **'فهمت الشروط وموافق'**
  String get understoodAndAgree;

  /// No description provided for @agreeAndContinue.
  ///
  /// In ar, this message translates to:
  /// **'أوافق وأكمل الحجز'**
  String get agreeAndContinue;

  /// No description provided for @bookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم الحجز بنجاح'**
  String get bookingConfirmed;

  /// No description provided for @activateBeforeNote.
  ///
  /// In ar, this message translates to:
  /// **'فعّل تذكرتك من الشباك قبل {time} وإلا هتتلغي'**
  String activateBeforeNote(String time);

  /// No description provided for @beAtStationBefore.
  ///
  /// In ar, this message translates to:
  /// **'كون في المحطة قبل القطر بساعة لتفعيل تذكرتك'**
  String get beAtStationBefore;

  /// No description provided for @activationDeadlineNote.
  ///
  /// In ar, this message translates to:
  /// **'آخر ميعاد للتفعيل {time}. لو ماتفعلتش هتتلغي ويتحسب عليك غرامة 1/8 ثمن التذكرة.'**
  String activationDeadlineNote(String time);

  /// No description provided for @status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get status;

  /// No description provided for @pendingActivation.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التفعيل'**
  String get pendingActivation;

  /// No description provided for @activated.
  ///
  /// In ar, this message translates to:
  /// **'مفعّلة'**
  String get activated;

  /// No description provided for @viewTicket.
  ///
  /// In ar, this message translates to:
  /// **'عرض التذكرة'**
  String get viewTicket;

  /// No description provided for @saveOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'حفظ في الموبايل'**
  String get saveOnPhone;

  /// No description provided for @bookingDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الحجز'**
  String get bookingDate;

  /// No description provided for @ticketStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة التذكرة'**
  String get ticketStatus;

  /// No description provided for @bookingNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحجز'**
  String get bookingNumber;

  /// No description provided for @cancelTicket.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التذكرة'**
  String get cancelTicket;

  /// No description provided for @cancelWarning.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء بيرجّع الكرسي متاح لغيرك، ومينفعش يتراجع عنه.'**
  String get cancelWarning;

  /// No description provided for @autoCancelledTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتلغت تذكرتك تلقائي'**
  String get autoCancelledTitle;

  /// No description provided for @autoCancelledReason.
  ///
  /// In ar, this message translates to:
  /// **'ماتفعلتش قبل الميعاد بـ 30 دقيقة ({time})'**
  String autoCancelledReason(String time);

  /// No description provided for @autoCancelled.
  ///
  /// In ar, this message translates to:
  /// **'اتلغت تلقائي'**
  String get autoCancelled;

  /// No description provided for @fineDue.
  ///
  /// In ar, this message translates to:
  /// **'غرامة مستحقة'**
  String get fineDue;

  /// No description provided for @fineDueBody.
  ///
  /// In ar, this message translates to:
  /// **'ثمن التذكرة (1/8)، هتتدفع في شباك المحطة مع تذكرتك الجاية.'**
  String get fineDueBody;

  /// No description provided for @seatReleased.
  ///
  /// In ar, this message translates to:
  /// **'الكرسي رجع متاح لغيرك.'**
  String get seatReleased;

  /// No description provided for @bookNewTicket.
  ///
  /// In ar, this message translates to:
  /// **'احجز تذكرة جديدة'**
  String get bookNewTicket;

  /// No description provided for @fineBanner.
  ///
  /// In ar, this message translates to:
  /// **'عليك غرامة مستحقة (1/8 ثمن تذكرة اتلغت تلقائي)، هتتدفع مع تذكرتك الجاية.'**
  String get fineBanner;

  /// No description provided for @due.
  ///
  /// In ar, this message translates to:
  /// **'مستحقة'**
  String get due;

  /// No description provided for @myTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلاتي'**
  String get myTrips;

  /// No description provided for @tripsUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادمة'**
  String get tripsUpcoming;

  /// No description provided for @tripsPast.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get tripsPast;

  /// No description provided for @tripsCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغية'**
  String get tripsCancelled;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت'**
  String get completed;

  /// No description provided for @rateYourTrip.
  ///
  /// In ar, this message translates to:
  /// **'قيّم رحلتك'**
  String get rateYourTrip;

  /// No description provided for @ratedOutOf.
  ///
  /// In ar, this message translates to:
  /// **'تم التقييم · {n} من 5'**
  String ratedOutOf(int n);

  /// No description provided for @bookReturn.
  ///
  /// In ar, this message translates to:
  /// **'احجز العودة'**
  String get bookReturn;

  /// No description provided for @notBooked.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحجز'**
  String get notBooked;

  /// No description provided for @suggestedReturnTrip.
  ///
  /// In ar, this message translates to:
  /// **'رحلة العودة المقترحة'**
  String get suggestedReturnTrip;

  /// No description provided for @searchTripsHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم القطر أو المحطة...'**
  String get searchTripsHint;

  /// No description provided for @noTripsFound.
  ///
  /// In ar, this message translates to:
  /// **'مفيش رحلات هنا دلوقتي'**
  String get noTripsFound;

  /// No description provided for @liveTracking.
  ///
  /// In ar, this message translates to:
  /// **'تتبع القطر'**
  String get liveTracking;

  /// No description provided for @trackTrainNumber.
  ///
  /// In ar, this message translates to:
  /// **'تتبع قطر {n}'**
  String trackTrainNumber(String n);

  /// No description provided for @nextStation.
  ///
  /// In ar, this message translates to:
  /// **'المحطة الجاية'**
  String get nextStation;

  /// No description provided for @tripProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الرحلة'**
  String get tripProgress;

  /// No description provided for @remainingDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة المتبقية'**
  String get remainingDistance;

  /// No description provided for @expectedArrival.
  ///
  /// In ar, this message translates to:
  /// **'الوصول المتوقع'**
  String get expectedArrival;

  /// No description provided for @currentSpeed.
  ///
  /// In ar, this message translates to:
  /// **'السرعة الحالية'**
  String get currentSpeed;

  /// No description provided for @shareMyTrip.
  ///
  /// In ar, this message translates to:
  /// **'أنا في القطر الآن - شارك مكانه'**
  String get shareMyTrip;

  /// No description provided for @tripShareCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ تفاصيل الرحلة للمشاركة'**
  String get tripShareCopied;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @rateTripTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم رحلتك'**
  String get rateTripTitle;

  /// No description provided for @submitRating.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقييم · +{points} نقاط'**
  String submitRating(int points);

  /// No description provided for @howWasTrip.
  ///
  /// In ar, this message translates to:
  /// **'إزاي كانت رحلتك؟'**
  String get howWasTrip;

  /// No description provided for @whatDidYouLike.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي عجبك؟'**
  String get whatDidYouLike;

  /// No description provided for @yourNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظاتك (اختياري)'**
  String get yourNotes;

  /// No description provided for @notesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أي حاجة تحب نعرفها...'**
  String get notesHint;

  /// No description provided for @ratingVeryBad.
  ///
  /// In ar, this message translates to:
  /// **'سيئة جدًا'**
  String get ratingVeryBad;

  /// No description provided for @ratingAcceptable.
  ///
  /// In ar, this message translates to:
  /// **'مقبولة'**
  String get ratingAcceptable;

  /// No description provided for @ratingGood.
  ///
  /// In ar, this message translates to:
  /// **'كويسة'**
  String get ratingGood;

  /// No description provided for @ratingVeryGood.
  ///
  /// In ar, this message translates to:
  /// **'كويسة جدًا'**
  String get ratingVeryGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In ar, this message translates to:
  /// **'ممتازة'**
  String get ratingExcellent;

  /// No description provided for @tagComfortableSeats.
  ///
  /// In ar, this message translates to:
  /// **'راحة الكراسي'**
  String get tagComfortableSeats;

  /// No description provided for @tagOnTime.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام بالمواعيد'**
  String get tagOnTime;

  /// No description provided for @tagCarriageCleanliness.
  ///
  /// In ar, this message translates to:
  /// **'نظافة العربة'**
  String get tagCarriageCleanliness;

  /// No description provided for @tagEasyBooking.
  ///
  /// In ar, this message translates to:
  /// **'سهولة الحجز'**
  String get tagEasyBooking;

  /// No description provided for @tagStaffBehaviour.
  ///
  /// In ar, this message translates to:
  /// **'معاملة الموظفين'**
  String get tagStaffBehaviour;

  /// No description provided for @tagAirConditioning.
  ///
  /// In ar, this message translates to:
  /// **'التكييف'**
  String get tagAirConditioning;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get account;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @security.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get security;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @suggestionsComplaints.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات وشكاوى'**
  String get suggestionsComplaints;

  /// No description provided for @support.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get support;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إنترنت'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In ar, this message translates to:
  /// **'تذاكرك المحفوظة لسه متاحة، وتقدر تحاول تاني لما النت يرجع.'**
  String get offlineBody;

  /// No description provided for @retryConnection.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryConnection;

  /// No description provided for @viewSavedTickets.
  ///
  /// In ar, this message translates to:
  /// **'عرض التذاكر المحفوظة'**
  String get viewSavedTickets;

  /// No description provided for @serverErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'في مشكلة في السيرفر'**
  String get serverErrorTitle;

  /// No description provided for @serverErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'السيرفر مش متاح حاليًا، بنشتغل على حل المشكلة. جرب تحاول تاني بعد شوية.'**
  String get serverErrorBody;

  /// No description provided for @searchStationHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن محطة'**
  String get searchStationHint;

  /// No description provided for @nearestTrain.
  ///
  /// In ar, this message translates to:
  /// **'أقرب قطر'**
  String get nearestTrain;

  /// No description provided for @areaGiza.
  ///
  /// In ar, this message translates to:
  /// **'الجيزة'**
  String get areaGiza;

  /// No description provided for @areaAlexandria.
  ///
  /// In ar, this message translates to:
  /// **'الإسكندرية'**
  String get areaAlexandria;

  /// No description provided for @noStationsFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محطات مطابقة'**
  String get noStationsFound;

  /// No description provided for @passenger.
  ///
  /// In ar, this message translates to:
  /// **'الراكب'**
  String get passenger;

  /// No description provided for @passengerNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم الراكب'**
  String get passengerNameHint;

  /// No description provided for @nationalIdHint.
  ///
  /// In ar, this message translates to:
  /// **'14 رقم'**
  String get nationalIdHint;

  /// No description provided for @relationship.
  ///
  /// In ar, this message translates to:
  /// **'العلاقة'**
  String get relationship;

  /// No description provided for @savePassenger.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الراكب'**
  String get savePassenger;

  /// No description provided for @enterPassengerName.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك أدخل اسم الراكب'**
  String get enterPassengerName;

  /// No description provided for @yourTicket.
  ///
  /// In ar, this message translates to:
  /// **'تذكرتك'**
  String get yourTicket;

  /// No description provided for @carAndSeatSlash.
  ///
  /// In ar, this message translates to:
  /// **'عربة / كرسي'**
  String get carAndSeatSlash;

  /// No description provided for @train.
  ///
  /// In ar, this message translates to:
  /// **'قطار'**
  String get train;

  /// No description provided for @car.
  ///
  /// In ar, this message translates to:
  /// **'عربة'**
  String get car;

  /// No description provided for @seat.
  ///
  /// In ar, this message translates to:
  /// **'كرسي'**
  String get seat;

  /// No description provided for @platform.
  ///
  /// In ar, this message translates to:
  /// **'رصيف'**
  String get platform;

  /// No description provided for @share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get share;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @ticketSavedToPhone.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التذكرة في الموبايل'**
  String get ticketSavedToPhone;

  /// No description provided for @ticketDetailsCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ تفاصيل التذكرة'**
  String get ticketDetailsCopied;

  /// No description provided for @confirmCancel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإلغاء'**
  String get confirmCancel;

  /// No description provided for @choosePassenger.
  ///
  /// In ar, this message translates to:
  /// **'اختار الراكب'**
  String get choosePassenger;

  /// No description provided for @addNewPassenger.
  ///
  /// In ar, this message translates to:
  /// **'إضافة راكب جديد'**
  String get addNewPassenger;

  /// No description provided for @passengerAdded.
  ///
  /// In ar, this message translates to:
  /// **'تم إضافة الراكب وحفظه بنجاح'**
  String get passengerAdded;

  /// No description provided for @callUs.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بنا'**
  String get callUs;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get appVersion;

  /// No description provided for @general.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get general;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة السر'**
  String get changePassword;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get version;

  /// No description provided for @termsAndConditions.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsAndConditions;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بيك'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لحجز تذكرتك'**
  String get loginSubtitle;

  /// No description provided for @or.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get or;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حساب؟ '**
  String get noAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'عندك حساب؟ '**
  String get alreadyHaveAccount;

  /// No description provided for @loginNow.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك'**
  String get loginNow;

  /// No description provided for @fullNameHint.
  ///
  /// In ar, this message translates to:
  /// **'إبرام سامي'**
  String get fullNameHint;

  /// No description provided for @verifyEmail.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البريد الإلكتروني'**
  String get verifyEmail;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر'**
  String get forgotPasswordTitle;

  /// No description provided for @passwordWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيفة'**
  String get passwordWeak;

  /// No description provided for @passwordMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get passwordMedium;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة السر بنجاح'**
  String get passwordChangedSuccess;

  /// No description provided for @codeResentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إعادة إرسال الكود إلى بريدك الإلكتروني'**
  String get codeResentSuccess;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر يجب أن تكون 8 حروف على الأقل وتحتوي على رقم'**
  String get invalidPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر غير متطابقة'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterRequiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get enterRequiredField;

  /// No description provided for @invalidNationalId.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي يجب أن يتكون من 14 رقمًا'**
  String get invalidNationalId;

  /// No description provided for @invalidMobile.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم موبايل مصري صحيح'**
  String get invalidMobile;

  /// No description provided for @selectNationalityError.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك اختار الجنسية'**
  String get selectNationalityError;

  /// No description provided for @emailConfirmedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد البريد الإلكتروني بنجاح، سجّل دخولك الآن'**
  String get emailConfirmedSuccess;

  /// No description provided for @passwordBilingual.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر · Password'**
  String get passwordBilingual;

  /// No description provided for @logoutSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الخروج بنجاح'**
  String get logoutSuccess;

  /// No description provided for @unexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع، حاول مرة أخرى'**
  String get unexpectedError;

  /// No description provided for @connectionTimeoutError.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الاتصال، تأكد من الإنترنت وحاول تاني'**
  String get connectionTimeoutError;

  /// No description provided for @noConnectionError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالسيرفر، تأكد من الإنترنت'**
  String get noConnectionError;

  /// No description provided for @confirmPasswordBilingual.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر · Confirm password'**
  String get confirmPasswordBilingual;

  /// No description provided for @selectCountryCode.
  ///
  /// In ar, this message translates to:
  /// **'اختار كود الدولة · Country code'**
  String get selectCountryCode;

  /// No description provided for @passwordMinHint.
  ///
  /// In ar, this message translates to:
  /// **'8 حروف على الأقل'**
  String get passwordMinHint;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get saveChanges;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث بيانات الحساب بنجاح'**
  String get profileUpdatedSuccess;

  /// No description provided for @complaintsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'شاركنا اقتراحك أو شكواك وسنتابع معك في أقرب وقت'**
  String get complaintsSubtitle;

  /// No description provided for @complaintTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get complaintTypeLabel;

  /// No description provided for @complaintMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get complaintMessageLabel;

  /// No description provided for @complaintMessageHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تفاصيل الاقتراح أو الشكوى هنا...'**
  String get complaintMessageHint;

  /// No description provided for @complaintMessageMinError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى كتابة حرفين على الأقل'**
  String get complaintMessageMinError;

  /// No description provided for @sendComplaint.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get sendComplaint;

  /// No description provided for @complaintSubmittedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالتك بنجاح، شكرًا لتواصلك معنا'**
  String get complaintSubmittedSuccess;

  /// No description provided for @previousComplaintsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشكاوى والاقتراحات السابقة'**
  String get previousComplaintsTitle;

  /// No description provided for @noComplaintsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم ترسل أي اقتراحات أو شكاوى بعد'**
  String get noComplaintsYet;

  /// No description provided for @supportResponseLabel.
  ///
  /// In ar, this message translates to:
  /// **'رد خدمة العملاء'**
  String get supportResponseLabel;

  /// No description provided for @complaintTypeSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get complaintTypeSuggestion;

  /// No description provided for @complaintTypeComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get complaintTypeComplaint;

  /// No description provided for @complaintStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get complaintStatusOpen;

  /// No description provided for @complaintStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري المعالجة'**
  String get complaintStatusInProgress;

  /// No description provided for @complaintStatusResolved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحل'**
  String get complaintStatusResolved;

  /// No description provided for @complaintStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get complaintStatusRejected;

  /// No description provided for @stationDeparturesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد القطارات'**
  String get stationDeparturesTitle;

  /// No description provided for @nextDeparturesTab.
  ///
  /// In ar, this message translates to:
  /// **'الأقرب الآن'**
  String get nextDeparturesTab;

  /// No description provided for @todayDeparturesTab.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayDeparturesTab;

  /// No description provided for @tomorrowDeparturesTab.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get tomorrowDeparturesTab;

  /// No description provided for @pickDateTab.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ آخر'**
  String get pickDateTab;

  /// No description provided for @noDeparturesFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رحلات مجدولة في هذا الوقت'**
  String get noDeparturesFound;

  /// No description provided for @serviceAvailable.
  ///
  /// In ar, this message translates to:
  /// **'خدمة متاحة'**
  String get serviceAvailable;

  /// No description provided for @nearestTrainTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'أقرب قطر (غدًا)'**
  String get nearestTrainTomorrow;

  /// No description provided for @noNearbyTrain.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد قطر قريب'**
  String get noNearbyTrain;

  /// No description provided for @destinationTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى {destination}'**
  String destinationTo(String destination);

  /// No description provided for @outboundStepBanner.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة 1 من 2 · اختر قطار الذهاب'**
  String get outboundStepBanner;

  /// No description provided for @returnStepBanner.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة 2 من 2 · اختر قطار العودة'**
  String get returnStepBanner;

  /// No description provided for @outboundBookedSelectReturn.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز تذكرة الذهاب بنجاح، اختر الآن قطار العودة'**
  String get outboundBookedSelectReturn;

  /// No description provided for @outboundTicketLabel.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة الذهاب'**
  String get outboundTicketLabel;

  /// No description provided for @returnTicketLabel.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة العودة'**
  String get returnTicketLabel;

  /// No description provided for @saveTicketsOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التذاكر في الموبايل'**
  String get saveTicketsOnPhone;

  /// No description provided for @ticketsSavedToPhone.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التذاكر في الموبايل'**
  String get ticketsSavedToPhone;

  /// No description provided for @savedTicketsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التذاكر المحفوظة'**
  String get savedTicketsTitle;

  /// No description provided for @noSavedTicketsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ أي تذاكر على الموبايل بعد'**
  String get noSavedTicketsYet;

  /// No description provided for @ticketRemovedFromSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التذكرة من المحفوظات'**
  String get ticketRemovedFromSaved;

  /// No description provided for @ticketCancelledTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء التذكرة'**
  String get ticketCancelledTitle;

  /// No description provided for @ticketCancelledSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء تذكرتك بنجاح'**
  String get ticketCancelledSuccess;

  /// No description provided for @shareLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط مشاركة التذكرة'**
  String get shareLinkCopied;

  /// No description provided for @ratingSubmittedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال تقييمك بنجاح، شكرًا لك'**
  String get ratingSubmittedSuccess;

  /// No description provided for @cannotCancelTicket.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إلغاء هذه التذكرة حاليًا'**
  String get cannotCancelTicket;

  /// No description provided for @outstandingFineMessage.
  ///
  /// In ar, this message translates to:
  /// **'عليك غرامة مستحقة بقيمة {amount} جنيه، هتتدفع مع تذكرتك الجاية في الشباك.'**
  String outstandingFineMessage(String amount);

  /// No description provided for @pleaseSelectDepartureDate.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك اختر تاريخ الرحلة أولاً'**
  String get pleaseSelectDepartureDate;

  /// No description provided for @pleaseSelectReturnDate.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك اختر تاريخ العودة أولاً'**
  String get pleaseSelectReturnDate;

  /// No description provided for @chooseReturnLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختار العودة'**
  String get chooseReturnLabel;

  /// No description provided for @outboundPrefix.
  ///
  /// In ar, this message translates to:
  /// **'ذهاب'**
  String get outboundPrefix;

  /// No description provided for @returnPrefix.
  ///
  /// In ar, this message translates to:
  /// **'عودة'**
  String get returnPrefix;

  /// No description provided for @chooseDeparturePrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختار تاريخ الذهاب'**
  String get chooseDeparturePrompt;

  /// No description provided for @chooseReturnPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختار تاريخ العودة'**
  String get chooseReturnPrompt;

  /// No description provided for @noTrainsAvailableToday.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قطارات متاحة في هذا اليوم'**
  String get noTrainsAvailableToday;

  /// No description provided for @noCarriagesAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عربات متاحة لهذا القطار'**
  String get noCarriagesAvailable;

  /// No description provided for @noSeatsAvailableInTrain.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مقاعد متاحة في هذا القطار'**
  String get noSeatsAvailableInTrain;

  /// No description provided for @bookingInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري تأكيد الحجز...'**
  String get bookingInProgress;

  /// No description provided for @selectSeatAction.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الكرسي'**
  String get selectSeatAction;

  /// No description provided for @notifySeatAvailable.
  ///
  /// In ar, this message translates to:
  /// **'نبهني لو فضي مكان'**
  String get notifySeatAvailable;

  /// No description provided for @alertEnabledCheck.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل التنبيه ✓'**
  String get alertEnabledCheck;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filterFastest.
  ///
  /// In ar, this message translates to:
  /// **'الأسرع'**
  String get filterFastest;

  /// No description provided for @filterFirstClass.
  ///
  /// In ar, this message translates to:
  /// **'أولى'**
  String get filterFirstClass;

  /// No description provided for @filterAc.
  ///
  /// In ar, this message translates to:
  /// **'مكيف'**
  String get filterAc;

  /// No description provided for @trainDelayed.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get trainDelayed;

  /// No description provided for @trainFull.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get trainFull;

  /// No description provided for @trainInProgress.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get trainInProgress;

  /// No description provided for @bookingConfirmedStatus.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get bookingConfirmedStatus;

  /// No description provided for @seatLegendAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get seatLegendAvailable;

  /// No description provided for @seatLegendSelected.
  ///
  /// In ar, this message translates to:
  /// **'مختارك'**
  String get seatLegendSelected;

  /// No description provided for @seatLegendBooked.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get seatLegendBooked;

  /// No description provided for @coachNumber.
  ///
  /// In ar, this message translates to:
  /// **'عربة {n}'**
  String coachNumber(int n);

  /// No description provided for @departed.
  ///
  /// In ar, this message translates to:
  /// **'انطلق'**
  String get departed;

  /// No description provided for @leftStation.
  ///
  /// In ar, this message translates to:
  /// **'غادر'**
  String get leftStation;

  /// No description provided for @platformNumber.
  ///
  /// In ar, this message translates to:
  /// **'رصيف {n}'**
  String platformNumber(String n);

  /// No description provided for @emptyTrackingTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش قطارات محجوزة للتتبع حالياً'**
  String get emptyTrackingTitle;

  /// No description provided for @emptyTrackingBody.
  ///
  /// In ar, this message translates to:
  /// **'لما تحجز رحلة، تقدر تتابع القطر لحظة بلحظة وتبدل بين رحلاتك من هنا.'**
  String get emptyTrackingBody;

  /// No description provided for @bookYourTripNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز رحلتك دلوقتي'**
  String get bookYourTripNow;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @shareTrainLocationTitle.
  ///
  /// In ar, this message translates to:
  /// **'شارك مكان القطار'**
  String get shareTrainLocationTitle;

  /// No description provided for @howToShare.
  ///
  /// In ar, this message translates to:
  /// **'تحب تشارك إزاي؟'**
  String get howToShare;

  /// No description provided for @manualReportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبليغ يدوي'**
  String get manualReportTitle;

  /// No description provided for @manualReportSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار المحطة وحالة القطر الحالية'**
  String get manualReportSubtitle;

  /// No description provided for @copyTripDetails.
  ///
  /// In ar, this message translates to:
  /// **'نسخ تفاصيل الرحلة للمشاركة'**
  String get copyTripDetails;

  /// No description provided for @manualReportSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبليغ يدوي عن حالة القطر'**
  String get manualReportSheetTitle;

  /// No description provided for @manualReportSheetSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر المحطة الحالية أو الأقرب وحالة القطر'**
  String get manualReportSheetSubtitle;

  /// No description provided for @currentOrNearestStation.
  ///
  /// In ar, this message translates to:
  /// **'المحطة الحالية / الأقرب'**
  String get currentOrNearestStation;

  /// No description provided for @trainConditionLabel.
  ///
  /// In ar, this message translates to:
  /// **'حالة القطر'**
  String get trainConditionLabel;

  /// No description provided for @trainStopped.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get trainStopped;

  /// No description provided for @approxDelayDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة التأخير التقريبية'**
  String get approxDelayDuration;

  /// No description provided for @minutesCount.
  ///
  /// In ar, this message translates to:
  /// **'{m} دقيقة'**
  String minutesCount(int m);

  /// No description provided for @optionalNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة إضافية (اختياري)...'**
  String get optionalNoteHint;

  /// No description provided for @submitReport.
  ///
  /// In ar, this message translates to:
  /// **'إرسال البلاغ'**
  String get submitReport;

  /// No description provided for @reportSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال البلاغ بنجاح، شكراً لمساهمتك'**
  String get reportSentSuccess;

  /// No description provided for @afterMinutes.
  ///
  /// In ar, this message translates to:
  /// **'بعد {m} دقيقة'**
  String afterMinutes(int m);

  /// No description provided for @distanceKm.
  ///
  /// In ar, this message translates to:
  /// **'{km} كم'**
  String distanceKm(int km);

  /// No description provided for @speedKmh.
  ///
  /// In ar, this message translates to:
  /// **'{kmh} كم/س'**
  String speedKmh(int kmh);

  /// No description provided for @termsFineNoteDynamic.
  ///
  /// In ar, this message translates to:
  /// **'في حالة عدم التفعيل: هتتحسب عليك غرامة بقيمة {fine}، وبتتدفع مع تذكرتك الجاية في الشباك.'**
  String termsFineNoteDynamic(String fine);

  /// No description provided for @finePercentDefault.
  ///
  /// In ar, this message translates to:
  /// **'ثمن التذكرة (1/8 · 12.5%)'**
  String get finePercentDefault;

  /// No description provided for @finePercentCustom.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% من قيمة التذكرة'**
  String finePercentCustom(String percent);

  /// No description provided for @cancellationPenaltiesTitle.
  ///
  /// In ar, this message translates to:
  /// **'غرامات إلغاء / إرجاع التذاكر:'**
  String get cancellationPenaltiesTitle;

  /// No description provided for @cancellationPenaltiesBody.
  ///
  /// In ar, this message translates to:
  /// **'• قبل السفر بـ 48 ساعة: خصم 25% من قيمة التذكرة.\n• قبل السفر بـ 24 ساعة: خصم 50% من قيمة التذكرة.'**
  String get cancellationPenaltiesBody;

  /// No description provided for @cancelReasonUserRequested.
  ///
  /// In ar, this message translates to:
  /// **'تم الإلغاء بناءً على طلبك'**
  String get cancelReasonUserRequested;

  /// No description provided for @cancelReasonAdmin.
  ///
  /// In ar, this message translates to:
  /// **'تم الإلغاء من قِبل الإدارة'**
  String get cancelReasonAdmin;

  /// No description provided for @tripClassEconomy.
  ///
  /// In ar, this message translates to:
  /// **'اقتصادية'**
  String get tripClassEconomy;

  /// No description provided for @tripClassAc.
  ///
  /// In ar, this message translates to:
  /// **'مكيف'**
  String get tripClassAc;

  /// No description provided for @tripClassVip.
  ///
  /// In ar, this message translates to:
  /// **'VIP'**
  String get tripClassVip;

  /// No description provided for @tripClassMixed.
  ///
  /// In ar, this message translates to:
  /// **'متعدد الدرجات'**
  String get tripClassMixed;

  /// No description provided for @tripClassTahyaMisr.
  ///
  /// In ar, this message translates to:
  /// **'تحيا مصر'**
  String get tripClassTahyaMisr;

  /// No description provided for @passengerTypeRegular.
  ///
  /// In ar, this message translates to:
  /// **'عادي'**
  String get passengerTypeRegular;

  /// No description provided for @passengerTypeForeigner.
  ///
  /// In ar, this message translates to:
  /// **'أجنبي'**
  String get passengerTypeForeigner;

  /// No description provided for @relFamilyFriend.
  ///
  /// In ar, this message translates to:
  /// **'أسرة / صديق'**
  String get relFamilyFriend;

  /// No description provided for @relSelf.
  ///
  /// In ar, this message translates to:
  /// **'نفسي'**
  String get relSelf;

  /// No description provided for @relFamily.
  ///
  /// In ar, this message translates to:
  /// **'أسرة'**
  String get relFamily;

  /// No description provided for @relFriend.
  ///
  /// In ar, this message translates to:
  /// **'صديق'**
  String get relFriend;

  /// No description provided for @relOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get relOther;

  /// No description provided for @relParent.
  ///
  /// In ar, this message translates to:
  /// **'أب / أم'**
  String get relParent;

  /// No description provided for @relSibling.
  ///
  /// In ar, this message translates to:
  /// **'أخ / أخت'**
  String get relSibling;

  /// No description provided for @relSpouse.
  ///
  /// In ar, this message translates to:
  /// **'زوج / زوجة'**
  String get relSpouse;

  /// No description provided for @relChild.
  ///
  /// In ar, this message translates to:
  /// **'ابن / ابنة'**
  String get relChild;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @windowSeat.
  ///
  /// In ar, this message translates to:
  /// **'شباك'**
  String get windowSeat;

  /// No description provided for @coachFrontAvailable.
  ///
  /// In ar, this message translates to:
  /// **'مقدمة العربة · {count} متاح'**
  String coachFrontAvailable(int count);

  /// No description provided for @quickBookingInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري تأكيد الحجز السريع...'**
  String get quickBookingInProgress;

  /// No description provided for @ticketTypeStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get ticketTypeStudent;

  /// No description provided for @ticketTypeSenior.
  ///
  /// In ar, this message translates to:
  /// **'كبار السن'**
  String get ticketTypeSenior;

  /// No description provided for @ticketTypeSpecialNeeds.
  ///
  /// In ar, this message translates to:
  /// **'ذوي الهمم'**
  String get ticketTypeSpecialNeeds;

  /// No description provided for @liveReportHeaderTrain.
  ///
  /// In ar, this message translates to:
  /// **'بلاغ تتبع قطار {train}'**
  String liveReportHeaderTrain(String train);

  /// No description provided for @liveReportHeaderTrip.
  ///
  /// In ar, this message translates to:
  /// **'بلاغ تتبع رحلة ({id})'**
  String liveReportHeaderTrip(String id);

  /// No description provided for @liveReportStation.
  ///
  /// In ar, this message translates to:
  /// **'المحطة: {station}'**
  String liveReportStation(String station);

  /// No description provided for @liveReportStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة: {status}'**
  String liveReportStatus(String status);

  /// No description provided for @liveReportNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: {note}'**
  String liveReportNote(String note);

  /// No description provided for @samplePassengerName.
  ///
  /// In ar, this message translates to:
  /// **'إبرام سامي'**
  String get samplePassengerName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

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
