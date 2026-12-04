sealed class SplashState {
  const SplashState();
}

final class SplashLoading extends SplashState {
  const SplashLoading();
}

final class SplashNoInternet extends SplashState {
  const SplashNoInternet();
}

final class SplashServerError extends SplashState {
  const SplashServerError({this.message});

  final String? message;
}

final class SplashNavigateToOnboarding extends SplashState {
  const SplashNavigateToOnboarding();
}

final class SplashNavigateToLogin extends SplashState {
  const SplashNavigateToLogin();
}

final class SplashNavigateToHome extends SplashState {
  const SplashNavigateToHome();
}
