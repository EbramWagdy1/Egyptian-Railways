import 'package:egyptianrailways/core/localization/locale_cubit.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/app_snack_bar.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/account/data/account_dummy_data.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/account/model/account_model.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_menu_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_profile_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_support_card.dart';
import 'package:egyptianrailways/features/account/view/widgets/account_top_bar.dart';
import 'package:egyptianrailways/features/account/view/widgets/edit_profile_bottom_sheet.dart';
import 'package:egyptianrailways/features/account/view/widgets/saved_passengers_sheet.dart';
import 'package:egyptianrailways/features/account/view_model/account_cubit.dart';
import 'package:egyptianrailways/features/account/view_model/account_state.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_cubit.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_state.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthCubit>()),
        BlocProvider(create: (_) => getIt<AccountCubit>()..loadAccount()),
      ],
      child: const _AccountViewBody(),
    );
  }
}

class _AccountViewBody extends StatelessWidget {
  const _AccountViewBody();

  Future<void> _openSavedPassengers(
    BuildContext context,
    List<PassengerModel> passengers,
  ) async {
    final accountCubit = context.read<AccountCubit>();
    final shouldAdd = await showAccountSavedPassengersSheet(
      context,
      passengers: passengers,
      onDeletePassenger: accountCubit.deletePassenger,
    );
    if (shouldAdd != true || !context.mounted) return;
    await _openAddPassenger(context);
  }

  Future<void> _openAddPassenger(BuildContext context) async {
    final added = await context.push<PassengerModel>(AppRoutes.addPassenger);
    if (added == null || !context.mounted) return;
    context.read<AccountCubit>().savePassenger(added);
  }

  Future<void> _openEditProfile(
    BuildContext context,
    AccountUserModel user,
  ) async {
    final result = await showEditProfileBottomSheet(context, user: user);
    if (result == null || !context.mounted) return;
    context.read<AccountCubit>().updateProfile(
      fullName: result.fullName,
      email: result.email,
      phoneNumber: result.phoneNumber,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AccountDummyData.defaultSettings;
    final locale = context.watch<LocaleCubit>().state;
    final currentLanguage = locale.languageCode == 'en'
        ? AppStrings.englishLanguage
        : AppStrings.arabicLanguage;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLogoutSuccess) {
          getIt<AccountRepository>().clearCache();
          getIt<TicketsRepository>().clearCache(notify: false);
          AppSnackBar.success(context, AppStrings.logoutSuccess);
          context.go(AppRoutes.login);
        } else if (state is AuthError) {
          getIt<AccountRepository>().clearCache();
          getIt<TicketsRepository>().clearCache(notify: false);
          context.go(AppRoutes.login);
        }
      },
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
                  child: BlocConsumer<AccountCubit, AccountState>(
                    listener: (context, state) {
                      if (state is AccountLoaded) {
                        if (state.successMessage != null) {
                          AppSnackBar.success(context, state.successMessage!);
                        } else if (state.errorMessage != null) {
                          AppSnackBar.error(context, state.errorMessage!);
                        }
                        if (state.emailConfirmationRequired) {
                          final cubit = context.read<AccountCubit>();
                          cubit.clearEmailConfirmation();
                          context
                              .push<bool>(
                                AppRoutes.otpVerification,
                                extra: OtpVerificationArgs(
                                  email: state.user.email,
                                  isProfileUpdate: true,
                                ),
                              )
                              .then((confirmed) {
                                if (confirmed == true && context.mounted) {
                                  cubit.loadAccount(forceRefresh: true);
                                }
                              });
                        }
                      }
                    },
                    builder: (context, state) {
                      if (state is AccountLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (state is AccountLoadError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  state.message,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyle.body,
                                ),
                                const SizedBox(height: 16),
                                CustomButton(
                                  text: AppStrings.retryConnection,
                                  width: 180,
                                  height: 46,
                                  onPressed: () => context
                                      .read<AccountCubit>()
                                      .loadAccount(forceRefresh: true),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final loaded = state as AccountLoaded;
                      final passengerCount = loaded.savedPassengers.isNotEmpty
                          ? loaded.savedPassengers.length
                          : loaded.user.savedPassengerCount;

                      return RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () => context
                            .read<AccountCubit>()
                            .loadAccount(forceRefresh: true),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AccountProfileCard(
                                user: loaded.user,
                                onEditTap: loaded.isActionLoading
                                    ? null
                                    : () => _openEditProfile(
                                        context,
                                        loaded.user,
                                      ),
                              ),
                              const SizedBox(height: 12),
                              AccountMenuCard(
                                savedPassengersCount: passengerCount,
                                language: currentLanguage,
                                onSavedPassengersTap: loaded.isActionLoading
                                    ? null
                                    : () => _openSavedPassengers(
                                        context,
                                        loaded.savedPassengers,
                                      ),
                                onSettingsTap: () =>
                                    context.push(AppRoutes.settings),
                                onSuggestionsTap: () =>
                                    context.push(AppRoutes.complaints),
                                onLogoutTap: () =>
                                    context.read<AuthCubit>().logout(),
                              ),
                              const SizedBox(height: 12),
                              AccountSupportCard(
                                versionShort: settings.versionShort,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
