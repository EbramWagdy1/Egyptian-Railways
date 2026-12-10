import 'package:egyptianrailways/core/localization/app_l10n.dart';

class AppStrings {
  AppStrings._();

  static String get appName => AppL10n.current.appName;
  static String get next => AppL10n.current.next;
  static String get skip => AppL10n.current.skip;
  static String get back => AppL10n.current.back;
  static String get confirm => AppL10n.current.confirm;
  static String get cancel => AppL10n.current.cancel;
  static String get viewAll => AppL10n.current.viewAll;
  static String get search => AppL10n.current.search;
  static String get backToHome => AppL10n.current.backToHome;
  static String get scanAnother => AppL10n.current.scanAnother;

  static String get onboardingTitle1 => AppL10n.current.onboardingTitle1;
  static String get onboardingBody1 => AppL10n.current.onboardingBody1;
  static String get onboardingTitle2 => AppL10n.current.onboardingTitle2;
  static String get onboardingBody2 => AppL10n.current.onboardingBody2;
  static String get onboardingTitle3 => AppL10n.current.onboardingTitle3;
  static String get onboardingBody3 => AppL10n.current.onboardingBody3;
  static String get start => AppL10n.current.start;

  static String get login => AppL10n.current.login;
  static String get loginWithBiometric => AppL10n.current.loginWithBiometric;
  static String get signup => AppL10n.current.signup;
  static String get signupNow => AppL10n.current.signupNow;
  static String get email => AppL10n.current.email;
  static String get password => AppL10n.current.password;
  static String get fullName => AppL10n.current.fullName;
  static String get mobile => AppL10n.current.mobile;
  static String get nationalId => AppL10n.current.nationalId;
  static String get agreeTerms => AppL10n.current.agreeTerms;

  static String get foreignerAccount => AppL10n.current.foreignerAccount;
  static String get foreigner => AppL10n.current.foreigner;
  static String get egyptian => AppL10n.current.egyptian;
  static String get fullNamePassport => AppL10n.current.fullNamePassport;
  static String get nationality => AppL10n.current.nationality;
  static String get selectNationality => AppL10n.current.selectNationality;
  static String get passportNumber => AppL10n.current.passportNumber;
  static String get passportNote => AppL10n.current.passportNote;

  static String get verifyMobile => AppL10n.current.verifyMobile;
  static String get enterCode => AppL10n.current.enterCode;
  static String get resendCode => AppL10n.current.resendCode;
  static String get changeMobile => AppL10n.current.changeMobile;
  static String codeSentToMobile(String lastDigits) =>
      AppL10n.current.codeSentToMobile(lastDigits);
  static String resendAfter(String time) => AppL10n.current.resendAfter(time);

  static String get forgotPassword => AppL10n.current.forgotPassword;
  static String get forgotPasswordHint => AppL10n.current.forgotPasswordHint;
  static String get sendCode => AppL10n.current.sendCode;
  static String get backToLogin => AppL10n.current.backToLogin;
  static String get resetPassword => AppL10n.current.resetPassword;
  static String get codeSentToEmail => AppL10n.current.codeSentToEmail;
  static String get changeEmail => AppL10n.current.changeEmail;
  static String get newPassword => AppL10n.current.newPassword;
  static String get chooseNewPassword => AppL10n.current.chooseNewPassword;
  static String get passwordRules => AppL10n.current.passwordRules;
  static String get newPasswordLabel => AppL10n.current.newPasswordLabel;
  static String get confirmPassword => AppL10n.current.confirmPassword;
  static String get passwordStrong => AppL10n.current.passwordStrong;
  static String get savePassword => AppL10n.current.savePassword;

