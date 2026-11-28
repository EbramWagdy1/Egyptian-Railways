import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  /// Becomes true after the first press on the login button.
  final autoValidate = false.obs;

  String? validateEmail(String? value) {
    return AppRegex.isEmailValid(value?.trim() ?? '')
        ? null
        : AppStrings.emailInvalid;
  }

  void submit({
    required void Function(String message) onError,
    required VoidCallback onSuccess,
  }) {
    autoValidate.value = true;

    if (email.text.trim().isEmpty || password.text.isEmpty) {
      onError(AppStrings.fillLoginData);
      return;
    }
    if (!formKey.currentState!.validate()) return;

    // TODO: call login API with email.text.trim() and password.text
    onSuccess();
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}
