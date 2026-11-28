import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/auth/controller/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          content: Text(
            message,
            style: AppTextStyle.body.copyWith(color: Colors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      init: LoginController(),
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 56, 24, 16),
                    child: Obx(
                      () => Form(
                        key: c.formKey,
                        autovalidateMode: c.autoValidate.value
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(AppAssets.logo, width: 64, height: 22),
                            const SizedBox(height: 10),
                            const Text(
                              AppStrings.welcome,
                              style: AppTextStyle.h1,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              AppStrings.loginSubtitle,
                              style: AppTextStyle.small,
                            ),
                            const SizedBox(height: 28),
                            CustomTextField(
                              label: AppStrings.email,
                              hint: AppStrings.emailHint,
                              icon: Icons.mail_outline,
                              controller: c.email,
                              keyboardType: TextInputType.emailAddress,
                              isLtr: true,
                              validator: c.validateEmail,
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              label: AppStrings.password,
                              hint: AppStrings.passwordHintLogin,
                              icon: Icons.lock_outline,
                              controller: c.password,
                              isPassword: true,
                              isLtr: true,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppStrings.forgotPassword,
                              style: AppTextStyle.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 24),
                            CustomButton(
                              text: AppStrings.login,
                              onPressed: () => c.submit(
                                onError: (msg) => _showSnack(context, msg),
                                onSuccess: () => context.go(AppRoutes.home),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        AppStrings.noAccount,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.signup),
                        child: const Text(
                          AppStrings.signupNow,
                          style: AppTextStyle.link,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