  static String greeting(String name) => AppL10n.current.greeting(name);
  static String get onTime => AppL10n.current.onTime;
  static String get whereTo => AppL10n.current.whereTo;
  static String get from => AppL10n.current.from;
  static String get to => AppL10n.current.to;
  static String get oneWay => AppL10n.current.oneWay;
  static String get bookTicket => AppL10n.current.bookTicket;
  static String get quickBook => AppL10n.current.quickBook;
  static String get stations => AppL10n.current.stations;
  static String get trackTrain => AppL10n.current.trackTrain;
  static String get myTicketsShort => AppL10n.current.myTicketsShort;
  static String get frequentTrips => AppL10n.current.frequentTrips;
  static String startsIn(String time) => AppL10n.current.startsIn(time);
  static String nextTrip(String train) => AppL10n.current.nextTrip(train);
  static String delayedBy(String minutes) => AppL10n.current.delayedBy(minutes);

  static String get tabHome => AppL10n.current.tabHome;
  static String get tabTrips => AppL10n.current.tabTrips;
  static String get tabTrack => AppL10n.current.tabTrack;
  static String get tabAccount => AppL10n.current.tabAccount;

  static String get selectStation => AppL10n.current.selectStation;
  static String get searchStation => AppL10n.current.searchStation;
  static String get popularStations => AppL10n.current.popularStations;
  static String get areaAll => AppL10n.current.areaAll;
  static String get areaCairo => AppL10n.current.areaCairo;
  static String get areaUpperEgypt => AppL10n.current.areaUpperEgypt;
  static String get areaDelta => AppL10n.current.areaDelta;
  static String get selectDate => AppL10n.current.selectDate;
  static String get oneWayOnly => AppL10n.current.oneWayOnly;
  static String get roundTrip => AppL10n.current.roundTrip;
  static String get confirmDate => AppL10n.current.confirmDate;

  static String get chooseSeat => AppL10n.current.chooseSeat;
  static String get selectSeatTitle => AppL10n.current.selectSeatTitle;
  static String get confirmBooking => AppL10n.current.confirmBooking;
  static String get addPassenger => AppL10n.current.addPassenger;
  static String get savedPassengers => AppL10n.current.savedPassengers;
  static String seatsLeft(int n) => AppL10n.current.seatsLeft(n);
  static String carAndSeat(String car, String seat) =>
      AppL10n.current.carAndSeat(car, seat);
  static String trainNumber(String n) => AppL10n.current.trainNumber(n);

  static String get activationTitle => AppL10n.current.activationTitle;
  static String get departureTime => AppL10n.current.departureTime;
  static String get activationDeadline => AppL10n.current.activationDeadline;
  static String get arriveAtStation => AppL10n.current.arriveAtStation;
  static String get activationRule1 => AppL10n.current.activationRule1;
  static String get activationRule2 => AppL10n.current.activationRule2;
  static String get activationRule3 => AppL10n.current.activationRule3;
  static String get activationFineNote => AppL10n.current.activationFineNote;
  static String get understoodAndAgree => AppL10n.current.understoodAndAgree;
  static String get agreeAndContinue => AppL10n.current.agreeAndContinue;

  static String get bookingConfirmed => AppL10n.current.bookingConfirmed;
  static String activateBeforeNote(String time) =>
      AppL10n.current.activateBeforeNote(time);
  static String get beAtStationBefore => AppL10n.current.beAtStationBefore;
  static String activationDeadlineNote(String time) =>
      AppL10n.current.activationDeadlineNote(time);
  static String get status => AppL10n.current.status;
  static String get pendingActivation => AppL10n.current.pendingActivation;
  static String get activated => AppL10n.current.activated;
  static String get viewTicket => AppL10n.current.viewTicket;
  static String get saveOnPhone => AppL10n.current.saveOnPhone;
  static String get bookingDate => AppL10n.current.bookingDate;
  static String get ticketStatus => AppL10n.current.ticketStatus;
  static String get bookingNumber => AppL10n.current.bookingNumber;

