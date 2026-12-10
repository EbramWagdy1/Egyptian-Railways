import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/model/account_model.dart';
import 'package:egyptianrailways/features/account/model/complaint_model.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

class AccountRepository {
  AccountRepository({required this.apiClient});

  final ApiClient apiClient;

  AccountUserModel? _cachedUser;
  List<PassengerModel>? _cachedPassengers;

  AccountUserModel? get cachedUser => _cachedUser;
  List<PassengerModel>? get cachedPassengers => _cachedPassengers;

  void updateCachedUser(AccountUserModel user) {
    _cachedUser = user;
  }

  void updateCachedPassengers(List<PassengerModel> passengers) {
    _cachedPassengers = List<PassengerModel>.unmodifiable(passengers);
  }

  void clearCache() {
    _cachedUser = null;
    _cachedPassengers = null;
  }

  Map<String, dynamic> _ensureSuccess(Response<dynamic> response) {
    final data = response.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['isSuccess'] == false) {
        final msg = ApiErrorHandler.extractServerMessage(map) ??
            AppStrings.unexpectedError;
        throw ApiException(message: msg, statusCode: response.statusCode);
      }
      return map;
    }
    return const {};
  }

  Future<AccountUserModel> getAccountSummary({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedUser != null) {
      return _cachedUser!;
    }
    final response = await apiClient.dio.get(ApiEndpoint.accountsMe);
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! Map) {
      throw ApiException(message: AppStrings.unexpectedError);
    }
    final user = AccountUserModel.fromJson(Map<String, dynamic>.from(data));
    _cachedUser = user;
    return user;
  }

  Future<UpdateProfileResult> updateProfile({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    final response = await apiClient.dio.put(
      ApiEndpoint.putAccountsMeProfile,
      data: {
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
      },
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! Map) {
      throw ApiException(message: AppStrings.unexpectedError);
    }
    return UpdateProfileResult.fromJson(Map<String, dynamic>.from(data));
  }

  Future<String?> deleteAccount({required String password}) async {
    final response = await apiClient.dio.delete(
      ApiEndpoint.deleteAccountsMe,
      data: {'password': password},
    );
    final map = _ensureSuccess(response);
    clearCache();
    final msg = map['message']?.toString().trim();
    return (msg != null && msg.isNotEmpty) ? msg : null;
  }

  Future<String?> deleteSavedPassenger(String id) async {
    final response = await apiClient.dio.delete(
      ApiEndpoint.deleteAccountsMePassengerById(id),
    );
    final map = _ensureSuccess(response);
    if (_cachedPassengers != null) {
      final updated = _cachedPassengers!.where((p) => p.id != id).toList();
      _cachedPassengers = List<PassengerModel>.unmodifiable(updated);
      if (_cachedUser != null) {
        _cachedUser = _cachedUser!.copyWith(
          savedPassengerCount: updated.length,
        );
      }
    }
    final msg = map['message']?.toString().trim();
    return (msg != null && msg.isNotEmpty) ? msg : null;
  }

  Future<List<PassengerModel>> getSavedPassengers({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedPassengers != null) {
      return _cachedPassengers!;
    }
    final response = await apiClient.dio.get(ApiEndpoint.getTravelMePassengers);
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    final passengers = data
        .whereType<Map>()
        .map((e) => PassengerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _cachedPassengers = List<PassengerModel>.unmodifiable(passengers);
    return passengers;
  }

  Future<PassengerModel> savePassenger(PassengerModel passenger) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTravelMePassengers,
      data: passenger.toApiJson(),
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is Map) {
      return PassengerModel.fromJson(Map<String, dynamic>.from(data));
    }
    return passenger;
  }

  Future<List<ComplaintModel>> getComplaints() async {
    final response =
        await apiClient.dio.get(ApiEndpoint.getSupportComplaints);
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    final complaints = data
        .whereType<Map>()
        .map((e) => ComplaintModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    complaints.sort((a, b) {
      if (a.createdAt == null && b.createdAt == null) return 0;
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return complaints;
  }

  Future<ComplaintModel?> submitComplaint(SubmitComplaintRequest request) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postSupportComplaints,
      data: request.toJson(),
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is Map) {
      return ComplaintModel.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }
}
