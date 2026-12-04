import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/widgets/otp_verification_section.dart';
import 'package:flutter/material.dart';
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

    return OtpVerificationSection(
      topBarTitle: AppStrings.verifyEmail,
      heroIcon: Icons.mail_outline_rounded,
      subtitle: subtitle,
      changeTargetLabel: AppStrings.changeEmail,
      onConfirm: () => context.go(AppRoutes.home),
    );
  }
}
