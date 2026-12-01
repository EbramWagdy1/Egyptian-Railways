import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/auth/services/auth_api_service.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_header_icon.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_text_field.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({
    super.key,
    this.apiService,
  });

  final AuthApiService? apiService;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final AuthApiService _authService;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.apiService ?? RealAuthApiService();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'برجاء إدخال البريد الإلكتروني';
      });
      return;
    }

    if (!AppRegex.isEmailValid(email)) {
      setState(() {
        _errorMessage = 'صيغة البريد الإلكتروني غير صحيحة';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authService.forgotPassword(email: email);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.isSuccess) {
      context.push(
        AppRoutes.resetCode,
        extra: email,
      );
    } else {
      setState(() {
        _errorMessage = result.errorMessage ?? 'فشل إرسال كود الاستعادة';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTopBar(
                    title: AppStrings.forgotPassword.replaceAll('؟', '').trim(),
                    onBack: () {
                      if (context.canPop()) context.pop();
                    },
                  ),
                  const SizedBox(height: 24),
                  const AuthHeaderIcon(
                    icon: Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    AppStrings.forgotPassword,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTextStyle.reemKufi,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    AppStrings.forgotPasswordHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTextStyle.cairo,
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    label: AppStrings.email,
                    controller: _emailController,
                    hintText: 'name@email.com',
                    keyboardType: TextInputType.emailAddress,
                    suffixIcon: const Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() {
                          _errorMessage = null;
                        });
                      }
                    },
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: AppTextStyle.cairo,
                          fontSize: 12,
                          color: AppColors.errorTextStrong,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  CustomButton(
                    text: _isLoading ? 'جاري الإرسال...' : AppStrings.sendCode,
                    onPressed: _isLoading ? null : _handleSendCode,
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: InkWell(
                      onTap: () {
                        context.go(AppRoutes.login);
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          AppStrings.backToLogin,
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
        ),
      ),
    );
  }
}