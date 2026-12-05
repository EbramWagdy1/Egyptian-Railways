import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';

class MyTripsState {
  const MyTripsState({
    this.upcomingTrips = const [],
    this.pastTrips = const [],
    this.cancelledTrips = const [],
    this.returnSuggestion,
    this.fineMessage,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<MyTripModel> upcomingTrips;
  final List<MyTripModel> pastTrips;
  final List<MyTripModel> cancelledTrips;
  final ReturnTripSuggestionModel? returnSuggestion;
  final String? fineMessage;
  final bool isLoading;
  final String? errorMessage;

  MyTripsState copyWith({
    List<MyTripModel>? upcomingTrips,
    List<MyTripModel>? pastTrips,
    List<MyTripModel>? cancelledTrips,
    ReturnTripSuggestionModel? returnSuggestion,
    bool clearReturnSuggestion = false,
    String? fineMessage,
    bool clearFineMessage = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyTripsState(
      upcomingTrips: upcomingTrips ?? this.upcomingTrips,
      pastTrips: pastTrips ?? this.pastTrips,
      cancelledTrips: cancelledTrips ?? this.cancelledTrips,
      returnSuggestion: clearReturnSuggestion
          ? null
          : (returnSuggestion ?? this.returnSuggestion),
      fineMessage:
          clearFineMessage ? null : (fineMessage ?? this.fineMessage),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