  static String get cancelTicket => AppL10n.current.cancelTicket;
  static String get cancelWarning => AppL10n.current.cancelWarning;
  static String get autoCancelledTitle => AppL10n.current.autoCancelledTitle;
  static String autoCancelledReason(String time) =>
      AppL10n.current.autoCancelledReason(time);
  static String get autoCancelled => AppL10n.current.autoCancelled;
  static String get fineDue => AppL10n.current.fineDue;
  static String get fineDueBody => AppL10n.current.fineDueBody;
  static String get seatReleased => AppL10n.current.seatReleased;
  static String get bookNewTicket => AppL10n.current.bookNewTicket;
  static String get fineBanner => AppL10n.current.fineBanner;
  static String get due => AppL10n.current.due;

  static String get myTrips => AppL10n.current.myTrips;
  static String get tripsUpcoming => AppL10n.current.tripsUpcoming;
  static String get tripsPast => AppL10n.current.tripsPast;
  static String get tripsCancelled => AppL10n.current.tripsCancelled;
  static String get completed => AppL10n.current.completed;
  static String get rateYourTrip => AppL10n.current.rateYourTrip;
  static String ratedOutOf(int n) => AppL10n.current.ratedOutOf(n);
  static String get bookReturn => AppL10n.current.bookReturn;
  static String get notBooked => AppL10n.current.notBooked;
  static String get suggestedReturnTrip =>
      AppL10n.current.suggestedReturnTrip;
  static String get searchTripsHint => AppL10n.current.searchTripsHint;
  static String get noTripsFound => AppL10n.current.noTripsFound;

  static String get liveTracking => AppL10n.current.liveTracking;
  static String trackTrainNumber(String n) =>
      AppL10n.current.trackTrainNumber(n);
  static String get nextStation => AppL10n.current.nextStation;
  static String get tripProgress => AppL10n.current.tripProgress;
  static String get remainingDistance => AppL10n.current.remainingDistance;
  static String get expectedArrival => AppL10n.current.expectedArrival;
  static String get currentSpeed => AppL10n.current.currentSpeed;
  static String get shareMyTrip => AppL10n.current.shareMyTrip;
  static String get tripShareCopied => AppL10n.current.tripShareCopied;
  static String get notifications => AppL10n.current.notifications;

  static String get rateTripTitle => AppL10n.current.rateTripTitle;
  static String submitRating(int points) =>
      AppL10n.current.submitRating(points);
  static String get howWasTrip => AppL10n.current.howWasTrip;
  static String get whatDidYouLike => AppL10n.current.whatDidYouLike;
  static String get yourNotes => AppL10n.current.yourNotes;
  static String get notesHint => AppL10n.current.notesHint;
  static String get ratingVeryBad => AppL10n.current.ratingVeryBad;
  static String get ratingAcceptable => AppL10n.current.ratingAcceptable;
  static String get ratingGood => AppL10n.current.ratingGood;
  static String get ratingVeryGood => AppL10n.current.ratingVeryGood;
  static String get ratingExcellent => AppL10n.current.ratingExcellent;
  static List<String> get rateTripTags => [
        AppL10n.current.tagComfortableSeats,
        AppL10n.current.tagOnTime,
        AppL10n.current.tagCarriageCleanliness,
        AppL10n.current.tagEasyBooking,
        AppL10n.current.tagStaffBehaviour,
        AppL10n.current.tagAirConditioning,
      ];

  static String get account => AppL10n.current.account;
  static String get settings => AppL10n.current.settings;
  static String get language => AppL10n.current.language;
  static String get security => AppL10n.current.security;
  static String get logout => AppL10n.current.logout;
  static String get suggestionsComplaints =>
      AppL10n.current.suggestionsComplaints;
  static String get support => AppL10n.current.support;

  static String get offlineTitle => AppL10n.current.offlineTitle;
  static String get offlineBody => AppL10n.current.offlineBody;
  static String get retryConnection => AppL10n.current.retryConnection;
  static String get viewSavedTickets => AppL10n.current.viewSavedTickets;
  static String get serverErrorTitle => AppL10n.current.serverErrorTitle;
  static String get serverErrorBody => AppL10n.current.serverErrorBody;

