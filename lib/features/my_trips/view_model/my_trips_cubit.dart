import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';
import 'package:egyptianrailways/features/my_trips/view_model/my_trips_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyTripsCubit extends Cubit<MyTripsState> {
  MyTripsCubit({required this.repository})
      : super(const MyTripsState(isLoading: true)) {
    repository.dataRevision.addListener(_onRepositoryInvalidated);
  }

  final TicketsRepository repository;

  void _onRepositoryInvalidated() {
    if (!isClosed) {
      loadTrips();
    }
  }

  @override
  Future<void> close() {
    repository.dataRevision.removeListener(_onRepositoryInvalidated);
    return super.close();
  }

  Future<void> loadTrips({bool forceRefresh = false}) async {
    if (isClosed) return;
    final hasExisting = state.upcomingTrips.isNotEmpty ||
        state.pastTrips.isNotEmpty ||
        state.cancelledTrips.isNotEmpty;

    emit(
      state.copyWith(
        isLoading: forceRefresh || !hasExisting,
        clearError: true,
      ),
    );

    try {
      final categorizedFuture =
          repository.getAllCategorizedBookings(forceRefresh: forceRefresh);
      final finesFuture = _safeGetFines(forceRefresh: forceRefresh);

      final categorized = await categorizedFuture;
      final fines = await finesFuture;
      if (isClosed) return;

      final upcoming = <MyTripModel>[];
      final past = <MyTripModel>[];
      final cancelled = <MyTripModel>[];
      final seenKeys = <String>{};
      BookingSummaryModel? firstUpcomingBooking;

      void addFromBooking(
        BookingSummaryModel booking, {
        required TripBookingStatus? forcedCategory,
      }) {
        final dep = booking.departure;
        final arr = booking.arrival;
        final dateLabel =
            dep != null ? TicketsRepository.formatArabicDate(dep) : '';
        final depHm = dep != null ? TicketsRepository.formatHm(dep) : null;
        final arrHm = arr != null ? TicketsRepository.formatHm(arr) : null;

        final tickets = booking.tickets;
        if (tickets.isEmpty) {
          final key = 'ref_${booking.reference}';
          if (!seenKeys.add(key)) return;
          final mapped = TicketsRepository.mapTicketStatus(booking.status);
          final status = _resolveCategoryStatus(mapped, forcedCategory);
          final model = MyTripModel(
            id: booking.reference,
            bookingReference: booking.reference,
            tripRunId: booking.tripRunId,
            fromStation: booking.fromStation,
            toStation: booking.toStation,
            trainNumber: booking.trainNumber,
            dateLabel: dateLabel,
            departureTime: depHm,
            arrivalTime: arrHm,
            departureDateTime: dep,
            arrivalDateTime: arr,
            carNumber: '-',
            seatNumber: '-',
            status: status,
            cancellationReason: status == TripBookingStatus.autoCancelled
                ? AppStrings.autoCancelled
                : null,
          );
          _bucketTrip(
            model,
            upcoming,
            past,
            cancelled,
            () => firstUpcomingBooking ??= booking,
          );
          return;
        }

        for (final ticket in tickets) {
          final key = ticket.ticketId.isNotEmpty
              ? ticket.ticketId
              : '${booking.reference}_${ticket.carriageNumber}_${ticket.seatNumber}';
          if (!seenKeys.add(key)) continue;

          final effectiveStatus =
              ticket.status.isNotEmpty ? ticket.status : booking.status;
          final mapped = TicketsRepository.mapTicketStatus(effectiveStatus);
          final status = _resolveCategoryStatus(mapped, forcedCategory);
          final model = MyTripModel(
            id: key,
            ticketId: ticket.ticketId,
            bookingReference: booking.reference,
            tripRunId: booking.tripRunId,
            fromStation: booking.fromStation,
            toStation: booking.toStation,
            trainNumber: booking.trainNumber,
            dateLabel: dateLabel,
            departureTime: depHm,
            arrivalTime: arrHm,
            departureDateTime: dep,
            arrivalDateTime: arr,
            carNumber: '${ticket.carriageNumber}',
            seatNumber: '${ticket.seatNumber}',
            status: status,
            cancellationReason: status == TripBookingStatus.autoCancelled
                ? AppStrings.autoCancelled
                : null,
          );
          _bucketTrip(
            model,
            upcoming,
            past,
            cancelled,
            () => firstUpcomingBooking ??= booking,
          );
        }
      }

      for (final b in categorized.upcoming) {
        addFromBooking(b, forcedCategory: TripBookingStatus.pendingActivation);
      }
      for (final b in categorized.past) {
        addFromBooking(b, forcedCategory: TripBookingStatus.completed);
      }
      for (final b in categorized.cancelled) {
        addFromBooking(b, forcedCategory: TripBookingStatus.cancelled);
      }

      upcoming.sort((a, b) {
        if (a.departureDateTime == null || b.departureDateTime == null) return 0;
        return a.departureDateTime!.compareTo(b.departureDateTime!);
      });
      past.sort((a, b) {
        if (a.departureDateTime == null || b.departureDateTime == null) return 0;
        return b.departureDateTime!.compareTo(a.departureDateTime!);
      });
      cancelled.sort((a, b) {
        if (a.departureDateTime == null || b.departureDateTime == null) return 0;
        return b.departureDateTime!.compareTo(a.departureDateTime!);
      });

      final ratedPast = await _hydratePastRatings(past);
      if (isClosed) return;

      ReturnTripSuggestionModel? suggestion;
      if (firstUpcomingBooking != null) {
        suggestion =
            await repository.resolveReturnSuggestion(firstUpcomingBooking!);
      }
      if (isClosed) return;

      String? fineMsg;
      if (fines.isNotEmpty) {
        final totalFine =
            fines.fold<double>(0, (sum, item) => sum + item.amount);
        if (totalFine > 0) {
          final amountStr = totalFine == totalFine.roundToDouble()
              ? '${totalFine.toInt()}'
              : totalFine.toStringAsFixed(2);
          fineMsg = AppStrings.outstandingFineMessage(amountStr);
        }
      }

      emit(
        state.copyWith(
          upcomingTrips: upcoming,
          pastTrips: ratedPast,
          cancelledTrips: cancelled,
          returnSuggestion: suggestion,
          clearReturnSuggestion: suggestion == null,
          fineMessage: fineMsg,
          clearFineMessage: fineMsg == null,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  TripBookingStatus _resolveCategoryStatus(
    TripBookingStatus mapped,
    TripBookingStatus? forcedCategory,
  ) {
    if (forcedCategory == null) return mapped;
    switch (forcedCategory) {
      case TripBookingStatus.pendingActivation:
      case TripBookingStatus.activated:
        if (mapped == TripBookingStatus.activated) {
          return TripBookingStatus.activated;
        }
        return TripBookingStatus.pendingActivation;
      case TripBookingStatus.completed:
        return TripBookingStatus.completed;
      case TripBookingStatus.autoCancelled:
      case TripBookingStatus.cancelled:
        if (mapped == TripBookingStatus.autoCancelled) {
          return TripBookingStatus.autoCancelled;
        }
        return TripBookingStatus.cancelled;
    }
  }

  void _bucketTrip(
    MyTripModel model,
    List<MyTripModel> upcoming,
    List<MyTripModel> past,
    List<MyTripModel> cancelled,
    void Function() markFirstUpcoming,
  ) {
    switch (model.status) {
      case TripBookingStatus.pendingActivation:
      case TripBookingStatus.activated:
        upcoming.add(model);
        markFirstUpcoming();
        break;
      case TripBookingStatus.completed:
        past.add(model);
        break;
      case TripBookingStatus.autoCancelled:
      case TripBookingStatus.cancelled:
        cancelled.add(model);
        break;
    }
  }

  Future<List<MyTripModel>> _hydratePastRatings(List<MyTripModel> past) async {
    if (past.isEmpty) return past;
    return Future.wait(
      past.map((trip) async {
        if (trip.ticketId.isEmpty) return trip;
        final stars = await repository.getTicketRating(trip.ticketId);
        return stars != null ? trip.copyWith(rating: stars) : trip;
      }),
    );
  }

  Future<List<FineModel>> _safeGetFines({required bool forceRefresh}) async {
    try {
      return await repository.getFines(forceRefresh: forceRefresh);
    } catch (_) {
      return const [];
    }
  }

  void markTripRated(String tripId, int rating) {
    if (isClosed) return;
    emit(
      state.copyWith(
        pastTrips: [
          for (final item in state.pastTrips)
            item.id == tripId ? item.copyWith(rating: rating) : item,
        ],
      ),
    );
  }
}
