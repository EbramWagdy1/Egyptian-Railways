import 'dart:async';

import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_hero_icon.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:egyptianrailways/features/auth/view/widgets/otp_code_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OtpVerificationSection extends StatefulWidget {
  const OtpVerificationSection({
    super.key,
    required this.topBarTitle,
    required this.subtitle,
    required this.changeTargetLabel,
    required this.onConfirm,
    this.onResend,
    this.onChangeTargetTap,
    this.heroIcon = Icons.mail_outline_rounded,
    this.isLoading = false,
  });

  final String topBarTitle;
  final String subtitle;
  final String changeTargetLabel;
  final ValueChanged<String> onConfirm;
  final VoidCallback? onResend;
  final VoidCallback? onChangeTargetTap;
  final IconData heroIcon;
  final bool isLoading;

  @override
  State<OtpVerificationSection> createState() => _OtpVerificationSectionState();
}

class _OtpVerificationSectionState extends State<OtpVerificationSection> {
  String _code = '';
  int _secondsRemaining = 42;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 42;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _resendCode() {
    if (_secondsRemaining > 0 || widget.isLoading) return;
    _startTimer();
    setState(() {});
    if (widget.onResend != null) {
      widget.onResend!();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.codeResentSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = '00:${_secondsRemaining.toString().padLeft(2, '0')}';
    final canResend = _secondsRemaining == 0 && !widget.isLoading;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTopBar(
                title: widget.topBarTitle,
                onBackTap: () => context.pop(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthHeroIcon(icon: widget.heroIcon),
                      const SizedBox(height: 20),
                      const Text(
                        AppStrings.enterCode,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.h2,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.subtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(height: 24),
                      OtpCodeInput(
                        onChanged: (value) {
                          setState(() {
                            _code = value;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppStrings.resendAfter(formattedTime),
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: canResend ? _resendCode : null,
                          child: Text(
                            AppStrings.resendCode,
                            style: AppTextStyle.bodySemiBold.copyWith(
                              color: canResend
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      text: AppStrings.confirm,
                      height: 50,
                      isLoading: widget.isLoading,
                      onPressed: _code.length == 6
                          ? () => widget.onConfirm(_code)
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: GestureDetector(
                        onTap: widget.onChangeTargetTap ?? () => context.pop(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            widget.changeTargetLabel,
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
