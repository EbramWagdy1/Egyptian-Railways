import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';
import 'package:flutter/foundation.dart';

class TicketsRepository {
  TicketsRepository({
    required this.apiClient,
    required this.homeRepository,
  });

  final ApiClient apiClient;
  final HomeRepository homeRepository;

  final ValueNotifier<int> dataRevision = ValueNotifier<int>(0);
  final Map<String, List<BookingSummaryModel>> _cachedBookingsByStatus = {};
  final Map<String, Future<List<BookingSummaryModel>>> _inFlightBookings = {};
  List<FineModel>? _cachedFines;

  void clearCache({bool notify = true}) {
    _cachedBookingsByStatus.clear();
    _inFlightBookings.clear();
    _cachedFines = null;
    if (notify) {
      dataRevision.value++;
    }
  }

  Map<String, dynamic> _ensureSuccess(Response<dynamic> response) {
    final data = response.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['isSuccess'] == false) {
        final msg = ApiErrorHandler.extractServerMessage(map) ??
            AppStrings.unexpectedError;
        throw ApiException(message: msg, statusCode: response.statusCode);
      }
      return map;
    }
    return const {};
  }

  Future<List<BookingSummaryModel>> getBookings({
    String status = 'upcoming',
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    final normalizedStatus =
        status.trim().isEmpty ? 'upcoming' : status.trim().toLowerCase();
    if (!forceRefresh &&
        page == 1 &&
        _cachedBookingsByStatus.containsKey(normalizedStatus)) {
      return _cachedBookingsByStatus[normalizedStatus]!;
    }

    if (!forceRefresh &&
        page == 1 &&
        _inFlightBookings.containsKey(normalizedStatus)) {
      return _inFlightBookings[normalizedStatus]!;
    }

    Future<List<BookingSummaryModel>> performFetch() async {
      final response = await apiClient.dio.get(
        ApiEndpoint.ticketsBookings,
        queryParameters: {
          'status': normalizedStatus,
          'page': page,
          'pageSize': pageSize,
        },
      );
      final map = _ensureSuccess(response);
      final data = map['data'];
      List<dynamic> rawItems = const [];
      if (data is Map && data['items'] is List) {
        rawItems = data['items'] as List<dynamic>;
      } else if (data is List) {
        rawItems = data;
      }

      final bookings = rawItems
          .whereType<Map>()
          .map(
            (e) => BookingSummaryModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();

      if (page == 1) {
        _cachedBookingsByStatus[normalizedStatus] = bookings;
      }
      return bookings;
    }

    if (page == 1) {
      final future = performFetch();
      _inFlightBookings[normalizedStatus] = future;
      try {
        return await future;
      } finally {
        if (identical(_inFlightBookings[normalizedStatus], future)) {
          _inFlightBookings.remove(normalizedStatus);
        }
      }
    }

    return performFetch();
  }

  Future<
      ({
        List<BookingSummaryModel> upcoming,
        List<BookingSummaryModel> past,
        List<BookingSummaryModel> cancelled,
      })> getAllCategorizedBookings({
    bool forceRefresh = false,
  }) async {
    Object? firstError;
    var anySuccess = false;

    Future<List<BookingSummaryModel>> tryStatus(String status) async {
      try {
        final items =
            await getBookings(status: status, forceRefresh: forceRefresh);
        anySuccess = true;
        return items;
      } catch (e) {
        firstError ??= e;
        return const [];
      }
    }

    final results = await Future.wait([
      tryStatus('upcoming'),
      tryStatus('completed'),
      tryStatus('cancelled'),
    ]);

    if (!anySuccess && firstError != null) {
      Error.throwWithStackTrace(firstError!, StackTrace.current);
    }

    return (
      upcoming: results[0],
      past: results[1],
      cancelled: results[2],
    );
  }

  Future<List<FineModel>> getFines({
    String status = 'outstanding',
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && status == 'outstanding' && _cachedFines != null) {
      return _cachedFines!;
    }

    final response = await apiClient.dio.get(
      ApiEndpoint.ticketsMeFines,
      queryParameters: {'status': status},
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    final fines = data
        .whereType<Map>()
        .map((e) => FineModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    if (status == 'outstanding') {
      _cachedFines = fines;
    }
    return fines;
  }

  Future<List<BookedTripModel>> getUpcomingBookedTrips({
    bool forceRefresh = false,
  }) async {
    final bookings = await getBookings(
      status: 'upcoming',
      forceRefresh: forceRefresh,
    );

    final entries = <({DateTime? dep, BookedTripModel trip})>[];
    final now = DateTime.now();

    for (final booking in bookings) {
      final dep = booking.departure;
      final isPast = dep != null &&
          dep.isBefore(now.subtract(const Duration(hours: 2)));
      for (final ticket in booking.tickets) {
        final effectiveStatus =
            ticket.status.isNotEmpty ? ticket.status : booking.status;
        final mappedStatus = mapTicketStatus(effectiveStatus);
        final isUpcoming = (mappedStatus == TripBookingStatus.pendingActivation ||
                mappedStatus == TripBookingStatus.activated) &&
            !isPast;
        if (!isUpcoming) continue;

        entries.add((
          dep: dep,
          trip: BookedTripModel(
            trainNumber: booking.trainNumber,
            statusLabel: mappedStatus == TripBookingStatus.activated
                ? AppStrings.activated
                : AppStrings.pendingActivation,
            departureTime: dep != null ? _formatHm(dep) : '--:--',
            arrivalTime:
                booking.arrival != null ? _formatHm(booking.arrival!) : '--:--',
            fromStation: booking.fromStation,
            platform: '3',
            toStation: booking.toStation,
            carNumber: '${ticket.carriageNumber}',
            seatNumber: '${ticket.seatNumber}',
            startsIn: _formatStartsIn(dep),
            ticketId: ticket.ticketId,
            bookingReference: booking.reference,
          ),
        ));
      }
    }

    entries.sort((a, b) {
      if (a.dep == null && b.dep == null) return 0;
      if (a.dep == null) return 1;
      if (b.dep == null) return -1;
      return a.dep!.compareTo(b.dep!);
    });
    return entries.map((e) => e.trip).toList();
  }

  Future<TicketDetailsModel> getTicketDetails(
    String ticketId, {
    String? fallbackArrivalTime,
    String? fallbackPlatform,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoint.ticketsTicketsByTicketId(ticketId),
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return TicketDetailsModel.fromTicketDetailsDto(
      Map<String, dynamic>.from(data),
      fallbackArrivalTime: fallbackArrivalTime,
      fallbackPlatform: fallbackPlatform,
    );
  }

  Future<int?> getTicketRating(String ticketId) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoint.getTicketsTicketsByTicketIdRating(ticketId),
      );
      final map = _ensureSuccess(response);
      final data = map['data'];
      if (data is Map && data['stars'] != null) {
        return data['stars'] is int
            ? data['stars'] as int
            : int.tryParse(data['stars'].toString());
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<TicketCancelPreviewModel> getCancelPreview(String ticketId) async {
    final response = await apiClient.dio.get(
      ApiEndpoint.ticketsByTicketIdCancelPreview(ticketId),
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return TicketCancelPreviewModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<TicketCancellationResultModel> cancelTicket(String ticketId) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTicketsByTicketIdCancel(ticketId),
    );
    final map = _ensureSuccess(response);
    clearCache();
    final data = map['data'];
    if (data is Map) {
      return TicketCancellationResultModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    }
    return const TicketCancellationResultModel();
  }

  Future<String?> createShareLink(String ticketId) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTicketsTicketsByTicketIdShareLink(ticketId),
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is Map) {
      final url = data['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  Future<void> submitTicketRating({
    required String ticketId,
    required int stars,
    List<String> tags = const [],
    String? comment,
  }) async {
    final trimmedComment = comment?.trim() ?? '';
    await apiClient.dio
        .post(
          ApiEndpoint.postTicketsTicketsByTicketIdRating(ticketId),
          data: {
            'stars': stars,
            'tags': tags,
            if (trimmedComment.isNotEmpty) 'comment': trimmedComment,
          },
        )
        .then(_ensureSuccess);
    clearCache();
  }

  Future<ReturnTripSuggestionModel?> resolveReturnSuggestion(
    BookingSummaryModel booking,
  ) async {
    String? fromId = booking.returnFromStationId;
    String? toId = booking.returnToStationId;
    DateTime? depDate = booking.returnSuggestedDeparture;

    if ((fromId == null || toId == null || depDate == null) &&
        booking.reference.isNotEmpty) {
      try {
        final response = await apiClient.dio.get(
          ApiEndpoint.travelBookingsByReferenceReturnSuggestion(
            booking.reference,
          ),
        );
        if (response.statusCode != 204 && response.data is Map) {
          final map = _ensureSuccess(response);
          final data = map['data'];
          if (data is Map) {
            fromId = data['fromStationId']?.toString();
            toId = data['toStationId']?.toString();
            depDate = data['departure'] != null
                ? DateTime.tryParse(data['departure'].toString())?.toLocal()
                : null;
          }
        }
      } catch (_) {
        // Optional suggestion endpoint; ignore failures gracefully.
      }
    }

    if (depDate == null) return null;

    var fromName = booking.toStation;
    var toName = booking.fromStation;
    if (fromId != null && toId != null) {
      try {
        final stations = await homeRepository.getStations();
        for (final st in stations) {
          if (st.id == fromId) fromName = st.shortName;
          if (st.id == toId) toName = st.shortName;
        }
      } catch (_) {
        // Fallback to reversed booking stations.
      }
    }

    return ReturnTripSuggestionModel(
      fromStation: fromName,
      toStation: toName,
      dateLabel: formatArabicDate(depDate),
      suggestedDate: depDate,
      fromStationId: fromId,
      toStationId: toId,
    );
  }

  static TripBookingStatus mapTicketStatus(String raw) {
    final normalized = raw.trim().toLowerCase().replaceAll('_', '');
    if (normalized.contains('autocancel') || normalized.contains('expired')) {
      return TripBookingStatus.autoCancelled;
    }
    if (normalized.contains('cancel') || normalized.contains('refund')) {
      return TripBookingStatus.cancelled;
    }
    if (normalized.contains('complete') || normalized == 'used') {
      return TripBookingStatus.completed;
    }
    if (normalized.contains('pending') ||
        normalized.contains('unactivat') ||
        normalized.contains('awaiting')) {
      return TripBookingStatus.pendingActivation;
    }
    if (normalized == 'activated' ||
        normalized == 'active' ||
        normalized == 'checked' ||
        normalized == 'checkedin') {
      return TripBookingStatus.activated;
    }
    return TripBookingStatus.pendingActivation;
  }

  static const List<String> _arabicWeekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _arabicMonths = [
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

  static String formatHm(DateTime dt) => _formatHm(dt);

  static String _formatHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatArabicDate(DateTime dt) {
    final weekday = _arabicWeekdays[dt.weekday - 1];
    final month = _arabicMonths[dt.month - 1];
    return '$weekday ${dt.day} $month';
  }

  static String _formatStartsIn(DateTime? startsAt) {
    if (startsAt == null) return '';
    final diff = startsAt.difference(DateTime.now());
    if (diff.isNegative) return 'انطلق';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    if (days > 0) {
      return hours > 0 ? '$days ي $hours س' : '$days ي';
    }
    if (hours > 0) {
      return mins > 0 ? '$hours س $mins د' : '$hours س';
    }
    return '$mins د';
  }
}