  static String get searchStationHint => AppL10n.current.searchStationHint;
  static String get nearestTrain => AppL10n.current.nearestTrain;
  static String get areaGiza => AppL10n.current.areaGiza;
  static String get areaAlexandria => AppL10n.current.areaAlexandria;
  static String get noStationsFound => AppL10n.current.noStationsFound;

  static String get passenger => AppL10n.current.passenger;
  static String get passengerNameHint => AppL10n.current.passengerNameHint;
  static String get nationalIdHint => AppL10n.current.nationalIdHint;
  static String get relationship => AppL10n.current.relationship;
  static String get savePassenger => AppL10n.current.savePassenger;
  static String get enterPassengerName => AppL10n.current.enterPassengerName;

  static String get yourTicket => AppL10n.current.yourTicket;
  static String get carAndSeatSlash => AppL10n.current.carAndSeatSlash;
  static String get train => AppL10n.current.train;
  static String get car => AppL10n.current.car;
  static String get seat => AppL10n.current.seat;
  static String get platform => AppL10n.current.platform;
  static String get share => AppL10n.current.share;
  static String get edit => AppL10n.current.edit;
  static String get ticketSavedToPhone => AppL10n.current.ticketSavedToPhone;
  static String get ticketDetailsCopied => AppL10n.current.ticketDetailsCopied;

  static String get confirmCancel => AppL10n.current.confirmCancel;
  static String get choosePassenger => AppL10n.current.choosePassenger;
  static String get addNewPassenger => AppL10n.current.addNewPassenger;
  static String get passengerAdded => AppL10n.current.passengerAdded;

  static const String arabicLanguage = 'العربية';
  static const String englishLanguage = 'English';
  static const String themeLight = 'فاتح';
  static const String fontSizeLarge = 'كبير';
  static String get callUs => AppL10n.current.callUs;
  static const String supportHours = '24/7';
  static const String supportHotline = '19060';
  static String get appVersion => AppL10n.current.appVersion;
  static String get general => AppL10n.current.general;
  static String get changePassword => AppL10n.current.changePassword;
  static String get aboutApp => AppL10n.current.aboutApp;
  static String get version => AppL10n.current.version;
  static String get termsAndConditions => AppL10n.current.termsAndConditions;

  static String get welcomeBack => AppL10n.current.welcomeBack;
  static String get loginSubtitle => AppL10n.current.loginSubtitle;
  static String get or => AppL10n.current.or;
  static String get noAccount => AppL10n.current.noAccount;
  static String get alreadyHaveAccount => AppL10n.current.alreadyHaveAccount;
  static String get loginNow => AppL10n.current.loginNow;
  static const String emailHint = 'name@email.com';
  static const String passwordDotsHint = '••••••••';
  static String get passwordMinHint => AppL10n.current.passwordMinHint;
  static const String mobileHint = '01xxxxxxxxx';
  static String get fullNameHint => AppL10n.current.fullNameHint;
  static const String asInPassportHint = 'As in passport';
  static const String passportHint = 'A12345678';
  static const String emailBilingual = 'البريد الإلكتروني · Email';
  static const String mobileBilingual = 'رقم الموبايل · Mobile';
  static const String mobileForeignHint = '+44 7xxx xxxxxx';
  static String get verifyEmail => AppL10n.current.verifyEmail;
  static String get forgotPasswordTitle => AppL10n.current.forgotPasswordTitle;
  static String get passwordWeak => AppL10n.current.passwordWeak;
  static String get passwordMedium => AppL10n.current.passwordMedium;
  static String get passwordChangedSuccess =>
      AppL10n.current.passwordChangedSuccess;
  static String get codeResentSuccess => AppL10n.current.codeResentSuccess;
  static String get invalidEmail => AppL10n.current.invalidEmail;
  static String get invalidPassword => AppL10n.current.invalidPassword;
  static String get passwordsDoNotMatch => AppL10n.current.passwordsDoNotMatch;
  static String get enterRequiredField => AppL10n.current.enterRequiredField;
  static String get invalidNationalId => AppL10n.current.invalidNationalId;
  static String get invalidMobile => AppL10n.current.invalidMobile;
  static String get selectNationalityError =>
      AppL10n.current.selectNationalityError;
  static String get emailConfirmedSuccess =>
      AppL10n.current.emailConfirmedSuccess;
  static String get passwordBilingual => AppL10n.current.passwordBilingual;
  static String get logoutSuccess => AppL10n.current.logoutSuccess;
  static String get unexpectedError => AppL10n.current.unexpectedError;
  static String get connectionTimeoutError =>
      AppL10n.current.connectionTimeoutError;
  static String get noConnectionError => AppL10n.current.noConnectionError;
  static String get confirmPasswordBilingual =>
      AppL10n.current.confirmPasswordBilingual;
  static String get selectCountryCode => AppL10n.current.selectCountryCode;
  static const String egyptianMobileHint = '10xxxxxxxx';
  static const String foreignMobileHint = '7xxxxxxxxx';
  static String get editProfile => AppL10n.current.editProfile;
  static String get saveChanges => AppL10n.current.saveChanges;
  static String get profileUpdatedSuccess =>
      AppL10n.current.profileUpdatedSuccess;

