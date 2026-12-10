import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/home/view_model/home_state.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._repository, {
    required this.ticketsRepository,
  }) : super(const HomeInitial());

  final HomeRepository _repository;
  final TicketsRepository ticketsRepository;

  Future<void> loadHome({bool isRefresh = false}) async {
    if (isClosed) return;
    final cachedName = _repository.getCachedUserName();
    if (!isRefresh) {
      emit(HomeLoading(cachedUserName: cachedName));
    }

    try {
      final homeFuture = _repository.getHomeData();
      final userNameFuture = _safeGetUserName();
      final frequentFuture = _safeGetFrequentTrips();

      final homeData = await homeFuture;
      final fetchedName = await userNameFuture;
      final fetchedRoutes = await frequentFuture;

      if (isClosed) return;

      final resolvedName =
          fetchedName ?? homeData.userName ?? cachedName ?? '';
      final resolvedRoutes = homeData.frequentRoutes.isNotEmpty
          ? homeData.frequentRoutes
          : fetchedRoutes;
      final initialUpcoming = <BookedTripModel>[
        if (homeData.bookedTrip != null) homeData.bookedTrip!,
      ];

      emit(
        HomeLoaded(
          userName: resolvedName,
          bookedTrip: homeData.bookedTrip,
          upcomingTrips: initialUpcoming,
          frequentRoutes: resolvedRoutes,
        ),
      );

      // Load full upcoming bookings in background so Home renders immediately.
      _loadRemainingUpcomingTrips(
        homeData.bookedTrip,
        forceRefresh: isRefresh,
      );
    } catch (error) {
      if (isClosed) return;
      if (isRefresh && state is HomeLoaded) {
        final current = state as HomeLoaded;
        emit(
          current.copyWith(
            actionErrorMessage: ApiErrorHandler.parseError(error),
          ),
        );
        return;
      }
      emit(
        HomeError(
          message: ApiErrorHandler.parseError(error),
          cachedUserName: cachedName,
        ),
      );
    }
  }

  Future<String?> _safeGetUserName() async {
    try {
      return await _repository.getCurrentUserName();
    } catch (_) {
      return null;
    }
  }

  Future<List<FrequentRouteModel>> _safeGetFrequentTrips() async {
    try {
      return await _repository.getFrequentTrips();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _loadRemainingUpcomingTrips(
    BookedTripModel? nextTrip, {
    required bool forceRefresh,
  }) async {
    final fetchedUpcoming =
        await _safeGetUpcomingTrips(forceRefresh: forceRefresh);
    if (isClosed || fetchedUpcoming.isEmpty) return;
    final current = state;
    if (current is! HomeLoaded) return;

    final merged = _mergeUpcomingTrips(nextTrip, fetchedUpcoming);
    emit(
      current.copyWith(
        bookedTrip: merged.isNotEmpty ? merged.first : current.bookedTrip,
        upcomingTrips: merged,
      ),
    );
  }

  Future<List<BookedTripModel>> _safeGetUpcomingTrips({
    required bool forceRefresh,
  }) async {
    try {
      return await ticketsRepository.getUpcomingBookedTrips(
        forceRefresh: forceRefresh,
      );
    } catch (_) {
      return const [];
    }
  }

  List<BookedTripModel> _mergeUpcomingTrips(
    BookedTripModel? nextTrip,
    List<BookedTripModel> bookedTrips,
  ) {
    final result = List<BookedTripModel>.from(bookedTrips);
    if (nextTrip != null) {
      final exists = result.any((t) =>
          (nextTrip.bookingReference != null &&
              nextTrip.bookingReference!.isNotEmpty &&
              t.bookingReference == nextTrip.bookingReference) ||
          (t.trainNumber == nextTrip.trainNumber &&
              t.departureTime == nextTrip.departureTime &&
              t.fromStation == nextTrip.fromStation));
      if (!exists) {
        result.insert(0, nextTrip);
      }
    }
    return result;
  }

  Future<void> triggerQuickBook() async {
    final current = state;
    if (current is! HomeLoaded || current.isQuickBookLoading || isClosed) {
      return;
    }

    emit(
      current.copyWith(
        isQuickBookLoading: true,
        clearQuickBookResult: true,
        clearActionError: true,
      ),
    );

    try {
      final quickBook = await _repository.getQuickBook();
      if (isClosed) return;
      emit(
        current.copyWith(
          isQuickBookLoading: false,
          quickBookResult: quickBook,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isQuickBookLoading: false,
          actionErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  void clearQuickBookResult() {
    final current = state;
    if (current is HomeLoaded && current.quickBookResult != null) {
      emit(current.copyWith(clearQuickBookResult: true));
    }
  }

  void clearActionError() {
    final current = state;
    if (current is HomeLoaded && current.actionErrorMessage != null) {
      emit(current.copyWith(clearActionError: true));
    }
  }
}
