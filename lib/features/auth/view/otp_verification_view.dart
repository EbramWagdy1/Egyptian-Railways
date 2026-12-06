import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/widgets/otp_verification_section.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OtpVerificationView extends StatelessWidget {
  const OtpVerificationView({
    super.key,
    this.args,
  });

  final OtpVerificationArgs? args;

  @override
  Widget build(BuildContext context) {
    final email = args?.email.trim() ?? '';
    final subtitle = email.isNotEmpty
        ? '${AppStrings.codeSentToEmail}\n$email'
        : AppStrings.codeSentToEmail;

    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthConfirmEmailSuccess) {
            if (args?.isProfileUpdate == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(AppStrings.emailConfirmedSuccess),
                  backgroundColor: AppColors.success,
                ),
              );
              context.pop(true);
            } else if (state.autoLoggedIn) {
              context.go(AppRoutes.home);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(AppStrings.emailConfirmedSuccess),
                  backgroundColor: AppColors.success,
                ),
              );
              context.go(AppRoutes.login);
            }
          } else if (state is AuthResendCodeSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.codeResentSuccess)),
            );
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
          return OtpVerificationSection(
            topBarTitle: AppStrings.verifyEmail,
            heroIcon: Icons.mail_outline_rounded,
            subtitle: subtitle,
            changeTargetLabel: AppStrings.changeEmail,
            isLoading: state is AuthLoading,
            onConfirm: (code) => context.read<AuthCubit>().confirmEmail(
                  email: email,
                  code: code,
                  password: args?.password,
                ),
            onResend: () => context
                .read<AuthCubit>()
                .resendConfirmationCode(email: email),
          );
        },
      ),
    );
  }
}
