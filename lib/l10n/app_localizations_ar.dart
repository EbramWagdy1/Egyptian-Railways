// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سكة حديد مصر';

  @override
  String get next => 'التالي';

  @override
  String get skip => 'تخطي';

  @override
  String get back => 'رجوع';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get search => 'بحث';

  @override
  String get backToHome => 'الرجوع للرئيسية';

  @override
  String get scanAnother => 'مسح تذكرة تانية';

  @override
  String get onboardingTitle1 => 'احجز تذكرتك في دقايق';

  @override
  String get onboardingBody1 => 'ابحث اختار كرسيك وفعّل تذكرتك من شباك المحطة';

  @override
  String get onboardingTitle2 => 'تابع قطرك لحظة بلحظة';

  @override
  String get onboardingBody2 => 'اعرف مكانه والمحطة الجاية وموعد وصوله بالظبط';

  @override
  String get onboardingTitle3 => 'تنبيهات توفر وقتك';

  @override
  String get onboardingBody3 =>
      'هنبعتلك لو القطر اتأخر أو الرصيف اتغير أو فضي مكان';

  @override
  String get start => 'ابدأ الآن';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginWithBiometric => 'الدخول بالبصمة';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get signupNow => 'سجّل دلوقتي';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة السر';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get mobile => 'رقم الموبايل';

  @override
  String get nationalId => 'الرقم القومي';

  @override
  String get agreeTerms => 'أوافق على الشروط والأحكام';

  @override
  String get foreignerAccount => 'حساب للأجانب';

  @override
  String get foreigner => 'أجنبي · Foreigner';

  @override
  String get egyptian => 'مصري';

  @override
  String get fullNamePassport => 'الاسم زي ما في الجواز · Full name';

  @override
  String get nationality => 'الجنسية · Nationality';

  @override
  String get selectNationality => 'اختار الجنسية · Select';

  @override
  String get passportNumber => 'رقم الجواز · Passport number';

  @override
  String get passportNote =>
      'هنستخدم رقم الجواز في التذكرة، وهتعرضه عند الركوب.';

  @override
  String get verifyMobile => 'تأكيد رقم الموبايل';

  @override
  String get enterCode => 'أدخل كود التأكيد';

  @override
  String get resendCode => 'إعادة إرسال الكود';

  @override
  String get changeMobile => 'تغيير رقم الموبايل';

  @override
  String codeSentToMobile(String lastDigits) {
    return 'بعتنالك كود من 6 أرقام على رقم موبايلك المنتهي بـ $lastDigits';
  }

  @override
  String resendAfter(String time) {
    return 'ممكن تطلب كود جديد بعد $time';
  }

  @override
  String get forgotPassword => 'نسيت كلمة السر؟';

  @override
  String get forgotPasswordHint =>
      'اكتب بريدك الإلكتروني وهنبعتلك كود لاستعادة حسابك.';

  @override
  String get sendCode => 'إرسال الكود';

  @override
  String get backToLogin => 'الرجوع لتسجيل الدخول';

  @override
  String get resetPassword => 'استعادة كلمة السر';

  @override
  String get codeSentToEmail => 'بعتنالك كود من 6 أرقام على بريدك الإلكتروني';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get newPassword => 'كلمة سر جديدة';

  @override
  String get chooseNewPassword => 'اختار كلمة سر جديدة';

  @override
  String get passwordRules => 'لازم تكون 8 حروف على الأقل وفيها رقم.';

  @override
  String get newPasswordLabel => 'كلمة السر الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة السر';

  @override
  String get passwordStrong => 'قوية';

  @override
  String get savePassword => 'حفظ كلمة السر';

  @override
  String greeting(String name) {
    return 'أهلًا يا $name';
  }

  @override
  String get onTime => 'في الميعاد';

  @override
  String get whereTo => 'رايح فين؟';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get oneWay => 'ذهاب';

  @override
  String get bookTicket => 'حجز تذكرة';

  @override
  String get quickBook => 'حجز سريع';

  @override
  String get stations => 'المحطات';

  @override
  String get trackTrain => 'تتبع قطر';

  @override
  String get myTicketsShort => 'تذاكري';

  @override
  String get frequentTrips => 'رحلات بتكررها';

  @override
  String startsIn(String time) {
    return 'يبدأ بعد $time';
  }

  @override
  String nextTrip(String train) {
    return 'رحلتك الجاية · قطار $train';
  }

  @override
  String delayedBy(String minutes) {
    return 'متأخر $minutes د';
  }

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabTrips => 'رحلاتي';

  @override
  String get tabTrack => 'تتبع';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get selectStation => 'اختار المحطة';

  @override
  String get searchStation => 'ابحث عن محطة...';

  @override
  String get popularStations => 'محطات بتبحث عنها';

  @override
  String get areaAll => 'الكل';

  @override
  String get areaCairo => 'القاهرة';

  @override
  String get areaUpperEgypt => 'الصعيد';

  @override
  String get areaDelta => 'الدلتا';

  @override
  String get selectDate => 'اختار التاريخ';

  @override
  String get oneWayOnly => 'ذهاب فقط';

  @override
  String get roundTrip => 'ذهاب وعودة';

  @override
  String get confirmDate => 'تأكيد التاريخ';

  @override
  String get chooseSeat => 'اختيار الكرسي';

  @override
  String get selectSeatTitle => 'اختار كرسيك';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get addPassenger => 'إضافة راكب';

  @override
  String get savedPassengers => 'الركاب المحفوظين';

  @override
  String seatsLeft(int n) {
    return 'متبقي $n كرسي';
  }

  @override
  String carAndSeat(String car, String seat) {
    return 'عربة $car · كرسي $seat';
  }

  @override
  String trainNumber(String n) {
    return 'قطر $n';
  }

  @override
  String get activationTitle => 'لازم تفعّل تذكرتك من المحطة';

  @override
  String get departureTime => 'ميعاد القطر';

  @override
  String get activationDeadline => 'آخر ميعاد للتفعيل';

  @override
  String get arriveAtStation => 'الوصول للمحطة';

  @override
  String get activationRule1 =>
      'كون موجود في المحطة قبل ميعاد القطر بساعة على الأقل.';

  @override
  String get activationRule2 =>
      'فعّل التذكرة من شباك المحطة عن طريق مسح الـ QR.';

  @override
  String get activationRule3 =>
      'لو التذكرة ماتفعلتش قبل الميعاد بـ 30 دقيقة، هتتلغي فورًا.';

  @override
  String get activationFineNote =>
      'هتتحسب عليك غرامة بقيمة ثمن التذكرة (1/8)، وبتتدفع مع تذكرتك الجاية في الشباك.';

  @override
  String get understoodAndAgree => 'فهمت الشروط وموافق';

  @override
  String get agreeAndContinue => 'أوافق وأكمل الحجز';

  @override
  String get bookingConfirmed => 'تم الحجز بنجاح';

  @override
  String activateBeforeNote(String time) {
    return 'فعّل تذكرتك من الشباك قبل $time وإلا هتتلغي';
  }

  @override
  String get beAtStationBefore => 'كون في المحطة قبل القطر بساعة لتفعيل تذكرتك';

  @override
  String activationDeadlineNote(String time) {
    return 'آخر ميعاد للتفعيل $time. لو ماتفعلتش هتتلغي ويتحسب عليك غرامة 1/8 ثمن التذكرة.';
  }

  @override
  String get status => 'الحالة';

  @override
  String get pendingActivation => 'بانتظار التفعيل';

  @override
  String get activated => 'مفعّلة';

  @override
  String get viewTicket => 'عرض التذكرة';

  @override
  String get saveOnPhone => 'حفظ في الموبايل';

  @override
  String get bookingDate => 'تاريخ الحجز';

  @override
  String get ticketStatus => 'حالة التذكرة';

  @override
  String get bookingNumber => 'رقم الحجز';

  @override
  String get cancelTicket => 'إلغاء التذكرة';

  @override
  String get cancelWarning =>
      'الإلغاء بيرجّع الكرسي متاح لغيرك، ومينفعش يتراجع عنه.';

  @override
  String get autoCancelledTitle => 'اتلغت تذكرتك تلقائي';

  @override
  String autoCancelledReason(String time) {
    return 'ماتفعلتش قبل الميعاد بـ 30 دقيقة ($time)';
  }

  @override
  String get autoCancelled => 'اتلغت تلقائي';

  @override
  String get fineDue => 'غرامة مستحقة';

  @override
  String get fineDueBody =>
      'ثمن التذكرة (1/8)، هتتدفع في شباك المحطة مع تذكرتك الجاية.';

  @override
  String get seatReleased => 'الكرسي رجع متاح لغيرك.';

  @override
  String get bookNewTicket => 'احجز تذكرة جديدة';

  @override
  String get fineBanner =>
      'عليك غرامة مستحقة (1/8 ثمن تذكرة اتلغت تلقائي)، هتتدفع مع تذكرتك الجاية.';

  @override
  String get due => 'مستحقة';

  @override
  String get myTrips => 'رحلاتي';

  @override
  String get tripsUpcoming => 'قادمة';

  @override
  String get tripsPast => 'منتهية';

  @override
  String get tripsCancelled => 'ملغية';

  @override
  String get completed => 'اكتملت';

  @override
  String get rateYourTrip => 'قيّم رحلتك';

  @override
  String ratedOutOf(int n) {
    return 'تم التقييم · $n من 5';
  }

  @override
  String get bookReturn => 'احجز العودة';

  @override
  String get notBooked => 'لم تُحجز';

  @override
  String get suggestedReturnTrip => 'رحلة العودة المقترحة';

  @override
  String get searchTripsHint => 'ابحث برقم القطر أو المحطة...';

  @override
  String get noTripsFound => 'مفيش رحلات هنا دلوقتي';

  @override
  String get liveTracking => 'تتبع القطر';

  @override
  String trackTrainNumber(String n) {
    return 'تتبع قطر $n';
  }

  @override
  String get nextStation => 'المحطة الجاية';

  @override
  String get tripProgress => 'تقدم الرحلة';

  @override
  String get remainingDistance => 'المسافة المتبقية';

  @override
  String get expectedArrival => 'الوصول المتوقع';

  @override
  String get currentSpeed => 'السرعة الحالية';

  @override
  String get shareMyTrip => 'أنا في القطر الآن - شارك مكانه';

  @override
  String get tripShareCopied => 'تم نسخ تفاصيل الرحلة للمشاركة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get rateTripTitle => 'قيّم رحلتك';

  @override
  String submitRating(int points) {
    return 'إرسال التقييم · +$points نقاط';
  }

  @override
  String get howWasTrip => 'إزاي كانت رحلتك؟';

  @override
  String get whatDidYouLike => 'إيه اللي عجبك؟';

  @override
  String get yourNotes => 'ملاحظاتك (اختياري)';

  @override
  String get notesHint => 'اكتب أي حاجة تحب نعرفها...';

  @override
  String get ratingVeryBad => 'سيئة جدًا';

  @override
  String get ratingAcceptable => 'مقبولة';

  @override
  String get ratingGood => 'كويسة';

  @override
  String get ratingVeryGood => 'كويسة جدًا';

  @override
  String get ratingExcellent => 'ممتازة';

  @override
  String get tagComfortableSeats => 'راحة الكراسي';

  @override
  String get tagOnTime => 'الالتزام بالمواعيد';

  @override
  String get tagCarriageCleanliness => 'نظافة العربة';

  @override
  String get tagEasyBooking => 'سهولة الحجز';

  @override
  String get tagStaffBehaviour => 'معاملة الموظفين';

  @override
  String get tagAirConditioning => 'التكييف';

  @override
  String get account => 'حسابي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get security => 'الأمان';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get suggestionsComplaints => 'اقتراحات وشكاوى';

  @override
  String get support => 'الدعم';

  @override
  String get offlineTitle => 'مفيش إنترنت';

  @override
  String get offlineBody =>
      'تذاكرك المحفوظة لسه متاحة، وتقدر تحاول تاني لما النت يرجع.';

  @override
  String get retryConnection => 'إعادة المحاولة';

  @override
  String get viewSavedTickets => 'عرض التذاكر المحفوظة';

  @override
  String get serverErrorTitle => 'في مشكلة في السيرفر';

  @override
  String get serverErrorBody =>
      'السيرفر مش متاح حاليًا، بنشتغل على حل المشكلة. جرب تحاول تاني بعد شوية.';

  @override
  String get searchStationHint => 'ابحث عن محطة';

  @override
  String get nearestTrain => 'أقرب قطر';

  @override
  String get areaGiza => 'الجيزة';

  @override
  String get areaAlexandria => 'الإسكندرية';

  @override
  String get noStationsFound => 'لا توجد محطات مطابقة';

  @override
  String get passenger => 'الراكب';

  @override
  String get passengerNameHint => 'اسم الراكب';

  @override
  String get nationalIdHint => '14 رقم';

  @override
  String get relationship => 'العلاقة';

  @override
  String get savePassenger => 'حفظ الراكب';

  @override
  String get enterPassengerName => 'من فضلك أدخل اسم الراكب';

  @override
  String get yourTicket => 'تذكرتك';

  @override
  String get carAndSeatSlash => 'عربة / كرسي';

  @override
  String get train => 'قطار';

  @override
  String get car => 'عربة';

  @override
  String get seat => 'كرسي';

  @override
  String get platform => 'رصيف';

  @override
  String get share => 'مشاركة';

  @override
  String get edit => 'تعديل';

  @override
  String get ticketSavedToPhone => 'تم حفظ التذكرة في الموبايل';

  @override
  String get ticketDetailsCopied => 'تم نسخ تفاصيل التذكرة';

  @override
  String get confirmCancel => 'تأكيد الإلغاء';

  @override
  String get choosePassenger => 'اختار الراكب';

  @override
  String get addNewPassenger => 'إضافة راكب جديد';

  @override
  String get passengerAdded => 'تم إضافة الراكب وحفظه بنجاح';

  @override
  String get callUs => 'اتصل بنا';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get general => 'عام';

  @override
  String get changePassword => 'تغيير كلمة السر';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get welcomeBack => 'أهلًا بيك';

  @override
  String get loginSubtitle => 'سجّل دخولك لحجز تذكرتك';

  @override
  String get or => 'أو';

  @override
  String get noAccount => 'مفيش حساب؟ ';

  @override
  String get alreadyHaveAccount => 'عندك حساب؟ ';

  @override
  String get loginNow => 'سجّل دخولك';

  @override
  String get fullNameHint => 'إبرام سامي';

  @override
  String get verifyEmail => 'تأكيد البريد الإلكتروني';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة السر';

  @override
  String get passwordWeak => 'ضعيفة';

  @override
  String get passwordMedium => 'متوسطة';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة السر بنجاح';

  @override
  String get codeResentSuccess => 'تم إعادة إرسال الكود إلى بريدك الإلكتروني';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get invalidPassword =>
      'كلمة السر يجب أن تكون 8 حروف على الأقل وتحتوي على رقم';

  @override
  String get passwordsDoNotMatch => 'كلمة السر غير متطابقة';

  @override
  String get enterRequiredField => 'هذا الحقل مطلوب';

  @override
  String get invalidNationalId => 'الرقم القومي يجب أن يتكون من 14 رقمًا';

  @override
  String get invalidMobile => 'أدخل رقم موبايل مصري صحيح';

  @override
  String get selectNationalityError => 'من فضلك اختار الجنسية';

  @override
  String get emailConfirmedSuccess =>
      'تم تأكيد البريد الإلكتروني بنجاح، سجّل دخولك الآن';

  @override
  String get passwordBilingual => 'كلمة السر · Password';

  @override
  String get logoutSuccess => 'تم تسجيل الخروج بنجاح';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع، حاول مرة أخرى';

  @override
  String get connectionTimeoutError =>
      'انتهت مهلة الاتصال، تأكد من الإنترنت وحاول تاني';

  @override
  String get noConnectionError => 'تعذر الاتصال بالسيرفر، تأكد من الإنترنت';

  @override
  String get confirmPasswordBilingual => 'تأكيد كلمة السر · Confirm password';

  @override
  String get selectCountryCode => 'اختار كود الدولة · Country code';

  @override
  String get passwordMinHint => '8 حروف على الأقل';

  @override
  String get editProfile => 'تعديل البيانات';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get profileUpdatedSuccess => 'تم تحديث بيانات الحساب بنجاح';

  @override
  String get complaintsSubtitle =>
      'شاركنا اقتراحك أو شكواك وسنتابع معك في أقرب وقت';

  @override
  String get complaintTypeLabel => 'النوع';

  @override
  String get complaintMessageLabel => 'التفاصيل';

  @override
  String get complaintMessageHint => 'اكتب تفاصيل الاقتراح أو الشكوى هنا...';

  @override
  String get complaintMessageMinError => 'يرجى كتابة حرفين على الأقل';

  @override
  String get sendComplaint => 'إرسال';

  @override
  String get complaintSubmittedSuccess =>
      'تم إرسال رسالتك بنجاح، شكرًا لتواصلك معنا';

  @override
  String get previousComplaintsTitle => 'الشكاوى والاقتراحات السابقة';

  @override
  String get noComplaintsYet => 'لم ترسل أي اقتراحات أو شكاوى بعد';

  @override
  String get supportResponseLabel => 'رد خدمة العملاء';

  @override
  String get complaintTypeSuggestion => 'اقتراح';

  @override
  String get complaintTypeComplaint => 'شكوى';

  @override
  String get complaintStatusOpen => 'قيد المراجعة';

  @override
  String get complaintStatusInProgress => 'جاري المعالجة';

  @override
  String get complaintStatusResolved => 'تم الحل';

  @override
  String get complaintStatusRejected => 'مرفوضة';

  @override
  String get stationDeparturesTitle => 'مواعيد القطارات';

  @override
  String get nextDeparturesTab => 'الأقرب الآن';

  @override
  String get todayDeparturesTab => 'اليوم';

  @override
  String get tomorrowDeparturesTab => 'غدًا';

  @override
  String get pickDateTab => 'تاريخ آخر';

  @override
  String get noDeparturesFound => 'لا توجد رحلات مجدولة في هذا الوقت';

  @override
  String get serviceAvailable => 'خدمة متاحة';

  @override
  String get nearestTrainTomorrow => 'أقرب قطر (غدًا)';

  @override
  String get noNearbyTrain => 'لا يوجد قطر قريب';

  @override
  String destinationTo(String destination) {
    return 'إلى $destination';
  }

  @override
  String get outboundStepBanner => 'الخطوة 1 من 2 · اختر قطار الذهاب';

  @override
  String get returnStepBanner => 'الخطوة 2 من 2 · اختر قطار العودة';

  @override
  String get outboundBookedSelectReturn =>
      'تم حجز تذكرة الذهاب بنجاح، اختر الآن قطار العودة';

  @override
  String get outboundTicketLabel => 'تذكرة الذهاب';

  @override
  String get returnTicketLabel => 'تذكرة العودة';

  @override
  String get saveTicketsOnPhone => 'حفظ التذاكر في الموبايل';

  @override
  String get ticketsSavedToPhone => 'تم حفظ التذاكر في الموبايل';

  @override
  String get savedTicketsTitle => 'التذاكر المحفوظة';

  @override
  String get noSavedTicketsYet => 'لم تحفظ أي تذاكر على الموبايل بعد';

  @override
  String get ticketRemovedFromSaved => 'تم حذف التذكرة من المحفوظات';

  @override
  String get ticketCancelledTitle => 'تم إلغاء التذكرة';

  @override
  String get ticketCancelledSuccess => 'تم إلغاء تذكرتك بنجاح';

  @override
  String get shareLinkCopied => 'تم نسخ رابط مشاركة التذكرة';

  @override
  String get ratingSubmittedSuccess => 'تم إرسال تقييمك بنجاح، شكرًا لك';

  @override
  String get cannotCancelTicket => 'لا يمكن إلغاء هذه التذكرة حاليًا';

  @override
  String outstandingFineMessage(String amount) {
    return 'عليك غرامة مستحقة بقيمة $amount جنيه، هتتدفع مع تذكرتك الجاية في الشباك.';
  }

  @override
  String get pleaseSelectDepartureDate => 'من فضلك اختر تاريخ الرحلة أولاً';

  @override
  String get pleaseSelectReturnDate => 'من فضلك اختر تاريخ العودة أولاً';

  @override
  String get chooseReturnLabel => 'اختار العودة';

  @override
  String get outboundPrefix => 'ذهاب';

  @override
  String get returnPrefix => 'عودة';

  @override
  String get chooseDeparturePrompt => 'اختار تاريخ الذهاب';

  @override
  String get chooseReturnPrompt => 'اختار تاريخ العودة';

  @override
  String get noTrainsAvailableToday => 'لا توجد قطارات متاحة في هذا اليوم';

  @override
  String get noCarriagesAvailable => 'لا توجد عربات متاحة لهذا القطار';

  @override
  String get noSeatsAvailableInTrain => 'لا توجد مقاعد متاحة في هذا القطار';

  @override
  String get bookingInProgress => 'جاري تأكيد الحجز...';

  @override
  String get selectSeatAction => 'اختيار الكرسي';

  @override
  String get notifySeatAvailable => 'نبهني لو فضي مكان';

  @override
  String get alertEnabledCheck => 'تم تفعيل التنبيه ✓';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterFastest => 'الأسرع';

  @override
  String get filterFirstClass => 'أولى';

  @override
  String get filterAc => 'مكيف';

  @override
  String get trainDelayed => 'متأخر';

  @override
  String get trainFull => 'مكتمل';

  @override
  String get trainInProgress => 'في الطريق';

  @override
  String get bookingConfirmedStatus => 'مؤكد';

  @override
  String get seatLegendAvailable => 'متاح';

  @override
  String get seatLegendSelected => 'مختارك';

  @override
  String get seatLegendBooked => 'محجوز';

  @override
  String coachNumber(int n) {
    return 'عربة $n';
  }

  @override
  String get departed => 'انطلق';

  @override
  String get leftStation => 'غادر';

  @override
  String platformNumber(String n) {
    return 'رصيف $n';
  }

  @override
  String get emptyTrackingTitle => 'مفيش قطارات محجوزة للتتبع حالياً';

  @override
  String get emptyTrackingBody =>
      'لما تحجز رحلة، تقدر تتابع القطر لحظة بلحظة وتبدل بين رحلاتك من هنا.';

  @override
  String get bookYourTripNow => 'احجز رحلتك دلوقتي';

  @override
  String get refresh => 'تحديث';

  @override
  String get shareTrainLocationTitle => 'شارك مكان القطار';

  @override
  String get howToShare => 'تحب تشارك إزاي؟';

  @override
  String get manualReportTitle => 'تبليغ يدوي';

  @override
  String get manualReportSubtitle => 'اختار المحطة وحالة القطر الحالية';

  @override
  String get copyTripDetails => 'نسخ تفاصيل الرحلة للمشاركة';

  @override
  String get manualReportSheetTitle => 'تبليغ يدوي عن حالة القطر';

  @override
  String get manualReportSheetSubtitle =>
      'اختر المحطة الحالية أو الأقرب وحالة القطر';

  @override
  String get currentOrNearestStation => 'المحطة الحالية / الأقرب';

  @override
  String get trainConditionLabel => 'حالة القطر';

  @override
  String get trainStopped => 'متوقف';

  @override
  String get approxDelayDuration => 'مدة التأخير التقريبية';

  @override
  String minutesCount(int m) {
    return '$m دقيقة';
  }

  @override
  String get optionalNoteHint => 'ملاحظة إضافية (اختياري)...';

  @override
  String get submitReport => 'إرسال البلاغ';

  @override
  String get reportSentSuccess => 'تم إرسال البلاغ بنجاح، شكراً لمساهمتك';

  @override
  String afterMinutes(int m) {
    return 'بعد $m دقيقة';
  }

  @override
  String distanceKm(int km) {
    return '$km كم';
  }

  @override
  String speedKmh(int kmh) {
    return '$kmh كم/س';
  }

  @override
  String termsFineNoteDynamic(String fine) {
    return 'في حالة عدم التفعيل: هتتحسب عليك غرامة بقيمة $fine، وبتتدفع مع تذكرتك الجاية في الشباك.';
  }

  @override
  String get finePercentDefault => 'ثمن التذكرة (1/8 · 12.5%)';

  @override
  String finePercentCustom(String percent) {
    return '$percent% من قيمة التذكرة';
  }

  @override
  String get cancellationPenaltiesTitle => 'غرامات إلغاء / إرجاع التذاكر:';

  @override
  String get cancellationPenaltiesBody =>
      '• قبل السفر بـ 48 ساعة: خصم 25% من قيمة التذكرة.\n• قبل السفر بـ 24 ساعة: خصم 50% من قيمة التذكرة.';

  @override
  String get cancelReasonUserRequested => 'تم الإلغاء بناءً على طلبك';

  @override
  String get cancelReasonAdmin => 'تم الإلغاء من قِبل الإدارة';

  @override
  String get tripClassEconomy => 'اقتصادية';

  @override
  String get tripClassAc => 'مكيف';

  @override
  String get tripClassVip => 'VIP';

  @override
  String get tripClassMixed => 'متعدد الدرجات';

  @override
  String get tripClassTahyaMisr => 'تحيا مصر';

  @override
  String get passengerTypeRegular => 'عادي';

  @override
  String get passengerTypeForeigner => 'أجنبي';

  @override
  String get relFamilyFriend => 'أسرة / صديق';

  @override
  String get relSelf => 'نفسي';

  @override
  String get relFamily => 'أسرة';

  @override
  String get relFriend => 'صديق';

  @override
  String get relOther => 'أخرى';

  @override
  String get relParent => 'أب / أم';

  @override
  String get relSibling => 'أخ / أخت';

  @override
  String get relSpouse => 'زوج / زوجة';

  @override
  String get relChild => 'ابن / ابنة';

  @override
  String get date => 'التاريخ';

  @override
  String get windowSeat => 'شباك';

  @override
  String coachFrontAvailable(int count) {
    return 'مقدمة العربة · $count متاح';
  }

  @override
  String get quickBookingInProgress => 'جاري تأكيد الحجز السريع...';

  @override
  String get ticketTypeStudent => 'طالب';

  @override
  String get ticketTypeSenior => 'كبار السن';

  @override
  String get ticketTypeSpecialNeeds => 'ذوي الهمم';

  @override
  String liveReportHeaderTrain(String train) {
    return 'بلاغ تتبع قطار $train';
  }

  @override
  String liveReportHeaderTrip(String id) {
    return 'بلاغ تتبع رحلة ($id)';
  }

  @override
  String liveReportStation(String station) {
    return 'المحطة: $station';
  }

  @override
  String liveReportStatus(String status) {
    return 'الحالة: $status';
  }

  @override
  String liveReportNote(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String get samplePassengerName => 'إبرام سامي';
}