  static String get complaintsSubtitle => AppL10n.current.complaintsSubtitle;
  static String get complaintTypeLabel => AppL10n.current.complaintTypeLabel;
  static String get complaintMessageLabel =>
      AppL10n.current.complaintMessageLabel;
  static String get complaintMessageHint =>
      AppL10n.current.complaintMessageHint;
  static String get complaintMessageMinError =>
      AppL10n.current.complaintMessageMinError;
  static String get sendComplaint => AppL10n.current.sendComplaint;
  static String get complaintSubmittedSuccess =>
      AppL10n.current.complaintSubmittedSuccess;
  static String get previousComplaintsTitle =>
      AppL10n.current.previousComplaintsTitle;
  static String get noComplaintsYet => AppL10n.current.noComplaintsYet;
  static String get supportResponseLabel =>
      AppL10n.current.supportResponseLabel;
  static String get complaintTypeSuggestion =>
      AppL10n.current.complaintTypeSuggestion;
  static String get complaintTypeComplaint =>
      AppL10n.current.complaintTypeComplaint;
  static String get complaintStatusOpen => AppL10n.current.complaintStatusOpen;
  static String get complaintStatusInProgress =>
      AppL10n.current.complaintStatusInProgress;
  static String get complaintStatusResolved =>
      AppL10n.current.complaintStatusResolved;
  static String get complaintStatusRejected =>
      AppL10n.current.complaintStatusRejected;

  static String get stationDeparturesTitle =>
      AppL10n.current.stationDeparturesTitle;
  static String get nextDeparturesTab => AppL10n.current.nextDeparturesTab;
  static String get todayDeparturesTab => AppL10n.current.todayDeparturesTab;
  static String get tomorrowDeparturesTab =>
      AppL10n.current.tomorrowDeparturesTab;
  static String get pickDateTab => AppL10n.current.pickDateTab;
  static String get noDeparturesFound => AppL10n.current.noDeparturesFound;
  static String get serviceAvailable => AppL10n.current.serviceAvailable;
  static String get nearestTrainTomorrow =>
      AppL10n.current.nearestTrainTomorrow;
  static String get noNearbyTrain => AppL10n.current.noNearbyTrain;
  static String destinationTo(String destination) =>
      AppL10n.current.destinationTo(destination);

