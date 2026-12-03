import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/data/account_dummy_data.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_menu_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_profile_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_support_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_top_bar.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  final SavedPassengersStore _passengersStore = getIt<SavedPassengersStore>();

  Future<void> _openAddPassenger() async {
    final added = await context.push<PassengerModel>(AppRoutes.addPassenger);
    if (added == null || !mounted) return;
    _passengersStore.addPassenger(added);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.passengerAdded)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const settings = AccountDummyData.defaultSettings;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountTopBar(
                onSettingsTap: () => context.push(AppRoutes.settings),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AccountProfileCard(user: AccountDummyData.user),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<List<PassengerModel>>(
                        valueListenable: _passengersStore,
                        builder: (context, passengers, _) {
                          return AccountMenuCard(
                            savedPassengersCount: passengers.length,
                            biometricEnabled: settings.biometricEnabled,
                            language: settings.language,
                            fontSize: settings.fontSize,
                            onSavedPassengersTap: _openAddPassenger,
                            onSettingsTap: () =>
                                context.push(AppRoutes.settings),
                            onSuggestionsTap: () {},
                            onLogoutTap: () => context.go(AppRoutes.login),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      AccountSupportCard(
                        versionShort: settings.versionShort,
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
