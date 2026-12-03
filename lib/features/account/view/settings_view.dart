import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/account/data/account_dummy_data.dart';
import 'package:egyptianrailways/features/account/view/widgets/settings_section_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late String _language;
  late String _theme;
  late String _fontSize;
  late bool _biometricEnabled;
  late bool _delayAlertsEnabled;
  late bool _preTripReminderEnabled;
  late bool _stationNewsEnabled;

  @override
  void initState() {
    super.initState();
    const defaults = AccountDummyData.defaultSettings;
    _language = defaults.language;
    _theme = defaults.theme;
    _fontSize = defaults.fontSize;
    _biometricEnabled = defaults.biometricEnabled;
    _delayAlertsEnabled = defaults.delayAlertsEnabled;
    _preTripReminderEnabled = defaults.preTripReminderEnabled;
    _stationNewsEnabled = defaults.stationNewsEnabled;
  }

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
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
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
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      onSelected(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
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
                    const Text(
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
                            trailingValue: _language,
                            showChevron: true,
                            onTap: () => _pickOption(
                              title: AppStrings.language,
                              options: const [
                                AppStrings.arabicLanguage,
                                AppStrings.englishLanguage,
                              ],
                              current: _language,
                              onSelected: (v) => setState(() => _language = v),
                            ),
                          ),
                          SettingsRowItem(
                            title: AppStrings.theme,
                            trailingValue: _theme,
                            showChevron: true,
                            onTap: () => _pickOption(
                              title: AppStrings.theme,
                              options: const [
                                AppStrings.themeLight,
                                AppStrings.themeDark,
                              ],
                              current: _theme,
                              onSelected: (v) => setState(() => _theme = v),
                            ),
                          ),
                          SettingsRowItem(
                            title: AppStrings.fontSize,
                            trailingValue: _fontSize,
                            showChevron: true,
                            onTap: () => _pickOption(
                              title: AppStrings.fontSize,
                              options: const [
                                AppStrings.fontSizeSmall,
                                AppStrings.fontSizeMedium,
                                AppStrings.fontSizeLarge,
                              ],
                              current: _fontSize,
                              onSelected: (v) => setState(() => _fontSize = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SettingsSectionCard(
                        sectionTitle: AppStrings.security,
                        items: [
                          SettingsRowItem(
                            title: AppStrings.loginWithBiometric,
                            toggleValue: _biometricEnabled,
                            onToggleChanged: (v) =>
                                setState(() => _biometricEnabled = v),
                          ),
                          SettingsRowItem(
                            title: AppStrings.changePin,
                            showChevron: true,
                            onTap: () {},
                          ),
                          SettingsRowItem(
                            title: AppStrings.changePassword,
                            showChevron: true,
                            onTap: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SettingsSectionCard(
                        sectionTitle: AppStrings.alerts,
                        items: [
                          SettingsRowItem(
                            title: AppStrings.delayAndPlatformChange,
                            toggleValue: _delayAlertsEnabled,
                            onToggleChanged: (v) =>
                                setState(() => _delayAlertsEnabled = v),
                          ),
                          SettingsRowItem(
                            title: AppStrings.remindBeforeTrip,
                            toggleValue: _preTripReminderEnabled,
                            onToggleChanged: (v) =>
                                setState(() => _preTripReminderEnabled = v),
                          ),
                          SettingsRowItem(
                            title: AppStrings.stationNews,
                            toggleValue: _stationNewsEnabled,
                            onToggleChanged: (v) =>
                                setState(() => _stationNewsEnabled = v),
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
      ),
    );
  }
}
