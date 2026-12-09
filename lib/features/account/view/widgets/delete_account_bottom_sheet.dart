import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';

Future<String?> showDeleteAccountBottomSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DeleteAccountSheetBody(),
  );
}

class _DeleteAccountSheetBody extends StatefulWidget {
  const _DeleteAccountSheetBody();

  @override
  State<_DeleteAccountSheetBody> createState() =>
      _DeleteAccountSheetBodyState();
}

class _DeleteAccountSheetBodyState extends State<_DeleteAccountSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final serverMessage = await getIt<AccountRepository>().deleteAccount(
        password: _passwordController.text,
      );
      await getIt<TokenStorage>().clearTokens();
      getIt<TicketsRepository>().clearCache(notify: false);
      await getIt<CacheHelper>().removeData(key: 'cached_user_name');

      if (!mounted) return;
      final successMsg =
          serverMessage ??
          (AppL10n.isArabic
              ? 'تم حذف الحساب بنجاح'
              : 'Account deleted successfully');
      Navigator.of(context).pop(successMsg);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = ApiErrorHandler.parseError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isArabic = AppL10n.isArabic;

    return Material(
      color: AppColors.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.errorBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_forever_rounded,
                          color: AppColors.error,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isArabic
                              ? 'حذف الحساب نهائياً'
                              : 'Delete Account Permanently',
                          style: AppTextStyle.h4.copyWith(
                            color: AppColors.errorTextStrong,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isArabic
                          ? 'سيتم تعطيل حسابك نهائياً ولن تتمكن من تسجيل الدخول مرة أخرى. أدخل كلمة المرور الحالية للتأكيد.'
                          : 'Your account will be permanently deactivated and you will not be able to sign in again. Enter your current password to confirm.',
                      style: AppTextStyle.smallSemiBold.copyWith(
                        color: AppColors.errorTextStrong,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: AppStrings.password,
                    hintText: AppStrings.passwordDotsHint,
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    readOnly: _isSubmitting,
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
                      if (value == null || value.isEmpty) {
                        return AppStrings.enterRequiredField;
                      }
                      if (value.length > 256) {
                        return AppStrings.enterRequiredField;
                      }
                      return null;
                    },
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: AppTextStyle.smallSemiBold.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  CustomButton(
                    text: isArabic ? 'تأكيد حذف الحساب' : 'Confirm Delete Account',
                    height: 50,
                    backgroundColor: AppColors.error,
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 8),
                  CustomButton(
                    text: AppStrings.cancel,
                    height: 46,
                    backgroundColor: AppColors.sky,
                    textColor: AppColors.ink,
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
