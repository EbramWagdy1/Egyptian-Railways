import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';

class LiveTrackingState {
  const LiveTrackingState({
    this.isLoading = false,
    this.isLoadingTracking = false,
    this.isSubmittingLocation = false,
    this.bookedTrains = const [],
    this.selectedTripRunId,
    this.tracking,
    this.locationShareMode = LocationShareMode.none,
    this.lastLocationSentAt,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final bool isLoading;
  final bool isLoadingTracking;
  final bool isSubmittingLocation;
  final List<TrackableTrainModel> bookedTrains;
  final String? selectedTripRunId;
  final LiveTrackingModel? tracking;
  final LocationShareMode locationShareMode;
  final DateTime? lastLocationSentAt;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;

  TrackableTrainModel? get selectedTrain {
    if (bookedTrains.isEmpty) return null;
    if (selectedTripRunId != null) {
      for (final train in bookedTrains) {
        if (train.tripRunId == selectedTripRunId) return train;
      }
    }
    return bookedTrains.first;
  }

  bool get isOnTrain {
    if (tracking?.isOnTrain == true) return true;
    return selectedTrain?.isLikelyOnTrain ?? false;
  }

  LiveTrackingState copyWith({
    bool? isLoading,
    bool? isLoadingTracking,
    bool? isSubmittingLocation,
    List<TrackableTrainModel>? bookedTrains,
    String? selectedTripRunId,
    LiveTrackingModel? tracking,
    bool clearTracking = false,
    LocationShareMode? locationShareMode,
    DateTime? lastLocationSentAt,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
  }) {
    return LiveTrackingState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingTracking: isLoadingTracking ?? this.isLoadingTracking,
      isSubmittingLocation: isSubmittingLocation ?? this.isSubmittingLocation,
      bookedTrains: bookedTrains ?? this.bookedTrains,
      selectedTripRunId: selectedTripRunId ?? this.selectedTripRunId,
      tracking: clearTracking ? null : (tracking ?? this.tracking),
      locationShareMode: locationShareMode ?? this.locationShareMode,
      lastLocationSentAt: lastLocationSentAt ?? this.lastLocationSentAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
    );
  }
}
