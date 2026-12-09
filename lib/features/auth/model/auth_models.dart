import 'package:egyptianrailways/core/localization/app_l10n.dart';

enum SignupAccountType { egyptian, foreigner }

class OtpVerificationArgs {
  const OtpVerificationArgs({
    this.email = '',
    this.password,
    this.isProfileUpdate = false,
  });

  final String email;
  final String? password;
  final bool isProfileUpdate;
}

class CountryCodeOption {
  const CountryCodeOption({
    required this.nameArabic,
    required this.nameEnglish,
    required this.flag,
    required this.dialCode,
  });

  final String nameArabic;
  final String nameEnglish;
  final String flag;
  final String dialCode;

  String get displayNationality =>
      AppL10n.isArabic ? '$nameArabic · $nameEnglish' : nameEnglish;
}

class ResetPasswordArgs {
  const ResetPasswordArgs({required this.email, required this.otpCode});

  final String email;
  final String otpCode;
}

class RegisterRequestModel {
  const RegisterRequestModel({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    this.isForeigner = false,
    this.nationalityArabic = 'مصر',
    this.nationalityEnglish = 'Egypt',
    this.nationalIdNumber,
    this.passportNumber,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;
  final bool isForeigner;
  final String nationalityArabic;
  final String nationalityEnglish;
  final String? nationalIdNumber;
  final String? passportNumber;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'userName': email,
      'phoneNumber': phoneNumber,
      'isForeigner': isForeigner,
      'nationalityArabic': nationalityArabic,
      'nationalityEnglish': nationalityEnglish,
      'nationalIdNumber': nationalIdNumber,
      'passportNumber': passportNumber,
      'password': password,
    };
  }
}

class AuthTokensModel {
  const AuthTokensModel({
    required this.accessToken,
    required this.refreshToken,
  });

  final String accessToken;
  final String refreshToken;

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: (json['accessToken'] ?? json['token'])?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
    );
  }
}