  static String get outboundStepBanner => AppL10n.current.outboundStepBanner;
  static String get returnStepBanner => AppL10n.current.returnStepBanner;
  static String get outboundBookedSelectReturn =>
      AppL10n.current.outboundBookedSelectReturn;
  static String get outboundTicketLabel => AppL10n.current.outboundTicketLabel;
  static String get returnTicketLabel => AppL10n.current.returnTicketLabel;
  static String get saveTicketsOnPhone => AppL10n.current.saveTicketsOnPhone;
  static String get ticketsSavedToPhone => AppL10n.current.ticketsSavedToPhone;
  static String get savedTicketsTitle => AppL10n.current.savedTicketsTitle;
  static String get noSavedTicketsYet => AppL10n.current.noSavedTicketsYet;
  static String get ticketRemovedFromSaved =>
      AppL10n.current.ticketRemovedFromSaved;
  static String get ticketCancelledTitle =>
      AppL10n.current.ticketCancelledTitle;
  static String get ticketCancelledSuccess =>
      AppL10n.current.ticketCancelledSuccess;
  static String get shareLinkCopied => AppL10n.current.shareLinkCopied;
  static String get ratingSubmittedSuccess =>
      AppL10n.current.ratingSubmittedSuccess;
  static String get cannotCancelTicket => AppL10n.current.cannotCancelTicket;
  static String outstandingFineMessage(String amount) =>
      AppL10n.current.outstandingFineMessage(amount);

