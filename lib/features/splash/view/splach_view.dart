import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/offline_view.dart';
import 'package:egyptianrailways/core/widgets/server_error_view.dart';
import 'package:egyptianrailways/features/splash/data/splash_repository.dart';
import 'package:egyptianrailways/features/splash/view/widget/splash_loader.dart';
import 'package:egyptianrailways/features/splash/view_model/splash_cubit.dart';
import 'package:egyptianrailways/features/splash/view_model/splash_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SplachView extends StatelessWidget {
  const SplachView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SplashCubit(getIt<SplashRepository>())..checkAppStartup(),
      child: const _SplashViewBody(),
    );
  }
}

class _SplashViewBody extends StatelessWidget {
  const _SplashViewBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashNavigateToHome) {
          context.go(AppRoutes.home);
        } else if (state is SplashNavigateToLogin) {
          context.go(AppRoutes.login);
        } else if (state is SplashNavigateToOnboarding) {
          context.go(AppRoutes.onBoarding);
        }
      },
      builder: (context, state) {
        if (state is SplashNoInternet) {
          return OfflineView(
            onRetry: () => context.read<SplashCubit>().retry(),
            onViewSavedTickets: () => context.push(AppRoutes.savedTickets),
          );
        }

        if (state is SplashServerError) {
          return ServerErrorView(
            message: state.message,
            onRetry: () => context.read<SplashCubit>().retry(),
          );
        }

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                AppAssets.splashBackground,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox.shrink();
                },
              ),
              Align(
                alignment: const Alignment(0, -0.15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AppAssets.logo,
                      width: 210,
                      height: 71,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      AppStrings.appName,
                      style: AppTextStyle.splashTitle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 54,
                child: SafeArea(
                  top: false,
                  child: SplashLoader(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
