import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/results/data/results_repository.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/results/view_model/results_state.dart';
import 'package:egyptianrailways/features/seat_selection/data/seat_selection_repository.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit(
    this._repository, {
    SeatSelectionRepository? seatSelectionRepository,
  })  : _seatSelectionRepository = seatSelectionRepository,
        super(const ResultsInitial());

  final ResultsRepository _repository;
  final SeatSelectionRepository? _seatSelectionRepository;

  Future<void> searchTrips({
    required ResultsArgs args,
    DateTime? overrideDate,
  }) async {
    if (isClosed) return;
    emit(const ResultsLoading());

    try {
      final trains = await _repository.searchTrips(
        fromStation: args.fromStation,
        toStation: args.toStation,
        departureDate: overrideDate ?? args.departureDate,
        returnDate: args.returnDate,
        isRoundTrip: args.isRoundTrip,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      final notified = trains
          .where((t) => t.isAlertSubscribed)
          .map((t) => _alertKey(t))
          .toSet();

      emit(
        ResultsLoaded(
          trains: trains,
          notifiedIds: notified,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(ResultsError(message: ApiErrorHandler.parseError(error)));
      }
    }
  }

  String _alertKey(TrainResultModel train) =>
      train.tripRunId.isNotEmpty ? train.tripRunId : train.trainNumber;

  Future<void> toggleSeatAlert(TrainResultModel train) async {
    final current = state;
    if (current is! ResultsLoaded || isClosed) return;

    final key = _alertKey(train);
    if (current.alertLoadingIds.contains(key)) return;

    final isCurrentlyNotified = current.notifiedIds.contains(key);
    final nextLoading = Set<String>.from(current.alertLoadingIds)..add(key);

    emit(
      current.copyWith(
        alertLoadingIds: nextLoading,
        clearActionError: true,
      ),
    );

    try {
      if (isCurrentlyNotified) {
        await _repository.unsubscribeSeatAlert(key);
      } else {
        await _repository.subscribeSeatAlert(key);
      }
      if (isClosed) return;

      final latest = state;
      if (latest is! ResultsLoaded) return;

      final updatedNotified = Set<String>.from(latest.notifiedIds);
      if (isCurrentlyNotified) {
        updatedNotified.remove(key);
      } else {
        updatedNotified.add(key);
      }
      final updatedLoading = Set<String>.from(latest.alertLoadingIds)
        ..remove(key);

      emit(
        latest.copyWith(
          notifiedIds: updatedNotified,
          alertLoadingIds: updatedLoading,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final latest = state;
      if (latest is! ResultsLoaded) return;

      final updatedLoading = Set<String>.from(latest.alertLoadingIds)
        ..remove(key);
      emit(
        latest.copyWith(
          alertLoadingIds: updatedLoading,
          actionErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  void clearActionError() {
    final current = state;
    if (current is ResultsLoaded && current.actionErrorMessage != null) {
      emit(current.copyWith(clearActionError: true));
    }
  }

  void clearConfirmedBooking() {
    final current = state;
    if (current is ResultsLoaded &&
        (current.confirmedBooking != null || current.bookedTrain != null)) {
      emit(current.copyWith(clearConfirmedBooking: true));
    }
  }

  Future<void> quickBookTrain({
    required TrainResultModel train,
    required ResultsArgs args,
    required PassengerModel passenger,
  }) async {
    final current = state;
    final seatRepo = _seatSelectionRepository;
    if (current is! ResultsLoaded ||
        current.isQuickBooking ||
        seatRepo == null ||
        isClosed) {
      return;
    }

    emit(
      current.copyWith(
        isQuickBooking: true,
        clearActionError: true,
        clearConfirmedBooking: true,
      ),
    );

    try {
      final carriages = await seatRepo.getCarriages(
        tripRunId: train.tripRunId,
        fromStation: args.fromStation,
        toStation: args.toStation,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      SeatModel? selectedSeat;
      for (final carriage in carriages) {
        final seats = await seatRepo.getCarriageSeats(
          tripRunId: train.tripRunId,
          carriageNumber: carriage.carriageNumber,
          fromStation: args.fromStation,
          toStation: args.toStation,
          fromStationId: args.fromStationId,
          toStationId: args.toStationId,
        );
        if (isClosed) return;

        for (final seat in seats) {
          if (!seat.isBooked && seat.seatId.isNotEmpty) {
            selectedSeat = seat;
            break;
          }
        }
        if (selectedSeat != null) break;
      }

      if (selectedSeat == null) {
        final latest = state;
        if (latest is ResultsLoaded && !isClosed) {
          emit(
            latest.copyWith(
              isQuickBooking: false,
              actionErrorMessage: 'لا توجد مقاعد متاحة في هذا القطار',
            ),
          );
        }
        return;
      }

      final terms = await seatRepo.getBookingTerms();
      if (isClosed) return;

      final result = await seatRepo.bookSeat(
        tripRunId: train.tripRunId,
        seatId: selectedSeat.seatId,
        fromStation: args.fromStation,
        toStation: args.toStation,
        passenger: passenger,
        termsVersion: terms.version,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      final latest = state;
      if (latest is! ResultsLoaded) return;
      emit(
        latest.copyWith(
          isQuickBooking: false,
          confirmedBooking: result,
          bookedTrain: train,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final latest = state;
      if (latest is! ResultsLoaded) return;
      emit(
        latest.copyWith(
          isQuickBooking: false,
          actionErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }
}