  static String get pleaseSelectDepartureDate =>
      AppL10n.current.pleaseSelectDepartureDate;
  static String get pleaseSelectReturnDate =>
      AppL10n.current.pleaseSelectReturnDate;
  static String get chooseReturnLabel => AppL10n.current.chooseReturnLabel;
  static String get outboundPrefix => AppL10n.current.outboundPrefix;
  static String get returnPrefix => AppL10n.current.returnPrefix;
  static String get chooseDeparturePrompt =>
      AppL10n.current.chooseDeparturePrompt;
  static String get chooseReturnPrompt => AppL10n.current.chooseReturnPrompt;
  static String get noTrainsAvailableToday =>
      AppL10n.current.noTrainsAvailableToday;
  static String get noCarriagesAvailable =>
      AppL10n.current.noCarriagesAvailable;
  static String get noSeatsAvailableInTrain =>
      AppL10n.current.noSeatsAvailableInTrain;
  static String get bookingInProgress => AppL10n.current.bookingInProgress;
  static String get selectSeatAction => AppL10n.current.selectSeatAction;
  static String get notifySeatAvailable => AppL10n.current.notifySeatAvailable;
  static String get alertEnabledCheck => AppL10n.current.alertEnabledCheck;
  static String get filterAll => AppL10n.current.filterAll;
  static String get filterFastest => AppL10n.current.filterFastest;
  static String get filterFirstClass => AppL10n.current.filterFirstClass;
  static String get filterAc => AppL10n.current.filterAc;
  static String get trainDelayed => AppL10n.current.trainDelayed;
  static String get trainFull => AppL10n.current.trainFull;
  static String get trainInProgress => AppL10n.current.trainInProgress;
  static String get bookingConfirmedStatus =>
      AppL10n.current.bookingConfirmedStatus;
  static String get seatLegendAvailable => AppL10n.current.seatLegendAvailable;
  static String get seatLegendSelected => AppL10n.current.seatLegendSelected;
  static String get seatLegendBooked => AppL10n.current.seatLegendBooked;
  static String coachNumber(int n) => AppL10n.current.coachNumber(n);
  static String get departed => AppL10n.current.departed;
  static String get leftStation => AppL10n.current.leftStation;
  static String platformNumber(String n) => AppL10n.current.platformNumber(n);
  static String get emptyTrackingTitle => AppL10n.current.emptyTrackingTitle;
  static String get emptyTrackingBody => AppL10n.current.emptyTrackingBody;
  static String get bookYourTripNow => AppL10n.current.bookYourTripNow;
  static String get refresh => AppL10n.current.refresh;
  static String get shareTrainLocationTitle =>
      AppL10n.current.shareTrainLocationTitle;
  static String get howToShare => AppL10n.current.howToShare;
  static String get manualReportTitle => AppL10n.current.manualReportTitle;
  static String get manualReportSubtitle =>
      AppL10n.current.manualReportSubtitle;
  static String get copyTripDetails => AppL10n.current.copyTripDetails;
  static String get manualReportSheetTitle =>
      AppL10n.current.manualReportSheetTitle;
  static String get manualReportSheetSubtitle =>
      AppL10n.current.manualReportSheetSubtitle;
  static String get currentOrNearestStation =>
      AppL10n.current.currentOrNearestStation;
  static String get trainConditionLabel => AppL10n.current.trainConditionLabel;
  static String get trainStopped => AppL10n.current.trainStopped;
  static String get approxDelayDuration => AppL10n.current.approxDelayDuration;
  static String minutesCount(int m) => AppL10n.current.minutesCount(m);
  static String get optionalNoteHint => AppL10n.current.optionalNoteHint;
  static String get submitReport => AppL10n.current.submitReport;
  static String get reportSentSuccess => AppL10n.current.reportSentSuccess;
  static String afterMinutes(int m) => AppL10n.current.afterMinutes(m);
  static String distanceKm(int km) => AppL10n.current.distanceKm(km);
  static String speedKmh(int kmh) => AppL10n.current.speedKmh(kmh);
  static String termsFineNoteDynamic(String fine) =>
      AppL10n.current.termsFineNoteDynamic(fine);
  static String get finePercentDefault => AppL10n.current.finePercentDefault;
  static String finePercentCustom(String percent) =>
      AppL10n.current.finePercentCustom(percent);
  static String get cancellationPenaltiesTitle =>
      AppL10n.current.cancellationPenaltiesTitle;
  static String get cancellationPenaltiesBody =>
      AppL10n.current.cancellationPenaltiesBody;
  static String get cancelReasonUserRequested =>
      AppL10n.current.cancelReasonUserRequested;
  static String get cancelReasonAdmin => AppL10n.current.cancelReasonAdmin;
  static String get tripClassEconomy => AppL10n.current.tripClassEconomy;
  static String get tripClassAc => AppL10n.current.tripClassAc;
  static String get tripClassVip => AppL10n.current.tripClassVip;
  static String get tripClassMixed => AppL10n.current.tripClassMixed;
  static String get tripClassTahyaMisr => AppL10n.current.tripClassTahyaMisr;
  static String get passengerTypeRegular =>
      AppL10n.current.passengerTypeRegular;
  static String get passengerTypeForeigner =>
      AppL10n.current.passengerTypeForeigner;
  static String get relFamilyFriend => AppL10n.current.relFamilyFriend;
  static String get relSelf => AppL10n.current.relSelf;
  static String get relFamily => AppL10n.current.relFamily;
  static String get relFriend => AppL10n.current.relFriend;
  static String get relOther => AppL10n.current.relOther;
  static String get relParent => AppL10n.current.relParent;
  static String get relSibling => AppL10n.current.relSibling;
  static String get relSpouse => AppL10n.current.relSpouse;
  static String get relChild => AppL10n.current.relChild;
  static String get date => AppL10n.current.date;
  static String get windowSeat => AppL10n.current.windowSeat;
  static String coachFrontAvailable(int count) =>
      AppL10n.current.coachFrontAvailable(count);
  static String get quickBookingInProgress =>
      AppL10n.current.quickBookingInProgress;
  static String get ticketTypeStudent => AppL10n.current.ticketTypeStudent;
  static String get ticketTypeSenior => AppL10n.current.ticketTypeSenior;
  static String get ticketTypeSpecialNeeds =>
      AppL10n.current.ticketTypeSpecialNeeds;
  static String liveReportHeaderTrain(String train) =>
      AppL10n.current.liveReportHeaderTrain(train);
  static String liveReportHeaderTrip(String id) =>
      AppL10n.current.liveReportHeaderTrip(id);
  static String liveReportStation(String station) =>
      AppL10n.current.liveReportStation(station);
  static String liveReportStatus(String status) =>
      AppL10n.current.liveReportStatus(status);
  static String liveReportNote(String note) =>
      AppL10n.current.liveReportNote(note);
  static String get samplePassengerName => AppL10n.current.samplePassengerName;
}
