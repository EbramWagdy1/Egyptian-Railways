import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:egyptianrailways/core/localization/locale_cubit.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/account/view_model/account_cubit.dart';
import 'package:egyptianrailways/features/account/view_model/complaints_cubit.dart';
import 'package:egyptianrailways/features/auth/data/auth_repository.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/booking/data/offline_tickets_storage.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/home/view_model/home_state.dart';
import 'package:egyptianrailways/features/home/view_model/stations_cubit.dart';
import 'package:egyptianrailways/features/live_tracking/data/live_tracking_repository.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_cubit.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/my_trips/view_model/my_trips_cubit.dart';
import 'package:egyptianrailways/features/results/data/results_repository.dart';
import 'package:egyptianrailways/features/results/view_model/results_cubit.dart';
import 'package:egyptianrailways/features/seat_selection/data/seat_selection_repository.dart';
import 'package:egyptianrailways/features/seat_selection/view_model/seat_selection_cubit.dart';
import 'package:egyptianrailways/features/splash/data/splash_repository.dart';
import 'package:egyptianrailways/features/stations/data/stations_repository.dart';
import 'package:egyptianrailways/features/stations/view_model/stations_directory_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerSingleton<CacheHelper>(CacheHelper());
  getIt.registerSingleton<TokenStorage>(TokenStorage());
  getIt.registerSingleton<ApiClient>(
    ApiClient(tokenStorage: getIt<TokenStorage>()),
  );
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<SplashRepository>(
    () => SplashRepository(
      apiClient: getIt<ApiClient>(),
      connectivity: getIt<Connectivity>(),
      cacheHelper: getIt<CacheHelper>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      apiClient: getIt<ApiClient>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );
  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt<AuthRepository>()));
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepository(
      apiClient: getIt<ApiClient>(),
      cacheHelper: getIt<CacheHelper>(),
    ),
  );
  getIt.registerLazySingleton<TicketsRepository>(
    () => TicketsRepository(
      apiClient: getIt<ApiClient>(),
      homeRepository: getIt<HomeRepository>(),
    ),
  );
  getIt.registerLazySingleton<HomeCubit>(
    () => HomeCubit(
      getIt<HomeRepository>(),
      ticketsRepository: getIt<TicketsRepository>(),
    ),
  );
  getIt.registerFactory<MyTripsCubit>(
    () => MyTripsCubit(repository: getIt<TicketsRepository>()),
  );
  getIt.registerLazySingleton<LiveTrackingRepository>(
    () => LiveTrackingRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<LiveTrackingCubit>(
    () => LiveTrackingCubit(
      trackingRepository: getIt<LiveTrackingRepository>(),
      ticketsRepository: getIt<TicketsRepository>(),
    ),
  );
  getIt.registerLazySingleton<OfflineTicketsStorage>(
    () => OfflineTicketsStorage(cacheHelper: getIt<CacheHelper>()),
  );
  getIt.registerFactory<StationsCubit>(
    () => StationsCubit(getIt<HomeRepository>()),
  );
  getIt.registerLazySingleton<ResultsRepository>(
    () => ResultsRepository(
      apiClient: getIt<ApiClient>(),
      homeRepository: getIt<HomeRepository>(),
    ),
  );
  getIt.registerFactory<ResultsCubit>(
    () => ResultsCubit(
      getIt<ResultsRepository>(),
      getIt<SeatSelectionRepository>(),
    ),
  );
  getIt.registerLazySingleton<SeatSelectionRepository>(
    () => SeatSelectionRepository(
      apiClient: getIt<ApiClient>(),
      homeRepository: getIt<HomeRepository>(),
    ),
  );
  getIt.registerFactory<SeatSelectionCubit>(
    () => SeatSelectionCubit(getIt<SeatSelectionRepository>()),
  );
  getIt.registerSingleton<SavedPassengersStore>(SavedPassengersStore());
  getIt.registerLazySingleton<AccountRepository>(
    () => AccountRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerFactory<AccountCubit>(
    () => AccountCubit(
      repository: getIt<AccountRepository>(),
      passengersStore: getIt<SavedPassengersStore>(),
    ),
  );
  getIt.registerFactory<ComplaintsCubit>(
    () => ComplaintsCubit(repository: getIt<AccountRepository>()),
  );
  getIt.registerLazySingleton<StationsDirectoryRepository>(
    () => StationsDirectoryRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(
      cacheHelper: getIt<CacheHelper>(),
      onLocaleChanged: () {
        getIt<StationsDirectoryRepository>().clearAllCache();
        if (getIt.isRegistered<TicketsRepository>()) {
          getIt<TicketsRepository>().clearCache(notify: true);
        }
        if (getIt.isRegistered<HomeCubit>() &&
            getIt<HomeCubit>().state is HomeLoaded) {
          getIt<HomeCubit>().loadHome(isRefresh: true);
        }
      },
    ),
  );
  getIt.registerFactory<StationsDirectoryCubit>(
    () => StationsDirectoryCubit(
      repository: getIt<StationsDirectoryRepository>(),
    ),
  );
}
