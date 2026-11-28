import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/auth/controller/signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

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

  Future<void> _pickNationality(
    BuildContext context,
    SignupController c,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.card,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final n in AppStrings.nationalities)
              ListTile(
                title: Text(n, style: AppTextStyle.bodySemiBold),
                onTap: () => Navigator.pop(context, n),
              ),
          ],
        ),
      ),
    );
    if (picked != null) c.nationality.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SignupController>(
      init: SignupController(),
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                    child: Obx(
                      () => Form(
                        key: c.formKey,
                        autovalidateMode: c.autoValidate.value
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CustomCircleIconButton(
                                  assetPath: AppAssets.iconBack,
                                  onTap: () => context.pop(),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  c.isForeigner.value
                                      ? AppStrings.foreignerAccount
                                      : AppStrings.signup,
                                  style: AppTextStyle.h2,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _toggle(c),
                            const SizedBox(height: 18),
                            ..._fields(context, c),
                            const SizedBox(height: 14),
                            _terms(c),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: CustomButton(
                    text: AppStrings.signup,
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      c.submit(
                        onError: (msg) => _showSnack(context, msg),
                        onSuccess: () => context.go(AppRoutes.home),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        AppStrings.haveAccount,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Text(
                          AppStrings.loginNow,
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

  List<Widget> _fields(BuildContext context, SignupController c) {
    const gap = SizedBox(height: 14);

    final emailField = CustomTextField(
      label: AppStrings.email,
      hint: AppStrings.emailHint,
      icon: Icons.mail_outline,
      controller: c.email,
      keyboardType: TextInputType.emailAddress,
      isLtr: true,
      validator: c.validateEmail,
    );

    if (c.isForeigner.value) {
      return [
        CustomTextField(
          label: AppStrings.fullNamePassport,
          hint: AppStrings.passportNameHint,
          icon: Icons.person_outline,
          controller: c.name,
          isLtr: true,
        ),
        gap,
        CustomTextField(
          label: AppStrings.nationality,
          hint: c.nationality.value ?? AppStrings.selectNationality,
          icon: Icons.public,
          readOnly: true,
          onTap: () => _pickNationality(context, c),
          trailing: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textMuted,
          ),
        ),
        gap,
        CustomTextField(
          label: AppStrings.passportNumber,
          hint: AppStrings.passportNumberHint,
          icon: Icons.badge_outlined,
          controller: c.passport,
          isLtr: true,
        ),
        gap,
        emailField,
        gap,
        CustomTextField(
          label: AppStrings.mobile,
          hint: AppStrings.foreignMobileHint,
          icon: Icons.smartphone,
          controller: c.mobile,
          keyboardType: TextInputType.phone,
          isLtr: true,
        ),
        gap,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.sky,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            AppStrings.passportNote,
            style: AppTextStyle.caption,
          ),
        ),
      ];
    }

    return [
      CustomTextField(
        label: AppStrings.fullName,
        hint: AppStrings.fullNameHint,
        icon: Icons.person_outline,
        controller: c.name,
      ),
      gap,
      CustomTextField(
        label: AppStrings.nationalId,
        hint: AppStrings.nationalIdHint,
        icon: Icons.badge_outlined,
        controller: c.nationalId,
        keyboardType: TextInputType.number,
        isLtr: true,
        validator: c.validateNationalId,
      ),
      gap,
      emailField,
      gap,
      CustomTextField(
        label: AppStrings.mobile,
        hint: AppStrings.mobileHint,
        icon: Icons.smartphone,
        controller: c.mobile,
        keyboardType: TextInputType.phone,
        isLtr: true,
        validator: c.validateMobile,
      ),
      gap,
      CustomTextField(
        label: AppStrings.password,
        hint: AppStrings.passwordHintSignup,
        icon: Icons.lock_outline,
        controller: c.password,
        isPassword: true,
        validator: c.validatePassword,
      ),
    ];
  }

  Widget _toggle(SignupController c) {
    Widget segment(String text, bool foreigner) {
      final selected = c.isForeigner.value == foreigner;
      return Expanded(
        child: GestureDetector(
          onTap: () => c.setForeigner(foreigner),
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.card : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              text,
              style: selected ? AppTextStyle.smallBold : AppTextStyle.small,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          segment(AppStrings.egyptian, false),
          segment(AppStrings.foreigner, true),
        ],
      ),
    );
  }

  Widget _terms(SignupController c) {
    return GestureDetector(
      onTap: c.toggleAgreed,
      child: Row(
        children: [
          Icon(
            c.agreed.value ? Icons.check_box : Icons.check_box_outline_blank,
            color: c.agreed.value ? AppColors.primary : AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          const Text(AppStrings.agreeTerms, style: AppTextStyle.caption),
        ],
      ),
    );
  }
}
