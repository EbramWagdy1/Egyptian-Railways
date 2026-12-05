import 'package:egyptianrailways/features/home/model/home_trip_model.dart';

sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading({this.cachedUserName});

  final String? cachedUserName;
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.userName,
    this.bookedTrip,
    this.upcomingTrips = const [],
    this.frequentRoutes = const [],
    this.isQuickBookLoading = false,
    this.quickBookResult,
    this.actionErrorMessage,
  });

  final String userName;
  final BookedTripModel? bookedTrip;
  final List<BookedTripModel> upcomingTrips;
  final List<FrequentRouteModel> frequentRoutes;
  final bool isQuickBookLoading;
  final QuickBookModel? quickBookResult;
  final String? actionErrorMessage;

  HomeLoaded copyWith({
    String? userName,
    BookedTripModel? bookedTrip,
    bool clearBookedTrip = false,
    List<BookedTripModel>? upcomingTrips,
    List<FrequentRouteModel>? frequentRoutes,
    bool? isQuickBookLoading,
    QuickBookModel? quickBookResult,
    bool clearQuickBookResult = false,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return HomeLoaded(
      userName: userName ?? this.userName,
      bookedTrip: clearBookedTrip ? null : (bookedTrip ?? this.bookedTrip),
      upcomingTrips: upcomingTrips ?? this.upcomingTrips,
      frequentRoutes: frequentRoutes ?? this.frequentRoutes,
      isQuickBookLoading: isQuickBookLoading ?? this.isQuickBookLoading,
      quickBookResult: clearQuickBookResult
          ? null
          : (quickBookResult ?? this.quickBookResult),
      actionErrorMessage: clearActionError
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
    );
  }
}

final class HomeError extends HomeState {
  const HomeError({
    required this.message,
    this.cachedUserName,
  });

  final String message;
  final String? cachedUserName;
}
