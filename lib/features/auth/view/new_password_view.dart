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
import 'package:egyptianrailways/features/auth/view/widgets/password_strength_indicator.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NewPasswordArgs {
  final String email;
  final String resetCode;

  const NewPasswordArgs({
    this.email = '',
    this.resetCode = '',
  });
}

class NewPasswordView extends StatefulWidget {
  const NewPasswordView({
    super.key,
    this.args,
    this.apiService,
  });

  final NewPasswordArgs? args;
  final AuthApiService? apiService;

  @override
  State<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<NewPasswordView> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final AuthApiService _authService;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.apiService ?? RealAuthApiService();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSavePassword() async {
    if (_isLoading) return;

    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (password.isEmpty || confirm.isEmpty) {
      setState(() {
        _errorMessage = 'برجاء ملء جميع الحقول المطلوبة';
      });
      return;
    }

    if (!AppRegex.hasMinLength(password) || !AppRegex.hasNumber(password)) {
      setState(() {
        _errorMessage = 'كلمة السر يجب أن تحتوي على 8 أحرف على الأقل ورقم واحد';
      });
      return;
    }

    if (password != confirm) {
      setState(() {
        _errorMessage = 'كلمة السر وتأكيدها غير متطابقين';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authService.resetPassword(
      email: widget.args?.email ?? '',
      code: widget.args?.resetCode ?? '',
      newPassword: password,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تعيين كلمة السر الجديدة بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(AppRoutes.login);
    } else {
      setState(() {
        _errorMessage = result.errorMessage ?? 'فشل حفظ كلمة السر الجديدة';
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTopBar(
                  title: AppStrings.newPassword,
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
                  AppStrings.chooseNewPassword,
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
                  AppStrings.passwordRules,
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
                  label: AppStrings.newPasswordLabel,
                  controller: _passwordController,
                  hintText: '••••••••',
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  onChanged: (_) {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: AppStrings.confirmPassword,
                  controller: _confirmPasswordController,
                  hintText: '••••••••',
                  obscureText: _obscureConfirm,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirm = !_obscureConfirm;
                      });
                    },
                  ),
                  onChanged: (_) {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                PasswordStrengthIndicator(
                  password: _passwordController.text,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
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
                  text: _isLoading ? 'جاري الحفظ...' : AppStrings.savePassword,
                  onPressed: _isLoading ? null : _handleSavePassword,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}