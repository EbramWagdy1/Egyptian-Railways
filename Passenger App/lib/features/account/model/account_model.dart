class AccountUserModel {
  const AccountUserModel({
    required this.fullName,
    required this.email,
    this.phoneNumber = '',
    this.savedPassengerCount = 0,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final int savedPassengerCount;

  factory AccountUserModel.fromJson(Map<String, dynamic> json) {
    return AccountUserModel(
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      savedPassengerCount: (json['savedPassengerCount'] as num?)?.toInt() ?? 0,
    );
  }

  AccountUserModel copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    int? savedPassengerCount,
  }) {
    return AccountUserModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      savedPassengerCount: savedPassengerCount ?? this.savedPassengerCount,
    );
  }
}

class UpdateProfileResult {
  const UpdateProfileResult({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.emailConfirmationRequired,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final bool emailConfirmationRequired;

  factory UpdateProfileResult.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResult(
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      emailConfirmationRequired: json['emailConfirmationRequired'] == true,
    );
  }
}

class AccountSettingsModel {
  const AccountSettingsModel({
    required this.language,
    required this.theme,
    required this.fontSize,
    required this.biometricEnabled,
    required this.delayAlertsEnabled,
    required this.preTripReminderEnabled,
    required this.stationNewsEnabled,
    required this.versionShort,
    required this.versionFull,
  });

  final String language;
  final String theme;
  final String fontSize;
  final bool biometricEnabled;
  final bool delayAlertsEnabled;
  final bool preTripReminderEnabled;
  final bool stationNewsEnabled;
  final String versionShort;
  final String versionFull;
}
