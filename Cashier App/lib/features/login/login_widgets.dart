import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../data/services/staff_auth_service.dart';

class LoginTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixWidget;
  final bool isFocusedStyle;

  const LoginTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixWidget,
    this.isFocusedStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppFonts.subtitle),
        const SizedBox(height: 6),
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isFocusedStyle ? AppColors.navyDark : AppColors.borderLight,
              width: isFocusedStyle ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(prefixIcon, color: AppColors.slateGray, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  style: AppFonts.bodyBold,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (suffixWidget != null) suffixWidget!,
            ],
          ),
        ),
      ],
    );
  }
}

class StationWindowSelector extends StatelessWidget {
  final String label;
  final String selectedValue;
  final VoidCallback onTap;

  const StationWindowSelector({
    super.key,
    required this.label,
    required this.selectedValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppFonts.subtitle),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14,vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_train_outlined,
                    color: AppColors.slateGray, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(selectedValue, style: AppFonts.bodyBold),
                ),
                const Icon(Icons.chevron_left, color: AppColors.slateGray),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ForgotPasswordDialog extends StatefulWidget {
  final StaffAuthService authService;

  const ForgotPasswordDialog({super.key, required this.authService});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _codeSent = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'أدخل بريدًا إلكترونيًا صحيحًا');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authService.requestPasswordReset(email);
      if (!mounted) return;
      setState(() => _codeSent = true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'أدخل رمز التحقق المكوّن من 6 أرقام');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'يجب ألا تقل كلمة المرور عن 6 أحرف');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authService.resetPassword(
        email: email,
        otpCode: code,
        newPassword: password,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('استعادة كلمة المرور'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) {
                if (_codeSent) {
                  setState(() {
                    _codeSent = false;
                    _codeController.clear();
                    _passwordController.clear();
                  });
                }
              },
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            if (_codeSent) ...[
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(labelText: 'رمز التحقق'),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'كلمة المرور الجديدة'),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _isLoading ? null : _requestCode,
                  child: const Text('إعادة إرسال الرمز'),
                ),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.primaryRed),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _isLoading
              ? null
              : _codeSent
                  ? _resetPassword
                  : _requestCode,
          child: Text(_codeSent ? 'تغيير كلمة المرور' : 'إرسال الرمز'),
        ),
      ],
    );
  }
}
