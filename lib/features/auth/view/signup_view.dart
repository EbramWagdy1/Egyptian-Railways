import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_phone_field.dart';
import 'package:egyptianrailways/core/widgets/custom_picker_field.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/auth/data/auth_dummy_data.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/widgets/account_type_toggle.dart';
import 'package:egyptianrailways/features/auth/view/widgets/auth_top_bar.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: const _SignupViewBody(),
    );
  }
}

class _SignupViewBody extends StatefulWidget {
  const _SignupViewBody();

  @override
  State<_SignupViewBody> createState() => _SignupViewBodyState();
}

class _SignupViewBodyState extends State<_SignupViewBody> {
  final _formKey = GlobalKey<FormState>();

  SignupAccountType _accountType = SignupAccountType.egyptian;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _obscureForeignerPassword = true;
  bool _obscureForeignerConfirmPassword = true;
  bool _agreedTerms = true;
  CountryCodeOption? _selectedNationalityCountry;
  CountryCodeOption _selectedPhoneCountry = AuthDummyData.countries.first;
  bool _showNationalityError = false;

  // Egyptian controllers
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Foreigner controllers
  final _passportNameController = TextEditingController();
  final _passportNumberController = TextEditingController();
  final _foreignerEmailController = TextEditingController();
  final _foreignerMobileController = TextEditingController();
  final _foreignerPasswordController = TextEditingController();
  final _foreignerConfirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passportNameController.dispose();
    _passportNumberController.dispose();
    _foreignerEmailController.dispose();
    _foreignerMobileController.dispose();
    _foreignerPasswordController.dispose();
    _foreignerConfirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isEgyptian => _accountType == SignupAccountType.egyptian;

  String _normalizePhoneNumber(String dialCode, String localInput) {
    final trimmed = localInput.trim();
    final withoutLeadingZero =
        trimmed.startsWith('0') ? trimmed.substring(1) : trimmed;
    return '$dialCode$withoutLeadingZero';
  }

