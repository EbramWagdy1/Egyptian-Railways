import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/features/auth/data/auth_repository.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/splash/data/splash_repository.dart';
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
  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<SavedPassengersStore>(SavedPassengersStore());
}
