import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/localization/locale_cubit.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/app_snack_bar.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/account/data/account_dummy_data.dart';
import 'package:egyptianrailways/features/account/view/widgets/delete_account_bottom_sheet.dart';
import 'package:egyptianrailways/features/account/view/widgets/settings_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Material(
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
                  for (final option in options)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        option,
                        style: option == current
                            ? AppTextStyle.bodyBold.copyWith(
                                color: AppColors.primary,
                              )
                            : AppTextStyle.body,
                      ),
                      trailing: option == current
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      onSelected(chosen);
    }
  }

  Future<void> _openDeleteAccount() async {
    final deletedMessage = await showDeleteAccountBottomSheet(context);
    if (deletedMessage == null || !mounted) return;
    AppSnackBar.success(context, deletedMessage);
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final currentLanguage = locale.languageCode == 'en'
        ? AppStrings.englishLanguage
        : AppStrings.arabicLanguage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  CustomCircleIconButton(
                    assetPath: AppAssets.iconBack,
                    backgroundColor: AppColors.sky,
                    iconColor: AppColors.ink,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.settings,
                    style: AppTextStyle.h3,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsSectionCard(
                      sectionTitle: AppStrings.general,
                      items: [
                        SettingsRowItem(
                          title: AppStrings.language,
                          trailingValue: currentLanguage,
                          showChevron: true,
                          onTap: () => _pickOption(
                            title: AppStrings.language,
                            options: const [
                              AppStrings.arabicLanguage,
                              AppStrings.englishLanguage,
                            ],
                            current: currentLanguage,
                            onSelected: (v) {
                              final nextLocale =
                                  v == AppStrings.englishLanguage
                                      ? const Locale('en')
                                      : const Locale('ar');
                              context.read<LocaleCubit>().setLocale(nextLocale);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SettingsSectionCard(
                      sectionTitle: AppStrings.security,
                      items: [
                        SettingsRowItem(
                          title: AppStrings.changePassword,
                          showChevron: true,
                          onTap: () => context.push(AppRoutes.forgotPassword),
                        ),
                        SettingsRowItem(
                          title: AppL10n.isArabic
                              ? 'حذف الحساب نهائياً'
                              : 'Delete Account',
                          titleColor: AppColors.error,
                          showChevron: true,
                          onTap: _openDeleteAccount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SettingsSectionCard(
                      sectionTitle: AppStrings.aboutApp,
                      items: [
                        SettingsRowItem(
                          title: AppStrings.version,
                          trailingValue:
                              AccountDummyData.defaultSettings.versionFull,
                        ),
                        SettingsRowItem(
                          title: AppStrings.termsAndConditions,
                          showChevron: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
