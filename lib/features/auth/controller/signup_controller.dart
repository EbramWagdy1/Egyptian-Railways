import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final nationalId = TextEditingController();
  final passport = TextEditingController();
  final email = TextEditingController();
  final mobile = TextEditingController();
  final password = TextEditingController();

  final autoValidate = false.obs;
  final isForeigner = false.obs;
  final agreed = true.obs;
  final nationality = RxnString();

  void setForeigner(bool value) => isForeigner.value = value;
  void toggleAgreed() => agreed.value = !agreed.value;

  String? validateEmail(String? v) =>
      AppRegex.isEmailValid(v?.trim() ?? '') ? null : AppStrings.emailInvalid;

  String? validateNationalId(String? v) =>
      RegExp(r'^\d{14}$').hasMatch(v?.trim() ?? '')
      ? null
      : AppStrings.nationalIdInvalid;

  String? validateMobile(String? v) =>
      AppRegex.isPhoneNumberValid(v?.trim() ?? '')
      ? null
      : AppStrings.mobileInvalid;

  String? validatePassword(String? v) =>
      (v ?? '').length >= 8 ? null : AppStrings.passwordTooShort;

  bool get _hasEmptyFields {
    final common =
        name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        mobile.text.trim().isEmpty;
    if (isForeigner.value) {
      return common ||
          passport.text.trim().isEmpty ||
          nationality.value == null;
    }
    return common || nationalId.text.trim().isEmpty || password.text.isEmpty;
  }

  void submit({
    required void Function(String message) onError,
    required VoidCallback onSuccess,
  }) {
    autoValidate.value = true;

    if (_hasEmptyFields) {
      onError(AppStrings.fillAllData);
      return;
    }
    if (!formKey.currentState!.validate()) return;
    if (!agreed.value) {
      onError(AppStrings.mustAgreeTerms);
      return;
    }

    // TODO: call signup API
    onSuccess();
  }

  @override
  void onClose() {
    name.dispose();
    nationalId.dispose();
    passport.dispose();
    email.dispose();
    mobile.dispose();
    password.dispose();
    super.onClose();
  }
}
