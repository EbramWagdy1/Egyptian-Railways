import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/seat_selection/data/seat_selection_repository.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:egyptianrailways/features/seat_selection/view_model/seat_selection_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SeatSelectionCubit extends Cubit<SeatSelectionState> {
  SeatSelectionCubit(this._repository) : super(const SeatSelectionInitial());

  final SeatSelectionRepository _repository;
  final Map<int, List<SeatModel>> _seatsCache = {};
  SeatSelectionArgs? _args;

  Future<void> loadInitial(SeatSelectionArgs args) async {
    if (isClosed) return;
    _args = args;
    _seatsCache.clear();
    emit(const SeatSelectionLoading());

    try {
      final carriages = await _repository.getCarriages(
        tripRunId: args.train.tripRunId,
        fromStation: args.fromStation,
        toStation: args.toStation,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      if (carriages.isEmpty) {
        emit(
          const SeatSelectionLoaded(
            carriages: [],
            selectedCarriage: 1,
            seats: [],
          ),
        );
        return;
      }

      final firstCarriage = carriages.first.carriageNumber;
      final seats = await _repository.getCarriageSeats(
        tripRunId: args.train.tripRunId,
        carriageNumber: firstCarriage,
        fromStation: args.fromStation,
        toStation: args.toStation,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      _seatsCache[firstCarriage] = seats;
      emit(
        SeatSelectionLoaded(
          carriages: carriages,
          selectedCarriage: firstCarriage,
          seats: seats,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(SeatSelectionError(message: ApiErrorHandler.parseError(error)));
      }
    }
  }

  Future<void> selectCarriage(int carriageNumber) async {
    final current = state;
    final args = _args;
    if (current is! SeatSelectionLoaded || args == null || isClosed) return;

    final cachedSeats = _seatsCache[carriageNumber];
    if (cachedSeats != null) {
      emit(
        current.copyWith(
          selectedCarriage: carriageNumber,
          seats: cachedSeats,
          isLoadingSeats: false,
          clearSeatsError: true,
        ),
      );
      return;
    }

    emit(
      current.copyWith(
        selectedCarriage: carriageNumber,
        isLoadingSeats: true,
        clearSeatsError: true,
      ),
    );

    try {
      final seats = await _repository.getCarriageSeats(
        tripRunId: args.train.tripRunId,
        carriageNumber: carriageNumber,
        fromStation: args.fromStation,
        toStation: args.toStation,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      _seatsCache[carriageNumber] = seats;
      final latest = state;
      if (latest is! SeatSelectionLoaded) return;
      emit(
        latest.copyWith(
          selectedCarriage: carriageNumber,
          seats: seats,
          isLoadingSeats: false,
          clearSeatsError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final latest = state;
      if (latest is! SeatSelectionLoaded) return;
      emit(
        latest.copyWith(
          isLoadingSeats: false,
          seatsErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  Future<void> confirmBooking({
    required SeatModel seat,
    required PassengerModel passenger,
    required String termsVersion,
  }) async {
    final current = state;
    final args = _args;
    if (current is! SeatSelectionLoaded ||
        args == null ||
        current.isBooking ||
        isClosed) {
      return;
    }

    emit(
      current.copyWith(
        isBooking: true,
        clearBookingError: true,
        clearConfirmedBooking: true,
      ),
    );

    try {
      final result = await _repository.bookSeat(
        tripRunId: args.train.tripRunId,
        seatId: seat.seatId,
        fromStation: args.fromStation,
        toStation: args.toStation,
        passenger: passenger,
        termsVersion: termsVersion,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      final latest = state;
      if (latest is! SeatSelectionLoaded) return;
      getIt<HomeCubit>().loadHome(isRefresh: true);
      emit(
        latest.copyWith(
          isBooking: false,
          confirmedBooking: result,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final latest = state;
      if (latest is! SeatSelectionLoaded) return;
      emit(
        latest.copyWith(
          isBooking: false,
          bookingErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  void clearConfirmedBooking() {
    final current = state;
    if (current is SeatSelectionLoaded && current.confirmedBooking != null) {
      emit(current.copyWith(clearConfirmedBooking: true));
    }
  }

  void clearBookingError() {
    final current = state;
    if (current is SeatSelectionLoaded && current.bookingErrorMessage != null) {
      emit(current.copyWith(clearBookingError: true));
    }
  }
}
