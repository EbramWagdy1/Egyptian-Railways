import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/auth/services/auth_api_service.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_header_icon.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:egyptianrailways/features/auth/view/widgets/otp_code_fields.dart';
import 'package:egyptianrailways/features/auth/view/widgets/resend_timer_widget.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OtpVerificationView extends StatefulWidget {
  const OtpVerificationView({
    super.key,
    this.email = '',
    this.phoneLastDigits = '4967',
    this.apiService,
  });

  final String email;
  final String phoneLastDigits;
  final AuthApiService? apiService;

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  late final AuthApiService _authService;
  String _code = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.apiService ?? RealAuthApiService();
  }

  Future<void> _handleConfirm() async {
    if (_code.length < 6) {
      setState(() {
        _errorMessage = 'برجاء إدخال كود التأكيد كاملًا (6 أرقام)';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authService.confirmEmail(
      email: widget.email,
      code: _code,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تأكيد الحساب بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
      if (context.canPop()) {
        context.pop(true);
      }
    } else {
      setState(() {
        _errorMessage = result.errorMessage ?? 'فشل تأكيد الحساب';
      });
    }
  }

  Future<void> _handleResendCode() async {
    final result = await _authService.resendConfirmationCode(email: widget.email);
    if (!mounted) return;

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إعادة إرسال الكود بنجاح'),
          backgroundColor: AppColors.ink,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'فشل إعادة إرسال الكود'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthTopBar(
                          title: AppStrings.verifyMobile,
                          onBack: () {
                            if (context.canPop()) context.pop();
                          },
                        ),
                        const SizedBox(height: 24),
                        const AuthHeaderIcon(
                          icon: Icons.phone_android_rounded,
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          AppStrings.enterCode,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTextStyle.reemKufi,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.codeSentToMobile(widget.phoneLastDigits),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTextStyle.cairo,
                            fontWeight: FontWeight.w400,
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 32),
                        OtpCodeFields(
                          initialCode: _code,
                          onChanged: (val) {
                            setState(() {
                              _code = val;
                              _errorMessage = null;
                            });
                          },
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.errorBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: AppTextStyle.cairo,
                                fontSize: 12,
                                color: AppColors.errorTextStrong,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        ResendTimerWidget(
                          initialSeconds: 42,
                          onResend: _handleResendCode,
                        ),
                        const Spacer(),
                        CustomButton(
                          text: _isLoading ? 'جاري التأكيد...' : AppStrings.confirm,
                          onPressed: _isLoading ? null : _handleConfirm,
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: InkWell(
                            onTap: () {
                              if (context.canPop()) context.pop();
                            },
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                AppStrings.changeMobile,
                                style: TextStyle(
                                  fontFamily: AppTextStyle.cairo,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}