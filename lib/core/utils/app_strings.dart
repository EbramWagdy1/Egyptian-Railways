class AppStrings {
  AppStrings._();

  static const String appName = 'سكة حديد مصر';
  static const String next = 'التالي';
  static const String skip = 'تخطي';
  static const String back = 'رجوع';
  static const String confirm = 'تأكيد';
  static const String cancel = 'إلغاء';
  static const String viewAll = 'عرض الكل';
  static const String search = 'بحث';
  static const String backToHome = 'الرجوع للرئيسية';
  static const String scanAnother = 'مسح تذكرة تانية';

  static const String onboardingTitle1 = 'احجز تذكرتك في دقايق';
  static const String onboardingBody1 =
      'ابحث اختار كرسيك وفعّل تذكرتك من شباك المحطة';

  static const String onboardingTitle2 = 'تابع قطرك لحظة بلحظة';
  static const String onboardingBody2 =
      'اعرف مكانه والمحطة الجاية وموعد وصوله بالظبط';

  static const String onboardingTitle3 = 'تنبيهات توفر وقتك';
  static const String onboardingBody3 =
      'هنبعتلك لو القطر اتأخر أو الرصيف اتغير أو فضي مكان';

  static const String start = 'ابدأ الآن';

  static const String login = 'تسجيل الدخول';
  static const String loginWithBiometric = 'الدخول بالبصمة';
  static const String signup = 'إنشاء حساب';
  static const String signupNow = 'سجّل دلوقتي';
  static const String email = 'البريد الإلكتروني';
  static const String password = 'كلمة السر';
  static const String fullName = 'الاسم بالكامل';
  static const String mobile = 'رقم الموبايل';
  static const String nationalId = 'الرقم القومي';
  static const String agreeTerms = 'أوافق على الشروط والأحكام';

  static const String foreignerAccount = 'حساب للأجانب';
  static const String foreigner = 'أجنبي · Foreigner';
  static const String egyptian = 'مصري';
  static const String fullNamePassport = 'الاسم زي ما في الجواز · Full name';
  static const String nationality = 'الجنسية · Nationality';
  static const String selectNationality = 'اختار الجنسية · Select';
  static const String passportNumber = 'رقم الجواز · Passport number';
  static const String passportNote =
      'هنستخدم رقم الجواز في التذكرة، وهتعرضه عند الركوب.';

  static const String verifyMobile = 'تأكيد رقم الموبايل';
  static const String enterCode = 'أدخل كود التأكيد';
  static const String resendCode = 'إعادة إرسال الكود';
  static const String changeMobile = 'تغيير رقم الموبايل';
  static String codeSentToMobile(String lastDigits) =>
      'بعتنالك كود من 6 أرقام على رقم موبايلك المنتهي بـ $lastDigits';
  static String resendAfter(String time) => 'ممكن تطلب كود جديد بعد $time';

  static const String forgotPassword = 'نسيت كلمة السر؟';
  static const String forgotPasswordHint =
      'اكتب بريدك الإلكتروني وهنبعتلك كود لاستعادة حسابك.';
  static const String sendCode = 'إرسال الكود';
  static const String backToLogin = 'الرجوع لتسجيل الدخول';
  static const String resetPassword = 'استعادة كلمة السر';
  static const String codeSentToEmail =
      'بعتنالك كود من 6 أرقام على بريدك الإلكتروني';
  static const String changeEmail = 'تغيير البريد الإلكتروني';
  static const String newPassword = 'كلمة سر جديدة';
  static const String chooseNewPassword = 'اختار كلمة سر جديدة';
  static const String passwordRules = 'لازم تكون 8 حروف على الأقل وفيها رقم.';
  static const String newPasswordLabel = 'كلمة السر الجديدة';
  static const String confirmPassword = 'تأكيد كلمة السر';
  static const String passwordStrong = 'قوية';
  static const String savePassword = 'حفظ كلمة السر';

  static String greeting(String name) => 'أهلًا يا $name';
  static const String onTime = 'في الميعاد';
  static const String whereTo = 'رايح فين؟';
  static const String from = 'من';
  static const String to = 'إلى';
  static const String oneWay = 'ذهاب';
  static const String bookTicket = 'حجز تذكرة';
  static const String quickBook = 'حجز سريع';
  static const String stations = 'المحطات';
  static const String trackTrain = 'تتبع قطر';
  static const String myTicketsShort = 'تذاكري';
  static const String frequentTrips = 'رحلات بتكررها';
  static String startsIn(String time) => 'يبدأ بعد $time';
  static String nextTrip(String train) => 'رحلتك الجاية · قطار $train';
  static String delayedBy(String minutes) => 'متأخر $minutes د';

  static const String tabHome = 'الرئيسية';
  static const String tabTrips = 'رحلاتي';
  static const String tabTrack = 'تتبع';
  static const String tabAccount = 'حسابي';

  static const String selectStation = 'اختار المحطة';
  static const String searchStation = 'ابحث عن محطة...';
  static const String popularStations = 'محطات بتبحث عنها';
  static const String areaAll = 'الكل';
  static const String areaCairo = 'القاهرة';
  static const String areaUpperEgypt = 'الصعيد';
  static const String areaDelta = 'الدلتا';
  static const String selectDate = 'اختار التاريخ';
  static const String oneWayOnly = 'ذهاب فقط';
  static const String roundTrip = 'ذهاب وعودة';
  static const String confirmDate = 'تأكيد التاريخ';

  static const String chooseSeat = 'اختيار الكرسي';
  static const String selectSeatTitle = 'اختار كرسيك';
  static const String confirmBooking = 'تأكيد الحجز';
  static const String addPassenger = 'إضافة راكب';
  static const String savedPassengers = 'الركاب المحفوظين';
  static String seatsLeft(int n) => 'متبقي $n كرسي';
  static String carAndSeat(String car, String seat) => 'عربة $car · كرسي $seat';
  static String trainNumber(String n) => 'قطر $n';

  static const String activationTitle = 'لازم تفعّل تذكرتك من المحطة';
  static const String departureTime = 'ميعاد القطر';
  static const String activationDeadline = 'آخر ميعاد للتفعيل';
  static const String arriveAtStation = 'الوصول للمحطة';
  static const String activationRule1 =
      'كون موجود في المحطة قبل ميعاد القطر بساعة على الأقل.';
  static const String activationRule2 =
      'فعّل التذكرة من شباك المحطة عن طريق مسح الـ QR.';
  static const String activationRule3 =
      'لو التذكرة ماتفعلتش قبل الميعاد بـ 30 دقيقة، هتتلغي فورًا.';
  static const String activationFineNote =
      'هتتحسب عليك غرامة بقيمة ثمن التذكرة (1/8)، وبتتدفع مع تذكرتك الجاية في الشباك.';
  static const String understoodAndAgree = 'فهمت الشروط وموافق';
  static const String agreeAndContinue = 'أوافق وأكمل الحجز';

  static const String bookingConfirmed = 'تم الحجز بنجاح';
  static String activateBeforeNote(String time) =>
      'فعّل تذكرتك من الشباك قبل $time وإلا هتتلغي';
  static const String beAtStationBefore =
      'كون في المحطة قبل القطر بساعة لتفعيل تذكرتك';
  static String activationDeadlineNote(String time) =>
      'آخر ميعاد للتفعيل $time. لو ماتفعلتش هتتلغي ويتحسب عليك غرامة 1/8 ثمن التذكرة.';
  static const String status = 'الحالة';
  static const String pendingActivation = 'بانتظار التفعيل';
  static const String activated = 'مفعّلة';
  static const String viewTicket = 'عرض التذكرة';
  static const String saveOnPhone = 'حفظ في الموبايل';
  static const String bookingDate = 'تاريخ الحجز';
  static const String ticketStatus = 'حالة التذكرة';
  static const String bookingNumber = 'رقم الحجز';

  static const String cancelTicket = 'إلغاء التذكرة';
  static const String cancelWarning =
      'الإلغاء بيرجّع الكرسي متاح لغيرك، ومينفعش يتراجع عنه.';
  static const String autoCancelledTitle = 'اتلغت تذكرتك تلقائي';
  static String autoCancelledReason(String time) =>
      'ماتفعلتش قبل الميعاد بـ 30 دقيقة ($time)';
  static const String autoCancelled = 'اتلغت تلقائي';
  static const String fineDue = 'غرامة مستحقة';
  static const String fineDueBody =
      'ثمن التذكرة (1/8)، هتتدفع في شباك المحطة مع تذكرتك الجاية.';
  static const String seatReleased = 'الكرسي رجع متاح لغيرك.';
  static const String bookNewTicket = 'احجز تذكرة جديدة';
  static const String fineBanner =
      'عليك غرامة مستحقة (1/8 ثمن تذكرة اتلغت تلقائي)، هتتدفع مع تذكرتك الجاية.';
  static const String due = 'مستحقة';

  static const String myTrips = 'رحلاتي';
  static const String tripsUpcoming = 'قادمة';
  static const String tripsPast = 'منتهية';
  static const String tripsCancelled = 'ملغية';
  static const String completed = 'اكتملت';
  static const String rateYourTrip = 'قيّم رحلتك';
  static String ratedOutOf(int n) => 'تم التقييم · $n من 5';
  static const String bookReturn = 'احجز العودة';
  static const String notBooked = 'لم تُحجز';
  static const String suggestedReturnTrip = 'رحلة العودة المقترحة';
  static const String tripAlerts = 'تنبيهات الرحلة';
  static const String remindBeforeTripHour = 'تذكير قبل الرحلة بساعة';
  static const String notifyWhenSeatAvailable = 'تنبيه لما يفضى مكان';
  static const String searchTripsHint = 'ابحث برقم القطر أو المحطة...';
  static const String noTripsFound = 'مفيش رحلات هنا دلوقتي';

  static const String liveTracking = 'تتبع القطر';
  static String trackTrainNumber(String n) => 'تتبع قطر $n';
  static const String nextStation = 'المحطة الجاية';
  static const String tripProgress = 'تقدم الرحلة';
  static const String remainingDistance = 'المسافة المتبقية';
  static const String expectedArrival = 'الوصول المتوقع';
  static const String currentSpeed = 'السرعة الحالية';
  static const String shareMyTrip = 'أنا في القطر الآن - شارك مكانه';
  static const String tripShareCopied = 'تم نسخ تفاصيل الرحلة للمشاركة';
  static const String notifications = 'الإشعارات';
  static const String ticketActivated = 'تم تفعيل تذكرتك';
  static const String oneHourLeft = 'فاضل ساعة على قطر 971';
  static const String goToStationReminder =
      'روح شباك المحطة لتفعيل تذكرتك قبل 06:35';

  static const String rateTripTitle = 'قيّم رحلتك';
  static String submitRating(int points) => 'إرسال التقييم · +$points نقاط';
  static const String howWasTrip = 'إزاي كانت رحلتك؟';
  static const String whatDidYouLike = 'إيه اللي عجبك؟';
  static const String yourNotes = 'ملاحظاتك (اختياري)';
  static const String notesHint = 'اكتب أي حاجة تحب نعرفها...';
  static const String ratingVeryBad = 'سيئة جدًا';
  static const String ratingAcceptable = 'مقبولة';
  static const String ratingGood = 'كويسة';
  static const String ratingVeryGood = 'كويسة جدًا';
  static const String ratingExcellent = 'ممتازة';
  static const List<String> rateTripTags = [
    'راحة الكراسي',
    'الالتزام بالمواعيد',
    'نظافة العربة',
    'سهولة الحجز',
    'معاملة الموظفين',
    'التكييف',
  ];

  static const String account = 'حسابي';
  static const String loyaltyPoints = 'نقاط الولاء';
  static const String points = 'نقطة';
  static const String redeemPoints = 'استبدل نقاطك';
  static const String earnPoints = 'طرق كسب النقاط';
  static const String redeem = 'استبدل';
  static const String settings = 'الإعدادات';
  static const String language = 'اللغة';
  static const String theme = 'المظهر';
  static const String fontSize = 'حجم الخط';
  static const String security = 'الأمان';
  static const String logout = 'تسجيل الخروج';
  static const String suggestionsComplaints = 'اقتراحات وشكاوى';
  static const String support = 'الدعم';
  static const String liveChat = 'شات مباشر';

  static const String offlineTitle = 'مفيش إنترنت';
  static const String offlineBody =
      'تذاكرك المحفوظة لسه متاحة، وتقدر تحاول تاني لما النت يرجع.';
  static const String retryConnection = 'إعادة المحاولة';
  static const String viewSavedTickets = 'عرض التذاكر المحفوظة';
  static const String serverErrorTitle = 'في مشكلة في السيرفر';
  static const String serverErrorBody =
      'السيرفر مش متاح حاليًا، بنشتغل على حل المشكلة. جرب تحاول تاني بعد شوية.';

  static const String assistant = 'المساعد الذكي';
  static const String online = 'متصل الآن';
  static const String talkToAgent = 'تحدث مع موظف';
  static const String typeYourQuestion = 'اكتب سؤالك...';

  static const String searchStationHint = 'ابحث عن محطة';
  static const String nearestTrain = 'أقرب قطر';
  static const String areaGiza = 'الجيزة';
  static const String areaAlexandria = 'الإسكندرية';
  static const String noStationsFound = 'لا توجد محطات مطابقة';

  static const String scanNationalIdCamera = 'امسح الرقم القومي بالكاميرا';
  static const String orEnterManually = 'أو أدخل البيانات يدويًا';
  static const String passenger = 'الراكب';
  static const String passengerNameHint = 'اسم الراكب';
  static const String nationalIdHint = '14 رقم';
  static const String ticketType = 'نوع التذكرة';
  static const String relationship = 'العلاقة';
  static const String savePassenger = 'حفظ الراكب';
  static const String enterPassengerName = 'من فضلك أدخل اسم الراكب';
  static const String cameraScanSoon =
      'ميزة مسح الرقم القومي بالكاميرا ستتوفر قريبًا';

  static const String yourTicket = 'تذكرتك';
  static const String carAndSeatSlash = 'عربة / كرسي';
  static const String train = 'قطار';
  static const String car = 'عربة';
  static const String seat = 'كرسي';
  static const String platform = 'رصيف';
  static const String share = 'مشاركة';
  static const String edit = 'تعديل';
  static const String ticketSavedToPhone = 'تم حفظ التذكرة في الموبايل';
  static const String ticketDetailsCopied = 'تم نسخ تفاصيل التذكرة';

  static const String confirmCancel = 'تأكيد الإلغاء';
  static const String choosePassenger = 'اختار الراكب';
  static const String addNewPassenger = 'إضافة راكب جديد';
  static const String passengerAdded = 'تم إضافة الراكب وحفظه بنجاح';

  static const String enabled = 'مفعّل';
  static const String disabled = 'غير مفعّل';
  static const String arabicLanguage = 'العربية';
  static const String englishLanguage = 'English';
  static const String themeLight = 'فاتح';
  static const String themeDark = 'داكن';
  static const String fontSizeSmall = 'صغير';
  static const String fontSizeMedium = 'متوسط';
  static const String fontSizeLarge = 'كبير';
  static const String callUs = 'اتصل بنا';
  static const String supportHours = '24/7';
  static const String supportHotline = '19060';
  static const String appVersion = 'إصدار التطبيق';
  static const String general = 'عام';
  static const String changePin = 'تغيير الرقم السري';
  static const String changePassword = 'تغيير كلمة السر';
  static const String alerts = 'التنبيهات';
  static const String delayAndPlatformChange = 'تأخير وتغيير الرصيف';
  static const String remindBeforeTrip = 'تذكير قبل الرحلة';
  static const String stationNews = 'أخبار المحطات';
  static const String aboutApp = 'عن التطبيق';
  static const String version = 'الإصدار';
  static const String termsAndConditions = 'الشروط والأحكام';

  static const String welcomeBack = 'أهلًا بيك';
  static const String loginSubtitle = 'سجّل دخولك لحجز تذكرتك';
  static const String or = 'أو';
  static const String noAccount = 'مفيش حساب؟ ';
  static const String alreadyHaveAccount = 'عندك حساب؟ ';
  static const String loginNow = 'سجّل دخولك';
  static const String emailHint = 'name@email.com';
  static const String passwordDotsHint = '••••••••';
  static const String passwordMinHint = '8 حروف على الأقل';
  static const String mobileHint = '01xxxxxxxxx';
  static const String fullNameHint = 'إبرام سامي';
  static const String asInPassportHint = 'As in passport';
  static const String passportHint = 'A12345678';
  static const String emailBilingual = 'البريد الإلكتروني · Email';
  static const String mobileBilingual = 'رقم الموبايل · Mobile';
  static const String mobileForeignHint = '+44 7xxx xxxxxx';
  static const String verifyEmail = 'تأكيد البريد الإلكتروني';
  static const String forgotPasswordTitle = 'نسيت كلمة السر';
  static const String passwordWeak = 'ضعيفة';
  static const String passwordMedium = 'متوسطة';
  static const String passwordChangedSuccess = 'تم تغيير كلمة السر بنجاح';
  static const String codeResentSuccess =
      'تم إعادة إرسال الكود إلى بريدك الإلكتروني';
  static const String invalidEmail = 'أدخل بريدًا إلكترونيًا صحيحًا';
  static const String invalidPassword =
      'كلمة السر يجب أن تكون 8 حروف على الأقل وتحتوي على رقم';
  static const String passwordsDoNotMatch = 'كلمة السر غير متطابقة';
  static const String enterRequiredField = 'هذا الحقل مطلوب';
  static const String invalidNationalId =
      'الرقم القومي يجب أن يتكون من 14 رقمًا';
  static const String invalidMobile = 'أدخل رقم موبايل مصري صحيح';
  static const String selectNationalityError = 'من فضلك اختار الجنسية';
  static const String emailConfirmedSuccess =
      'تم تأكيد البريد الإلكتروني بنجاح، سجّل دخولك الآن';
  static const String passwordBilingual = 'كلمة السر · Password';
  static const String logoutSuccess = 'تم تسجيل الخروج بنجاح';
  static const String unexpectedError = 'حدث خطأ غير متوقع، حاول مرة أخرى';
  static const String connectionTimeoutError =
      'انتهت مهلة الاتصال، تأكد من الإنترنت وحاول تاني';
  static const String noConnectionError =
      'تعذر الاتصال بالسيرفر، تأكد من الإنترنت';
  static const String confirmPasswordBilingual =
      'تأكيد كلمة السر · Confirm password';
  static const String selectCountryCode = 'اختار كود الدولة · Country code';
  static const String egyptianMobileHint = '10xxxxxxxx';
  static const String foreignMobileHint = '7xxxxxxxxx';
  static const String editProfile = 'تعديل البيانات';
  static const String saveChanges = 'حفظ التعديلات';
  static const String profileUpdatedSuccess = 'تم تحديث بيانات الحساب بنجاح';

  static const String complaintsSubtitle =
      'شاركنا اقتراحك أو شكواك وسنتابع معك في أقرب وقت';
  static const String complaintTypeLabel = 'النوع';
  static const String complaintMessageLabel = 'التفاصيل';
  static const String complaintMessageHint =
      'اكتب تفاصيل الاقتراح أو الشكوى هنا...';
  static const String complaintMessageMinError = 'يرجى كتابة حرفين على الأقل';
  static const String sendComplaint = 'إرسال';
  static const String complaintSubmittedSuccess =
      'تم إرسال رسالتك بنجاح، شكرًا لتواصلك معنا';
  static const String previousComplaintsTitle = 'الشكاوى والاقتراحات السابقة';
  static const String noComplaintsYet = 'لم ترسل أي اقتراحات أو شكاوى بعد';
  static const String supportResponseLabel = 'رد خدمة العملاء';
  static const String complaintTypeSuggestion = 'اقتراح';
  static const String complaintTypeComplaint = 'شكوى';
  static const String complaintStatusOpen = 'قيد المراجعة';
  static const String complaintStatusInProgress = 'جاري المعالجة';
  static const String complaintStatusResolved = 'تم الحل';
  static const String complaintStatusRejected = 'مرفوضة';

  static const String stationDeparturesTitle = 'مواعيد القطارات';
  static const String nextDeparturesTab = 'الأقرب الآن';
  static const String todayDeparturesTab = 'اليوم';
  static const String tomorrowDeparturesTab = 'غدًا';
  static const String pickDateTab = 'تاريخ آخر';
  static const String noDeparturesFound = 'لا توجد رحلات مجدولة في هذا الوقت';
  static const String serviceAvailable = 'خدمة متاحة';
  static const String nearestTrainTomorrow = 'أقرب قطر (غدًا)';
  static const String noNearbyTrain = 'لا يوجد قطر قريب';
  static String destinationTo(String destination) => 'إلى $destination';

  static const String outboundStepBanner = 'الخطوة 1 من 2 · اختر قطار الذهاب';
  static const String returnStepBanner = 'الخطوة 2 من 2 · اختر قطار العودة';
  static const String outboundBookedSelectReturn =
      'تم حجز تذكرة الذهاب بنجاح، اختر الآن قطار العودة';
  static const String outboundTicketLabel = 'تذكرة الذهاب';
  static const String returnTicketLabel = 'تذكرة العودة';
  static const String saveTicketsOnPhone = 'حفظ التذاكر في الموبايل';
  static const String ticketsSavedToPhone = 'تم حفظ التذاكر في الموبايل';
  static const String savedTicketsTitle = 'التذاكر المحفوظة';
  static const String noSavedTicketsYet = 'لم تحفظ أي تذاكر على الموبايل بعد';
  static const String ticketRemovedFromSaved = 'تم حذف التذكرة من المحفوظات';
  static const String ticketCancelledTitle = 'تم إلغاء التذكرة';
  static const String ticketCancelledSuccess = 'تم إلغاء تذكرتك بنجاح';
  static const String shareLinkCopied = 'تم نسخ رابط مشاركة التذكرة';
  static const String ratingSubmittedSuccess = 'تم إرسال تقييمك بنجاح، شكرًا لك';
  static const String cannotCancelTicket = 'لا يمكن إلغاء هذه التذكرة حاليًا';
  static String outstandingFineMessage(String amount) =>
      'عليك غرامة مستحقة بقيمة $amount جنيه، هتتدفع مع تذكرتك الجاية في الشباك.';
}
