class AccountUserModel {
  const AccountUserModel({
    required this.fullName,
    required this.email,
  });

  final String fullName;
  final String email;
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
