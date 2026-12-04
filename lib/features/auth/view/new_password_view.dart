import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_hero_icon.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:egyptianrailways/features/auth/view/widgets/password_strength_bar.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class NewPasswordView extends StatelessWidget {
  const NewPasswordView({
    super.key,
    this.args,
  });

  final ResetPasswordArgs? args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: _NewPasswordBody(
        args: args ?? const ResetPasswordArgs(email: '', otpCode: ''),
      ),
    );
  }
}

class _NewPasswordBody extends StatefulWidget {
  const _NewPasswordBody({required this.args});

  final ResetPasswordArgs args;

  @override
  State<_NewPasswordBody> createState() => _NewPasswordBodyState();
}

class _NewPasswordBodyState extends State<_NewPasswordBody> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _savePassword(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().resetPassword(
          email: widget.args.email,
          otpCode: widget.args.otpCode,
          newPassword: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthResetPasswordSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.passwordChangedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
          context.go(AppRoutes.login);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTopBar(
                    title: AppStrings.newPassword,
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
                            const AuthHeroIcon(
                              icon: Icons.lock_outline_rounded,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              AppStrings.chooseNewPassword,
                              textAlign: TextAlign.center,
                              style: AppTextStyle.h2,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              AppStrings.passwordRules,
                              textAlign: TextAlign.center,
                              style: AppTextStyle.small,
                            ),
                            const SizedBox(height: 22),
                            CustomTextField(
                              label: AppStrings.newPasswordLabel,
                              hintText: AppStrings.passwordDotsHint,
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              onChanged: (_) => setState(() {}),
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !AppRegex.hasMinLength(value) ||
                                    !AppRegex.hasNumber(value)) {
                                  return AppStrings.invalidPassword;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            CustomTextField(
                              label: AppStrings.confirmPassword,
                              hintText: AppStrings.passwordDotsHint,
                              controller: _confirmController,
                              obscureText: _obscureConfirm,
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirm = !_obscureConfirm;
                                  });
                                },
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value != _passwordController.text) {
                                  return AppStrings.passwordsDoNotMatch;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            PasswordStrengthBar(
                              password: _passwordController.text,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: CustomButton(
                      text: AppStrings.savePassword,
                      height: 50,
                      isLoading: isLoading,
                      onPressed: () => _savePassword(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
