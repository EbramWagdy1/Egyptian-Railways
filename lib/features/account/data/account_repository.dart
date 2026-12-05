import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/model/account_model.dart';
import 'package:egyptianrailways/features/account/model/complaint_model.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

class AccountRepository {
  const AccountRepository({required this.apiClient});

  final ApiClient apiClient;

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

  Future<AccountUserModel> getAccountSummary() async {
    final response = await apiClient.dio.get(ApiEndpoint.accountsMe);
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return AccountUserModel.fromJson(Map<String, dynamic>.from(data));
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
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return UpdateProfileResult.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<PassengerModel>> getSavedPassengers() async {
    final response = await apiClient.dio.get(ApiEndpoint.getTravelMePassengers);
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => PassengerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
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
