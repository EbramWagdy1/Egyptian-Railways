import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/home/view_model/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeInitial());

  final HomeRepository _repository;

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

      emit(
        HomeLoaded(
          userName: resolvedName,
          bookedTrip: homeData.bookedTrip,
          frequentRoutes: resolvedRoutes,
        ),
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
