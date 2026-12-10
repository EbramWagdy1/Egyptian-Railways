import 'package:egyptianrailways/features/splash/data/splash_repository.dart';
import 'package:egyptianrailways/features/splash/view_model/splash_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._repository) : super(const SplashLoading());

  final SplashRepository _repository;

  Future<void> checkAppStartup({bool withMinDelay = true}) async {
    if (isClosed) return;
    emit(const SplashLoading());

    final minDelay = withMinDelay
        ? Future<void>.delayed(const Duration(milliseconds: 1500))
        : Future<void>.value();

    final hasInternet = await _repository.hasInternetConnection();
    if (!hasInternet) {
      await minDelay;
      if (!isClosed) emit(const SplashNoInternet());
      return;
    }

    final isServerHealthy = await _repository.checkServerHealth();
    await minDelay;
    if (isClosed) return;

    if (!isServerHealthy) {
      emit(const SplashServerError());
      return;
    }

    if (!_repository.isOnboardingVisited()) {
      emit(const SplashNavigateToOnboarding());
    } else if (await _repository.isLoggedIn()) {
      if (!isClosed) emit(const SplashNavigateToHome());
    } else {
      if (!isClosed) emit(const SplashNavigateToLogin());
    }
  }

  Future<void> retry() => checkAppStartup(withMinDelay: false);
}
