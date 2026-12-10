import 'dart:async';

import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/live_tracking/data/live_tracking_repository.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_state.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LiveTrackingCubit extends Cubit<LiveTrackingState> {
  LiveTrackingCubit({
    required this.trackingRepository,
    required this.ticketsRepository,
  }) : super(const LiveTrackingState(isLoading: true)) {
    ticketsRepository.dataRevision.addListener(_onBookingsChanged);
  }

  final LiveTrackingRepository trackingRepository;
  final TicketsRepository ticketsRepository;

  Timer? _pollingTimer;
  LiveTrackingModel? _baseTracking;
  final Map<String, _ManualReportOverride> _manualOverrides = {};

  void _onBookingsChanged() {
    if (!isClosed) {
      loadBookedTrains(forceRefresh: true);
    }
  }

  @override
  Future<void> close() async {
    ticketsRepository.dataRevision.removeListener(_onBookingsChanged);
    _pollingTimer?.cancel();
    return super.close();
  }

  void clearFeedback() {
    if (!isClosed && state.feedbackMessage != null) {
      emit(state.copyWith(clearFeedback: true));
    }
  }

  Future<void> loadBookedTrains({
    bool forceRefresh = false,
    String? preferredTripRunId,
  }) async {
    if (isClosed) return;
    emit(
      state.copyWith(
        isLoading: forceRefresh || state.bookedTrains.isEmpty,
        clearError: true,
      ),
    );

    try {
      final bookings = await ticketsRepository.getBookings(
        status: 'upcoming',
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;

      final uniqueByTripRun = <String, TrackableTrainModel>{};
      for (final booking in bookings) {
        if (booking.tripRunId.trim().isEmpty) continue;
        final candidate = TrackableTrainModel.fromBooking(booking);
        final existing = uniqueByTripRun[booking.tripRunId];
        if (existing == null || (!existing.isActivated && candidate.isActivated)) {
          uniqueByTripRun[booking.tripRunId] = candidate;
        }
      }

      final trains = uniqueByTripRun.values.toList()
        ..sort((a, b) {
          if (a.isLikelyOnTrain != b.isLikelyOnTrain) {
            return a.isLikelyOnTrain ? -1 : 1;
          }
          if (a.departure == null && b.departure == null) return 0;
          if (a.departure == null) return 1;
          if (b.departure == null) return -1;
          return a.departure!.compareTo(b.departure!);
        });

      if (trains.isEmpty) {
        _pollingTimer?.cancel();
        if (isClosed) return;
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingTracking: false,
            bookedTrains: const [],
            clearTracking: true,
          ),
        );
        return;
      }

      final targetTripRunId = _resolveSelectedTripRunId(
        trains,
        preferredTripRunId ?? state.selectedTripRunId,
      );

      emit(
        state.copyWith(
          isLoading: false,
          bookedTrains: trains,
          selectedTripRunId: targetTripRunId,
        ),
      );

      await fetchTrackingForSelectedTrain();
      _startPolling();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.parseError(e),
        ),
      );
    }
  }

  String _resolveSelectedTripRunId(
    List<TrackableTrainModel> trains,
    String? candidateId,
  ) {
    if (candidateId != null &&
        trains.any((t) => t.tripRunId == candidateId)) {
      return candidateId;
    }
    return trains.first.tripRunId;
  }

  Future<void> selectTrain(String tripRunId) async {
    if (isClosed || tripRunId == state.selectedTripRunId) return;
    emit(
      state.copyWith(
        selectedTripRunId: tripRunId,
        isLoadingTracking: true,
        clearError: true,
        clearTracking: true,
      ),
    );
    await fetchTrackingForSelectedTrain();
  }

  Future<void> fetchTrackingForSelectedTrain({bool silent = false}) async {
    final selected = state.selectedTrain;
    if (isClosed || selected == null) return;

    if (!silent) {
      emit(
        state.copyWith(
          isLoadingTracking: true,
          clearError: true,
        ),
      );
    }

    try {
      final rawTracking = await trackingRepository.getTripTracking(
        selected.tripRunId,
        fallbackTrainNumber: selected.trainNumber,
      );
      var tracking = rawTracking.sliceToBookingSegment(
        fromStation: selected.fromStation,
        toStation: selected.toStation,
      );
      _baseTracking = tracking;
      final override = _manualOverrides[selected.tripRunId];
      if (override != null) {
        tracking = tracking.applyManualReport(
          stationId: override.stationId,
          stationName: override.stationName,
          status: override.status,
          delayMinutes: override.delayMinutes,
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingTracking: false,
          tracking: tracking,
          clearError: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      if (silent && state.tracking != null) return;
      emit(
        state.copyWith(
          isLoadingTracking: false,
          errorMessage: ApiErrorHandler.parseError(e),
        ),
      );
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => fetchTrackingForSelectedTrain(silent: true),
    );
  }

  Future<bool> submitManualReport({
    String? stationId,
    String? stationName,
    required String status,
    int? delayMinutes,
    String? note,
  }) async {
    final selected = state.selectedTrain;
    if (isClosed || selected == null || state.isSubmittingLocation) {
      return false;
    }

    emit(state.copyWith(isSubmittingLocation: true, clearFeedback: true));
    try {
      await trackingRepository.sendManualReport(
        tripRunId: selected.tripRunId,
        ticketId: selected.ticketId,
        trainNumber: selected.trainNumber,
        stationId: stationId,
        stationName: stationName,
        status: status,
        delayMinutes: delayMinutes,
        note: note,
      );
      if (isClosed) return false;
      _manualOverrides[selected.tripRunId] = _ManualReportOverride(
        stationId: stationId,
        stationName: stationName,
        status: status,
        delayMinutes: delayMinutes,
      );
      final base = (_baseTracking?.tripRunId == selected.tripRunId)
          ? _baseTracking
          : state.tracking;
      final updatedTracking = base?.applyManualReport(
        stationId: stationId,
        stationName: stationName,
        status: status,
        delayMinutes: delayMinutes,
      );
      emit(
        state.copyWith(
          isSubmittingLocation: false,
          tracking: updatedTracking,
          feedbackMessage: AppStrings.reportSentSuccess,
          feedbackIsError: false,
        ),
      );
      return true;
    } catch (e) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          isSubmittingLocation: false,
          feedbackMessage: ApiErrorHandler.parseError(e),
          feedbackIsError: true,
        ),
      );
      return false;
    }
  }
}

class _ManualReportOverride {
  const _ManualReportOverride({
    this.stationId,
    this.stationName,
    required this.status,
    this.delayMinutes,
  });

  final String? stationId;
  final String? stationName;
  final String status;
  final int? delayMinutes;
}
