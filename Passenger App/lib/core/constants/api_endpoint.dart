class ApiEndpoint {
  // Health
  static const String health = "health";

  // Auth
  static const String postAuthRegister = "auth/register";
  static const String postAuthLogin = "auth/login";
  static const String postAuthRefresh = "auth/refresh";
  static const String postAuthConfirmEmail = "auth/confirm-email";
  static const String postAuthResendConfirmationCode = "auth/resend-confirmation-code";
  static const String postAuthForgotPassword = "auth/forgot-password";
  static const String postAuthVerifyResetCode = "auth/verify-reset-code";
  static const String postAuthResendResetCode = "auth/resend-reset-code";
  static const String postAuthResetPassword = "auth/reset-password";
  static const String postAuthLogout = "auth/logout";

  // Accounts
  static const String accountsMe = "accounts/me";
  static const String deleteAccountsMe = "accounts/me";
  static String deleteAccountsMePassengerById(String id) =>
      "accounts/me/passengers/$id";
  static const String putAccountsMeProfile = "accounts/me/profile";
  static const String accountsMeReferralCode = "accounts/me/referral-code";
  static const String accountsMeRewards = "accounts/me/rewards";
  static String postAccountsMeRewardsByCodeRedeem(String code) => "accounts/me/rewards/${code}/redeem";

  // Stations
  static const String travelStations = "travel/stations";
  static String travelStationsByStationIdNextDepartures(String stationId) => "travel/stations/${stationId}/next-departures";
  static String travelStationsByStationIdDepartures(String stationId) => "travel/stations/${stationId}/departures";

  // Trips
  static const String travelHome = "travel/home";
  static const String travelMeQuickBook = "travel/me/quick-book";
  static const String travelMeFrequentTrips = "travel/me/frequent-trips";
  static const String travelTripsAvailability = "travel/trips/availability";
  static const String travelTripsSearch = "travel/trips/search";
  static const String postTravelTripsSearch = "travel/trips/search";

  // Seats
  static String travelTripRunsByTripRunIdCarriages(String tripRunId) => "travel/trip-runs/${tripRunId}/carriages";
  static String travelTripRunsByTripRunIdCarriagesByCarriageNumberSeats(String tripRunId, String carriageNumber) => "travel/trip-runs/${tripRunId}/carriages/${carriageNumber}/seats";
  static String postTravelTripRunsByTripRunIdSeatHolds(String tripRunId) => "travel/trip-runs/${tripRunId}/seat-holds";
  static String deleteTravelTripRunsByTripRunIdSeatHoldsByHoldId(String tripRunId, String holdId) => "travel/trip-runs/${tripRunId}/seat-holds/${holdId}";

  // Bookings
  static const String getTravelMePassengers = "travel/me/passengers";
  static const String postTravelMePassengers = "travel/me/passengers";
  static const String travelRulesBookingTerms = "travel/rules/booking-terms";
  static const String postTravelBookings = "travel/bookings";
  static String travelBookingsByReference(String reference) => "travel/bookings/${reference}";
  static String travelBookingsByReferenceReturnSuggestion(String reference) => "travel/bookings/${reference}/return-suggestion";

  // Tickets
  static const String ticketsBookings = "tickets/bookings";
  static const String ticketsMeFines = "tickets/me/fines";
  static String ticketsTicketsByTicketId(String ticketId) => "tickets/$ticketId";
  static String ticketsByTicketIdCancelPreview(String ticketId) => "tickets/${ticketId}/cancel-preview";
  static String postTicketsByTicketIdCancel(String ticketId) => "tickets/${ticketId}/cancel";
  static String getTicketsTicketsByTicketIdRating(String ticketId) => "tickets/$ticketId/rating";
  static String postTicketsTicketsByTicketIdRating(String ticketId) => "tickets/$ticketId/rating";
  static String postTicketsTicketsByTicketIdShareLink(String ticketId) => "tickets/$ticketId/share-link";
  static String ticketsTicketsSharedByToken(String token) => "tickets/shared/$token";
  static String putTicketsTicketsByTicketIdSeat(String ticketId) => "tickets/$ticketId/seat";
  static String postTicketsTripRunsByTripRunIdSeatAlerts(String tripRunId) => "tickets/trip-runs/${tripRunId}/seat-alerts";
  static String deleteTicketsTripRunsByTripRunIdSeatAlerts(String tripRunId) => "tickets/trip-runs/${tripRunId}/seat-alerts";

  // Tracking
  static String tripRunsByTripRunIdTracking(String tripRunId) => "trip-runs/${tripRunId}/tracking";
  static String postTripRunsByTripRunIdTrackingLocation(String tripRunId) => "trip-runs/${tripRunId}/tracking/location";
  static String postTripRunsByTripRunIdTrackingReport(String tripRunId) => "trip-runs/${tripRunId}/tracking/report";

  // Notifications
  static const String notifications = "notifications";
  static String postNotificationsByIdRead(String id) => "notifications/${id}/read";
  static const String postNotificationsReadAll = "notifications/read-all";

  // Support
  static const String getSupportComplaints = "support/complaints";
  static const String postSupportComplaints = "support/complaints";
}
