import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:egyptianrailways/core/network/api_client.dart';

class SplashRepository {
  const SplashRepository({
    required this.apiClient,
    required this.connectivity,
    required this.cacheHelper,
    required this.tokenStorage,
  });

  final ApiClient apiClient;
  final Connectivity connectivity;
  final CacheHelper cacheHelper;
  final TokenStorage tokenStorage;

  static final Dio _internetCheckDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      followRedirects: true,
    ),
  );

  Future<bool> hasInternetConnection() async {
    try {
      final results = await connectivity.checkConnectivity();
      final hasNetworkInterface = results.any(
        (result) => result != ConnectivityResult.none,
      );
      if (!hasNetworkInterface) return false;

      final response = await _internetCheckDio.head('https://www.google.com');
      final statusCode = response.statusCode;
      return statusCode != null && statusCode >= 200 && statusCode < 400;
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> checkServerHealth() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoint.health);
      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        return false;
      }
      final data = response.data;
      if (data is Map) {
        final status = data['status']?.toString().toLowerCase();
        if (status == 'unhealthy' || status == 'down') {
          return false;
        }
      }
      return true;
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }

  bool isOnboardingVisited() {
    return (cacheHelper.getData(key: 'isFirstTime') as bool?) ?? false;
  }

  Future<bool> isLoggedIn() => tokenStorage.hasTokens();
}
