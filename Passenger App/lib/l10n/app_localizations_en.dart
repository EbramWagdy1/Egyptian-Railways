// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Egypt Railways';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get back => 'Back';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get viewAll => 'View all';

  @override
  String get search => 'Search';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get scanAnother => 'Scan another ticket';

  @override
  String get onboardingTitle1 => 'Book your ticket in minutes';

  @override
  String get onboardingBody1 =>
      'Search trains, pick your seat, and activate your ticket at the station counter';

  @override
  String get onboardingTitle2 => 'Track your train live';

  @override
  String get onboardingBody2 =>
      'Know its live location, next stop, and exact arrival time';

  @override
  String get onboardingTitle3 => 'Alerts that save your time';

  @override
  String get onboardingBody3 =>
      'Get notified if your train is delayed, platform changes, or a seat opens up';

  @override
  String get start => 'Get Started';

  @override
  String get login => 'Sign In';

  @override
  String get loginWithBiometric => 'Sign in with biometrics';

  @override
  String get signup => 'Create Account';

  @override
  String get signupNow => 'Sign up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get mobile => 'Mobile Number';

  @override
  String get nationalId => 'National ID';

  @override
  String get agreeTerms => 'I agree to the Terms & Conditions';

  @override
  String get foreignerAccount => 'Foreigner Account';

  @override
  String get foreigner => 'Foreigner';

  @override
  String get egyptian => 'Egyptian';

  @override
  String get fullNamePassport => 'Full name (as in passport)';

  @override
  String get nationality => 'Nationality';

  @override
  String get selectNationality => 'Select nationality';

  @override
  String get passportNumber => 'Passport Number';

  @override
  String get passportNote =>
      'Your passport number will appear on the ticket for boarding verification.';

  @override
  String get verifyMobile => 'Verify Mobile Number';

  @override
  String get enterCode => 'Enter verification code';

  @override
  String get resendCode => 'Resend code';

  @override
  String get changeMobile => 'Change mobile number';

  @override
  String codeSentToMobile(String lastDigits) {
    return 'We sent a 6-digit code to your mobile ending in $lastDigits';
  }

  @override
  String resendAfter(String time) {
    return 'Request a new code in $time';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordHint =>
      'Enter your email and we will send you a code to recover your account.';

  @override
  String get sendCode => 'Send Code';

  @override
  String get backToLogin => 'Back to Sign In';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get codeSentToEmail => 'We sent a 6-digit code to your email address';

  @override
  String get changeEmail => 'Change email address';

  @override
  String get newPassword => 'New Password';

  @override
  String get chooseNewPassword => 'Choose a new password';

  @override
  String get passwordRules =>
      'Must be at least 8 characters and include a number.';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get passwordStrong => 'Strong';

  @override
  String get savePassword => 'Save Password';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get onTime => 'On time';

  @override
  String get whereTo => 'Where to?';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get oneWay => 'Departure';

  @override
  String get bookTicket => 'Search Trains';

  @override
  String get quickBook => 'Quick Book';

  @override
  String get stations => 'Stations';

  @override
  String get trackTrain => 'Track Train';

  @override
  String get myTicketsShort => 'My Tickets';

  @override
  String get frequentTrips => 'Frequent Trips';

  @override
  String startsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String nextTrip(String train) {
    return 'Next trip · Train $train';
  }

  @override
  String delayedBy(String minutes) {
    return 'Delayed ${minutes}m';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabTrips => 'My Trips';

  @override
  String get tabTrack => 'Track';

  @override
  String get tabAccount => 'Account';

  @override
  String get selectStation => 'Select Station';

  @override
  String get searchStation => 'Search for a station...';

  @override
  String get popularStations => 'Popular stations';

  @override
  String get areaAll => 'All';

  @override
  String get areaCairo => 'Cairo';

  @override
  String get areaUpperEgypt => 'Upper Egypt';

  @override
  String get areaDelta => 'Delta';

  @override
  String get selectDate => 'Select Date';

  @override
  String get oneWayOnly => 'One way';

  @override
  String get roundTrip => 'Round trip';

  @override
  String get confirmDate => 'Confirm Date';

  @override
  String get chooseSeat => 'Select Seat';

  @override
  String get selectSeatTitle => 'Choose Your Seat';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get addPassenger => 'Add Passenger';

  @override
  String get savedPassengers => 'Saved Passengers';

  @override
  String seatsLeft(int n) {
    return '$n seats left';
  }

  @override
  String carAndSeat(String car, String seat) {
    return 'Car $car · Seat $seat';
  }

  @override
  String trainNumber(String n) {
    return 'Train $n';
  }

  @override
  String get activationTitle => 'Activate your ticket at the station';

  @override
  String get departureTime => 'Departure';

  @override
  String get activationDeadline => 'Activation cutoff';

  @override
  String get arriveAtStation => 'Arrive at station';

  @override
  String get activationRule1 =>
      'Arrive at the station at least 1 hour before departure.';

  @override
  String get activationRule2 =>
      'Activate your ticket at the station counter by scanning the QR code.';

  @override
  String get activationRule3 =>
      'If not activated 30 minutes before departure, it will be auto-cancelled.';

  @override
  String get activationFineNote =>
      'A fine of 1/8 of the ticket price applies and is paid with your next ticket at the counter.';

  @override
  String get understoodAndAgree => 'I understand and agree to the terms';

  @override
  String get agreeAndContinue => 'Agree & Complete Booking';

  @override
  String get bookingConfirmed => 'Booking Confirmed';

  @override
  String activateBeforeNote(String time) {
    return 'Activate your ticket at the counter before $time or it will be cancelled';
  }

  @override
  String get beAtStationBefore => 'Arrive 1 hour early to activate your ticket';

  @override
  String activationDeadlineNote(String time) {
    return 'Activation deadline is $time. Otherwise it will be cancelled with a 1/8 ticket fine.';
  }

  @override
  String get status => 'Status';

  @override
  String get pendingActivation => 'Pending Activation';

  @override
  String get activated => 'Activated';

  @override
  String get viewTicket => 'View Ticket';

  @override
  String get saveOnPhone => 'Save to Phone';

  @override
  String get bookingDate => 'Booking Date';

  @override
  String get ticketStatus => 'Ticket Status';

  @override
  String get bookingNumber => 'Booking Ref';

  @override
  String get cancelTicket => 'Cancel Ticket';

  @override
  String get cancelWarning =>
      'Cancelling releases your seat to other passengers and cannot be undone.';

  @override
  String get autoCancelledTitle => 'Ticket Auto-Cancelled';

  @override
  String autoCancelledReason(String time) {
    return 'Not activated 30 minutes before departure ($time)';
  }

  @override
  String get autoCancelled => 'Auto-cancelled';

  @override
  String get fineDue => 'Outstanding Fine';

  @override
  String get fineDueBody =>
      '1/8 of the ticket price, payable at the station counter with your next ticket.';

  @override
  String get seatReleased => 'The seat has been released for others.';

  @override
  String get bookNewTicket => 'Book New Ticket';

  @override
  String get fineBanner =>
      'You have an outstanding fine (1/8 of an auto-cancelled ticket), payable with your next ticket.';

  @override
  String get due => 'Due';

  @override
  String get myTrips => 'My Trips';

  @override
  String get tripsUpcoming => 'Upcoming';

  @override
  String get tripsPast => 'Past';

  @override
  String get tripsCancelled => 'Cancelled';

  @override
  String get completed => 'Completed';

  @override
  String get rateYourTrip => 'Rate your trip';

  @override
  String ratedOutOf(int n) {
    return 'Rated · $n of 5';
  }

  @override
  String get bookReturn => 'Book Return';

  @override
  String get notBooked => 'Not booked';

  @override
  String get suggestedReturnTrip => 'Suggested Return Trip';

  @override
  String get searchTripsHint => 'Search by train number or station...';

  @override
  String get noTripsFound => 'No trips found here right now';

  @override
  String get liveTracking => 'Track Train';

  @override
  String trackTrainNumber(String n) {
    return 'Track Train $n';
  }

  @override
  String get nextStation => 'Next Station';

  @override
  String get tripProgress => 'Trip Progress';

  @override
  String get remainingDistance => 'Remaining Distance';

  @override
  String get expectedArrival => 'Expected Arrival';

  @override
  String get currentSpeed => 'Current Speed';

  @override
  String get shareMyTrip => 'I\'m on board - Share location';

  @override
  String get tripShareCopied => 'Trip details copied for sharing';

  @override
  String get notifications => 'Notifications';

  @override
  String get rateTripTitle => 'Rate Your Trip';

  @override
  String submitRating(int points) {
    return 'Submit Rating · +$points pts';
  }

  @override
  String get howWasTrip => 'How was your trip?';

  @override
  String get whatDidYouLike => 'What did you like?';

  @override
  String get yourNotes => 'Your notes (optional)';

  @override
  String get notesHint => 'Write anything you\'d like us to know...';

  @override
  String get ratingVeryBad => 'Very poor';

  @override
  String get ratingAcceptable => 'Fair';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingVeryGood => 'Very good';

  @override
  String get ratingExcellent => 'Excellent';

  @override
  String get tagComfortableSeats => 'Comfortable seats';

  @override
  String get tagOnTime => 'Punctuality';

  @override
  String get tagCarriageCleanliness => 'Carriage cleanliness';

  @override
  String get tagEasyBooking => 'Easy booking';

  @override
  String get tagStaffBehaviour => 'Staff behaviour';

  @override
  String get tagAirConditioning => 'Air conditioning';

  @override
  String get account => 'Account';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get security => 'Security';

  @override
  String get logout => 'Sign Out';

  @override
  String get suggestionsComplaints => 'Suggestions & Complaints';

  @override
  String get support => 'Support';

  @override
  String get offlineTitle => 'No Internet Connection';

  @override
  String get offlineBody =>
      'Your saved tickets are still available, and you can retry once you are back online.';

  @override
  String get retryConnection => 'Retry';

  @override
  String get viewSavedTickets => 'View Saved Tickets';

  @override
  String get serverErrorTitle => 'Server Issue';

  @override
  String get serverErrorBody =>
      'The server is currently unavailable. Please try again shortly.';

  @override
  String get searchStationHint => 'Search for a station';

  @override
  String get nearestTrain => 'Next train';

  @override
  String get areaGiza => 'Giza';

  @override
  String get areaAlexandria => 'Alexandria';

  @override
  String get noStationsFound => 'No matching stations found';

  @override
  String get passenger => 'Passenger';

  @override
  String get passengerNameHint => 'Passenger name';

  @override
  String get nationalIdHint => '14 digits';

  @override
  String get relationship => 'Relationship';

  @override
  String get savePassenger => 'Save Passenger';

  @override
  String get enterPassengerName => 'Please enter the passenger\'s name';

  @override
  String get yourTicket => 'Your Ticket';

  @override
  String get carAndSeatSlash => 'Car / Seat';

  @override
  String get train => 'Train';

  @override
  String get car => 'Car';

  @override
  String get seat => 'Seat';

  @override
  String get platform => 'Platform';

  @override
  String get share => 'Share';

  @override
  String get edit => 'Edit';

  @override
  String get ticketSavedToPhone => 'Ticket saved to your phone';

  @override
  String get ticketDetailsCopied => 'Ticket details copied';

  @override
  String get confirmCancel => 'Confirm Cancellation';

  @override
  String get choosePassenger => 'Choose Passenger';

  @override
  String get addNewPassenger => 'Add New Passenger';

  @override
  String get passengerAdded => 'Passenger added and saved successfully';

  @override
  String get callUs => 'Call Us';

  @override
  String get appVersion => 'App Version';

  @override
  String get general => 'General';

  @override
  String get changePassword => 'Change Password';

  @override
  String get aboutApp => 'About App';

  @override
  String get version => 'Version';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to book your ticket';

  @override
  String get or => 'or';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get loginNow => 'Sign in';

  @override
  String get fullNameHint => 'Ebram Samy';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get passwordWeak => 'Weak';

  @override
  String get passwordMedium => 'Medium';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get codeResentSuccess => 'Verification code resent to your email';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get invalidPassword =>
      'Password must be at least 8 characters with a number';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get enterRequiredField => 'This field is required';

  @override
  String get invalidNationalId => 'National ID must be 14 digits';

  @override
  String get invalidMobile => 'Enter a valid Egyptian mobile number';

  @override
  String get selectNationalityError => 'Please select a nationality';

  @override
  String get emailConfirmedSuccess =>
      'Email confirmed successfully, sign in now';

  @override
  String get passwordBilingual => 'Password';

  @override
  String get logoutSuccess => 'Signed out successfully';

  @override
  String get unexpectedError => 'Something went wrong, please try again';

  @override
  String get connectionTimeoutError =>
      'Connection timed out, check your internet and try again';

  @override
  String get noConnectionError =>
      'Unable to reach the server, check your internet connection';

  @override
  String get confirmPasswordBilingual => 'Confirm Password';

  @override
  String get selectCountryCode => 'Select country code';

  @override
  String get passwordMinHint => 'At least 8 characters';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdatedSuccess => 'Profile updated successfully';

  @override
  String get complaintsSubtitle =>
      'Share your suggestion or complaint and our team will follow up soon';

  @override
  String get complaintTypeLabel => 'Type';

  @override
  String get complaintMessageLabel => 'Details';

  @override
  String get complaintMessageHint =>
      'Write your suggestion or complaint details here...';

  @override
  String get complaintMessageMinError => 'Please write at least 2 characters';

  @override
  String get sendComplaint => 'Submit';

  @override
  String get complaintSubmittedSuccess =>
      'Your message was submitted successfully, thank you';

  @override
  String get previousComplaintsTitle => 'Previous Complaints & Suggestions';

  @override
  String get noComplaintsYet =>
      'You haven\'t submitted any complaints or suggestions yet';

  @override
  String get supportResponseLabel => 'Support Response';

  @override
  String get complaintTypeSuggestion => 'Suggestion';

  @override
  String get complaintTypeComplaint => 'Complaint';

  @override
  String get complaintStatusOpen => 'Under Review';

  @override
  String get complaintStatusInProgress => 'In Progress';

  @override
  String get complaintStatusResolved => 'Resolved';

  @override
  String get complaintStatusRejected => 'Rejected';

  @override
  String get stationDeparturesTitle => 'Train Departures';

  @override
  String get nextDeparturesTab => 'Next Now';

  @override
  String get todayDeparturesTab => 'Today';

  @override
  String get tomorrowDeparturesTab => 'Tomorrow';

  @override
  String get pickDateTab => 'Other Date';

  @override
  String get noDeparturesFound => 'No scheduled departures at this time';

  @override
  String get serviceAvailable => 'Service available';

  @override
  String get nearestTrainTomorrow => 'Next train (Tomorrow)';

  @override
  String get noNearbyTrain => 'No upcoming train';

  @override
  String destinationTo(String destination) {
    return 'To $destination';
  }

  @override
  String get outboundStepBanner => 'Step 1 of 2 · Choose outbound train';

  @override
  String get returnStepBanner => 'Step 2 of 2 · Choose return train';

  @override
  String get outboundBookedSelectReturn =>
      'Outbound ticket booked! Now choose your return train';

  @override
  String get outboundTicketLabel => 'Outbound Ticket';

  @override
  String get returnTicketLabel => 'Return Ticket';

  @override
  String get saveTicketsOnPhone => 'Save Tickets to Phone';

  @override
  String get ticketsSavedToPhone => 'Tickets saved to your phone';

  @override
  String get savedTicketsTitle => 'Saved Tickets';

  @override
  String get noSavedTicketsYet => 'No tickets saved on your phone yet';

  @override
  String get ticketRemovedFromSaved => 'Ticket removed from saved list';

  @override
  String get ticketCancelledTitle => 'Ticket Cancelled';

  @override
  String get ticketCancelledSuccess => 'Your ticket has been cancelled';

  @override
  String get shareLinkCopied => 'Ticket share link copied';

  @override
  String get ratingSubmittedSuccess =>
      'Thank you! Your rating has been submitted';

  @override
  String get cannotCancelTicket => 'This ticket cannot be cancelled right now';

  @override
  String outstandingFineMessage(String amount) {
    return 'You have an outstanding fine of $amount EGP, payable with your next ticket at the counter.';
  }

  @override
  String get pleaseSelectDepartureDate =>
      'Please select a departure date first';

  @override
  String get pleaseSelectReturnDate => 'Please select a return date first';

  @override
  String get chooseReturnLabel => 'Choose return';

  @override
  String get outboundPrefix => 'Depart';

  @override
  String get returnPrefix => 'Return';

  @override
  String get chooseDeparturePrompt => 'Choose departure date';

  @override
  String get chooseReturnPrompt => 'Choose return date';

  @override
  String get noTrainsAvailableToday => 'No trains available on this day';

  @override
  String get noCarriagesAvailable => 'No carriages available for this train';

  @override
  String get noSeatsAvailableInTrain => 'No seats available on this train';

  @override
  String get bookingInProgress => 'Confirming booking...';

  @override
  String get selectSeatAction => 'Select Seat';

  @override
  String get notifySeatAvailable => 'Notify me when a seat opens';

  @override
  String get alertEnabledCheck => 'Alert enabled ✓';

  @override
  String get filterAll => 'All';

  @override
  String get filterFastest => 'Fastest';

  @override
  String get filterFirstClass => 'First Class';

  @override
  String get filterAc => 'A/C';

  @override
  String get trainDelayed => 'Delayed';

  @override
  String get trainFull => 'Full';

  @override
  String get trainInProgress => 'En route';

  @override
  String get bookingConfirmedStatus => 'Confirmed';

  @override
  String get seatLegendAvailable => 'Available';

  @override
  String get seatLegendSelected => 'Selected';

  @override
  String get seatLegendBooked => 'Booked';

  @override
  String coachNumber(int n) {
    return 'Car $n';
  }

  @override
  String get departed => 'Departed';

  @override
  String get leftStation => 'Departed';

  @override
  String platformNumber(String n) {
    return 'Platform $n';
  }

  @override
  String get emptyTrackingTitle => 'No booked trains to track right now';

  @override
  String get emptyTrackingBody =>
      'Once you book a trip, you can track the train live and switch between your trips here.';

  @override
  String get bookYourTripNow => 'Book a Trip Now';

  @override
  String get refresh => 'Refresh';

  @override
  String get shareTrainLocationTitle => 'Share Train Location';

  @override
  String get howToShare => 'How would you like to share?';

  @override
  String get manualReportTitle => 'Manual Report';

  @override
  String get manualReportSubtitle => 'Select current station and train status';

  @override
  String get copyTripDetails => 'Copy trip details to share';

  @override
  String get manualReportSheetTitle => 'Report Train Status';

  @override
  String get manualReportSheetSubtitle =>
      'Choose current/nearest station and train status';

  @override
  String get currentOrNearestStation => 'Current / Nearest Station';

  @override
  String get trainConditionLabel => 'Train Status';

  @override
  String get trainStopped => 'Stopped';

  @override
  String get approxDelayDuration => 'Estimated Delay';

  @override
  String minutesCount(int m) {
    return '$m mins';
  }

  @override
  String get optionalNoteHint => 'Additional note (optional)...';

  @override
  String get submitReport => 'Send Report';

  @override
  String get reportSentSuccess => 'Report submitted successfully, thank you!';

  @override
  String afterMinutes(int m) {
    return 'In $m mins';
  }

  @override
  String distanceKm(int km) {
    return '$km km';
  }

  @override
  String speedKmh(int kmh) {
    return '$kmh km/h';
  }

  @override
  String termsFineNoteDynamic(String fine) {
    return 'If not activated: a fine of $fine applies and is payable with your next ticket at the counter.';
  }

  @override
  String get finePercentDefault => '1/8 of ticket price (12.5%)';

  @override
  String finePercentCustom(String percent) {
    return '$percent% of ticket price';
  }

  @override
  String get cancellationPenaltiesTitle => 'Ticket Cancellation / Refund Fees:';

  @override
  String get cancellationPenaltiesBody =>
      '• 48+ hours before departure: 25% deduction.\n• 24–48 hours before departure: 50% deduction.';

  @override
  String get cancelReasonUserRequested => 'Cancelled at your request';

  @override
  String get cancelReasonAdmin => 'Cancelled by administration';

  @override
  String get tripClassEconomy => 'Economy';

  @override
  String get tripClassAc => 'A/C';

  @override
  String get tripClassVip => 'VIP';

  @override
  String get tripClassMixed => 'Mixed Class';

  @override
  String get tripClassTahyaMisr => 'Tahya Misr';

  @override
  String get passengerTypeRegular => 'Regular';

  @override
  String get passengerTypeForeigner => 'Foreigner';

  @override
  String get relFamilyFriend => 'Family / Friend';

  @override
  String get relSelf => 'Self';

  @override
  String get relFamily => 'Family';

  @override
  String get relFriend => 'Friend';

  @override
  String get relOther => 'Other';

  @override
  String get relParent => 'Parent';

  @override
  String get relSibling => 'Sibling';

  @override
  String get relSpouse => 'Spouse';

  @override
  String get relChild => 'Child';

  @override
  String get date => 'Date';

  @override
  String get windowSeat => 'Window';

  @override
  String coachFrontAvailable(int count) {
    return 'Coach front · $count available';
  }

  @override
  String get quickBookingInProgress => 'Confirming quick booking...';

  @override
  String get ticketTypeStudent => 'Student';

  @override
  String get ticketTypeSenior => 'Senior';

  @override
  String get ticketTypeSpecialNeeds => 'Special Needs';

  @override
  String liveReportHeaderTrain(String train) {
    return 'Train $train tracking report';
  }

  @override
  String liveReportHeaderTrip(String id) {
    return 'Trip tracking report ($id)';
  }

  @override
  String liveReportStation(String station) {
    return 'Station: $station';
  }

  @override
  String liveReportStatus(String status) {
    return 'Status: $status';
  }

  @override
  String liveReportNote(String note) {
    return 'Note: $note';
  }

  @override
  String get samplePassengerName => 'Ebram Sami';
}