  Future<CountryCodeOption?> _showCountryPickerSheet({
    required String title,
    required List<CountryCodeOption> options,
    required CountryCodeOption? selected,
    required bool showDialCode,
  }) {
    return showModalBottomSheet<CountryCodeOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            color: AppColors.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                    Text(title, style: AppTextStyle.h4),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            MediaQuery.of(sheetContext).size.height * 0.45,
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (_, index) {
                          final option = options[index];
                          final isSelected =
                              selected?.nameEnglish == option.nameEnglish;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Text(
                              option.flag,
                              style: const TextStyle(fontSize: 22),
                            ),
                            title: Text(
                              option.displayNationality,
                              style: isSelected
                                  ? AppTextStyle.bodyBold.copyWith(
                                      color: AppColors.primary,
                                    )
                                  : AppTextStyle.body,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (showDialCode)
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      option.dialCode,
                                      style: AppTextStyle.captionBold.copyWith(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ],
                            ),
                            onTap: () => Navigator.of(sheetContext).pop(option),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickNationality() async {
    final options =
        AuthDummyData.countries.where((c) => c.dialCode != '+20').toList();
    final chosen = await _showCountryPickerSheet(
      title: AppStrings.nationality,
      options: options,
      selected: _selectedNationalityCountry,
      showDialCode: false,
    );
    if (chosen != null && mounted) {
      setState(() {
        _selectedNationalityCountry = chosen;
        _selectedPhoneCountry = chosen;
        _showNationalityError = false;
      });
    }
  }

  Future<void> _pickPhoneCountry() async {
    final chosen = await _showCountryPickerSheet(
      title: AppStrings.selectCountryCode,
      options: AuthDummyData.countries,
      selected: _selectedPhoneCountry,
      showDialCode: true,
    );
    if (chosen != null && mounted) {
      setState(() {
        _selectedPhoneCountry = chosen;
      });
    }
  }

  void _submitSignup(BuildContext context) {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!_isEgyptian && _selectedNationalityCountry == null) {
      setState(() {
        _showNationalityError = true;
      });
      return;
    }
    if (!isFormValid || !_agreedTerms) return;

    final RegisterRequestModel request;
    if (_isEgyptian) {
      request = RegisterRequestModel(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _normalizePhoneNumber(
          AuthDummyData.egyptCountry.dialCode,
          _mobileController.text,
        ),
        password: _passwordController.text,
        isForeigner: false,
        nationalityArabic: AuthDummyData.egyptCountry.nameArabic,
        nationalityEnglish: AuthDummyData.egyptCountry.nameEnglish,
        nationalIdNumber: _nationalIdController.text.trim(),
        passportNumber: null,
      );
    } else {
      final nationality = _selectedNationalityCountry!;
      request = RegisterRequestModel(
        fullName: _passportNameController.text.trim(),
        email: _foreignerEmailController.text.trim(),
        phoneNumber: _normalizePhoneNumber(
          _selectedPhoneCountry.dialCode,
          _foreignerMobileController.text,
        ),
        password: _foreignerPasswordController.text,
        isForeigner: true,
        nationalityArabic: nationality.nameArabic,
        nationalityEnglish: nationality.nameEnglish,
        nationalIdNumber: null,
        passportNumber: _passportNumberController.text.trim(),
      );
    }

    context.read<AuthCubit>().register(request);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthRegisterSuccess) {
          context.push(
            AppRoutes.otpVerification,
            extra: OtpVerificationArgs(
              email: state.email,
              password: state.password,
            ),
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
                    title: _isEgyptian
                        ? AppStrings.signup
                        : AppStrings.foreignerAccount,
                    onBackTap: () => context.pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AccountTypeToggle(
                      selectedType: _accountType,
                      onChanged: (type) {
                        if (type == _accountType) return;
                        _formKey.currentState?.reset();
                        setState(() {
                          _accountType = type;
                          _showNationalityError = false;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isEgyptian)
                              ..._buildEgyptianFields()
                            else
                              ..._buildForeignerFields(),
                            const SizedBox(height: 14),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _agreedTerms = !_agreedTerms;
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: _agreedTerms
                                            ? AppColors.primary
                                            : AppColors.card,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: _agreedTerms
                                              ? AppColors.primary
                                              : AppColors.line,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: _agreedTerms
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    const Text(
                                      AppStrings.agreeTerms,
                                      style: AppTextStyle.small,
                                    ),
                                  ],
                                ),
                              ),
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
                          text: AppStrings.signup,
                          height: 50,
                          isLoading: isLoading,
                          onPressed: _agreedTerms
                              ? () => _submitSignup(context)
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              AppStrings.alreadyHaveAccount,
                              style: AppTextStyle.small,
                            ),
                            GestureDetector(
                              onTap: () => context.pop(),
                              child: Text(
                                AppStrings.loginNow,
                                style: AppTextStyle.bodyBold.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  List<Widget> _buildEgyptianFields() {
    return [
      CustomTextField(
        label: AppStrings.fullName,
        hintText: AppStrings.fullNameHint,
        controller: _nameController,
        prefixIcon: const Icon(
          Icons.person_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return AppStrings.enterRequiredField;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.nationalId,
        hintText: AppStrings.nationalIdHint,
        controller: _nationalIdController,
        keyboardType: TextInputType.number,
        maxLength: 14,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        prefixIcon: const Icon(
          Icons.badge_outlined,
          size: 20,
          color: AppColors.textMuted,
        ),
        validator: (value) {
          if (value == null || value.trim().length != 14) {
            return AppStrings.invalidNationalId;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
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
          if (value == null || !AppRegex.isEmailValid(value.trim())) {
            return AppStrings.invalidEmail;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomPhoneField(
        label: AppStrings.mobile,
        controller: _mobileController,
        flag: AuthDummyData.egyptCountry.flag,
        dialCode: AuthDummyData.egyptCountry.dialCode,
        hintText: AppStrings.egyptianMobileHint,
        maxLength: 11,
        validator: (value) {
          if (value == null ||
              !AppRegex.isEgyptianLocalMobileValid(value.trim())) {
            return AppStrings.invalidMobile;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.password,
        hintText: AppStrings.passwordMinHint,
        controller: _passwordController,
        obscureText: _obscurePassword,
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
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.confirmPassword,
        hintText: AppStrings.passwordDotsHint,
        controller: _confirmPasswordController,
        obscureText: _obscureConfirmPassword,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
          icon: Icon(
            _obscureConfirmPassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 20,
            color: AppColors.textMuted,
          ),
        ),
        validator: (value) {
          if (value == null || value != _passwordController.text) {
            return AppStrings.passwordsDoNotMatch;
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildForeignerFields() {
    return [
      CustomTextField(
        label: AppStrings.fullNamePassport,
        hintText: AppStrings.asInPassportHint,
        controller: _passportNameController,
        prefixIcon: const Icon(
          Icons.person_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return AppStrings.enterRequiredField;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomPickerField(
        label: AppStrings.nationality,
        value: _selectedNationalityCountry != null
            ? '${_selectedNationalityCountry!.flag}  ${_selectedNationalityCountry!.displayNationality}'
            : AppStrings.selectNationality,
        isPlaceholder: _selectedNationalityCountry == null,
        onTap: _pickNationality,
      ),
      if (_showNationalityError) ...[
        const SizedBox(height: 6),
        Text(
          AppStrings.selectNationalityError,
          style: AppTextStyle.caption.copyWith(color: AppColors.error),
        ),
      ],
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.passportNumber,
        hintText: AppStrings.passportHint,
        controller: _passportNumberController,
        prefixIcon: const Icon(
          Icons.badge_outlined,
          size: 20,
          color: AppColors.textMuted,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return AppStrings.enterRequiredField;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.emailBilingual,
        hintText: AppStrings.emailHint,
        controller: _foreignerEmailController,
        keyboardType: TextInputType.emailAddress,
        prefixIcon: const Icon(
          Icons.mail_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        validator: (value) {
          if (value == null || !AppRegex.isEmailValid(value.trim())) {
            return AppStrings.invalidEmail;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomPhoneField(
        label: AppStrings.mobileBilingual,
        controller: _foreignerMobileController,
        flag: _selectedPhoneCountry.flag,
        dialCode: _selectedPhoneCountry.dialCode,
        hintText: AppStrings.foreignMobileHint,
        maxLength: 15,
        onCountryTap: _pickPhoneCountry,
        validator: (value) {
          if (value == null || value.trim().length < 6) {
            return AppStrings.enterRequiredField;
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.passwordBilingual,
        hintText: AppStrings.passwordMinHint,
        controller: _foreignerPasswordController,
        obscureText: _obscureForeignerPassword,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _obscureForeignerPassword = !_obscureForeignerPassword;
            });
          },
          icon: Icon(
            _obscureForeignerPassword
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
      const SizedBox(height: 12),
      CustomTextField(
        label: AppStrings.confirmPasswordBilingual,
        hintText: AppStrings.passwordDotsHint,
        controller: _foreignerConfirmPasswordController,
        obscureText: _obscureForeignerConfirmPassword,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _obscureForeignerConfirmPassword =
                  !_obscureForeignerConfirmPassword;
            });
          },
          icon: Icon(
            _obscureForeignerConfirmPassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 20,
            color: AppColors.textMuted,
          ),
        ),
        validator: (value) {
          if (value == null || value != _foreignerPasswordController.text) {
            return AppStrings.passwordsDoNotMatch;
          }
          return null;
        },
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.sky,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          AppStrings.passportNote,
          style: AppTextStyle.smallSemiBold.copyWith(
            color: AppColors.ink,
          ),
        ),
      ),
    ];
  }
}
