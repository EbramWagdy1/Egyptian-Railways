import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/model/account_model.dart';

class AccountDummyData {
  AccountDummyData._();

  static const AccountUserModel user = AccountUserModel(
    fullName: 'إبرام سامي',
    email: 'wagdyebram11@gmail.com',
  );

  static const AccountSettingsModel defaultSettings = AccountSettingsModel(
    language: AppStrings.arabicLanguage,
    theme: AppStrings.themeLight,
    fontSize: AppStrings.fontSizeLarge,
    biometricEnabled: true,
    delayAlertsEnabled: true,
    preTripReminderEnabled: true,
    stationNewsEnabled: false,
    versionShort: '5.19',
    versionFull: '5.19233',
  );
}
