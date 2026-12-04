import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerSingleton<CacheHelper>(CacheHelper());
  getIt.registerSingleton<ApiClient>(ApiClient());
  getIt.registerSingleton<SavedPassengersStore>(SavedPassengersStore());
}
