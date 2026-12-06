import 'dart:async';

import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/live_tracking/data/live_tracking_repository.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_state.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

class LiveTrackingCubit extends Cubit<LiveTrackingState> {
  LiveTrackingCubit({
    required this.trackingRepository,
    required this.ticketsRepository,
  }) : super(const LiveTrackingState(isLoading: true)) {
    ticketsRepository.dataRevision.addListener(_onBookingsChanged);
  }

  final LiveTrackingRepository trackingRepository;
  final TicketsRepository ticketsRepository;

  StreamSubscription<Position>? _positionSubscription;
  Timer? _pollingTimer;
  DateTime? _lastContinuousUploadAt;

  void _onBookingsChanged() {
    if (!isClosed) {
      loadBookedTrains(forceRefresh: true);
    }
  }

  @override
  Future<void> close() async {
    ticketsRepository.dataRevision.removeListener(_onBookingsChanged);
    await _positionSubscription?.cancel();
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
        await stopLocationSharing(silent: true);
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
    if (state.locationShareMode == LocationShareMode.continuous) {
      await stopLocationSharing(silent: true);
    }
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
      final tracking = await trackingRepository.getTripTracking(
        selected.tripRunId,
        fallbackTrainNumber: selected.trainNumber,
      );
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

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!isClosed) {
        emit(
          state.copyWith(
            feedbackMessage: 'من فضلك فعّل خدمة تحديد الموقع (GPS) من إعدادات الجهاز',
            feedbackIsError: true,
          ),
        );
      }
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!isClosed) {
        emit(
          state.copyWith(
            feedbackMessage:
                'يجب السماح للتطبيق بالوصول إلى الموقع لمشاركة موقع القطر',
            feedbackIsError: true,
          ),
        );
      }
      return false;
    }

    return true;
  }

  Future<void> shareLocationOnce() async {
    final selected = state.selectedTrain;
    if (isClosed || selected == null || state.isSubmittingLocation) return;

    emit(state.copyWith(isSubmittingLocation: true, clearFeedback: true));
    try {
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) {
        if (!isClosed) emit(state.copyWith(isSubmittingLocation: false));
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final speedKmh = position.speed > 0 ? position.speed * 3.6 : null;
      await trackingRepository.sendLocationUpdate(
        tripRunId: selected.tripRunId,
        latitude: position.latitude,
        longitude: position.longitude,
        speedKmh: speedKmh,
        accuracyMeters: position.accuracy,
        isContinuous: false,
      );

      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmittingLocation: false,
          locationShareMode:
              state.locationShareMode == LocationShareMode.continuous
                  ? LocationShareMode.continuous
                  : LocationShareMode.once,
          lastLocationSentAt: DateTime.now(),
          feedbackMessage: 'تم إرسال موقعك الحالي بنجاح',
          feedbackIsError: false,
        ),
      );
      await fetchTrackingForSelectedTrain(silent: true);
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmittingLocation: false,
          feedbackMessage: e is ApiException
              ? e.message
              : 'تعذر تحديد أو إرسال الموقع حالياً، حاول مرة أخرى',
          feedbackIsError: true,
        ),
      );
    }
  }

  Future<void> startContinuousLocationSharing() async {
    final selected = state.selectedTrain;
    if (isClosed || selected == null) return;

    if (state.locationShareMode == LocationShareMode.continuous) {
      await stopLocationSharing();
      return;
    }

    emit(state.copyWith(isSubmittingLocation: true, clearFeedback: true));
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) {
      if (!isClosed) emit(state.copyWith(isSubmittingLocation: false));
      return;
    }

    try {
      final initial = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      await _uploadStreamPosition(selected.tripRunId, initial);
    } catch (_) {
      // Stream will still deliver subsequent fixes.
    }

    await _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 150,
      ),
    ).listen(
      (position) {
        final now = DateTime.now();
        if (_lastContinuousUploadAt != null &&
            now.difference(_lastContinuousUploadAt!) <
                const Duration(seconds: 15)) {
          return;
        }
        final activeTripRunId = state.selectedTrain?.tripRunId;
        if (activeTripRunId != null) {
          _uploadStreamPosition(activeTripRunId, position);
        }
      },
      onError: (_) {
        if (!isClosed) {
          emit(
            state.copyWith(
              locationShareMode: LocationShareMode.none,
              feedbackMessage: 'توقفت مشاركة الموقع بسبب تعذر الوصول للـ GPS',
              feedbackIsError: true,
            ),
          );
        }
      },
    );

    if (isClosed) return;
    emit(
      state.copyWith(
        isSubmittingLocation: false,
        locationShareMode: LocationShareMode.continuous,
        feedbackMessage: 'تم تفعيل مشاركة الموقع طوال فترة الرحلة',
        feedbackIsError: false,
      ),
    );
  }

  Future<void> _uploadStreamPosition(
    String tripRunId,
    Position position,
  ) async {
    _lastContinuousUploadAt = DateTime.now();
    try {
      final speedKmh = position.speed > 0 ? position.speed * 3.6 : null;
      await trackingRepository.sendLocationUpdate(
        tripRunId: tripRunId,
        latitude: position.latitude,
        longitude: position.longitude,
        speedKmh: speedKmh,
        accuracyMeters: position.accuracy,
        isContinuous: true,
      );
      if (!isClosed) {
        emit(state.copyWith(lastLocationSentAt: DateTime.now()));
      }
    } catch (_) {
      // Keep stream alive; next update will retry.
    }
  }

  Future<void> stopLocationSharing({bool silent = false}) async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _lastContinuousUploadAt = null;
    if (isClosed) return;
    emit(
      state.copyWith(
        locationShareMode: LocationShareMode.none,
        feedbackMessage: silent ? null : 'تم إيقاف مشاركة الموقع التلقائية',
        feedbackIsError: false,
        clearFeedback: silent,
      ),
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
        stationId: stationId,
        stationName: stationName,
        status: status,
        delayMinutes: delayMinutes,
        note: note,
      );
      if (isClosed) return false;
      emit(
        state.copyWith(
          isSubmittingLocation: false,
          feedbackMessage: 'تم إرسال البلاغ بنجاح، شكراً لمساهمتك',
          feedbackIsError: false,
        ),
      );
      await fetchTrackingForSelectedTrain(silent: true);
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
