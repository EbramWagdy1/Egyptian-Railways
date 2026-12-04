import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_hero_icon.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.push(
      AppRoutes.resetCode,
      extra: OtpVerificationArgs(email: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTopBar(
                title: AppStrings.forgotPasswordTitle,
                onBackTap: () => context.pop(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AuthHeroIcon(icon: Icons.lock_outline_rounded),
                        const SizedBox(height: 20),
                        const Text(
                          AppStrings.forgotPassword,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.h2,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          AppStrings.forgotPasswordHint,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.small,
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: AppStrings.email,
                          hintText: AppStrings.emailHint,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(
                            Icons.mail_outline_rounded,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          validator: (value) {
                            if (value == null ||
                                !AppRegex.isEmailValid(value.trim())) {
                              return AppStrings.invalidEmail;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      text: AppStrings.sendCode,
                      height: 50,
                      onPressed: _sendCode,
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            AppStrings.backToLogin,
                            style: AppTextStyle.bodySemiBold.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
