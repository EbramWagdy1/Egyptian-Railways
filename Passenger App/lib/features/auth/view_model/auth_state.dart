sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthLoginSuccess extends AuthState {
  const AuthLoginSuccess();
}

final class AuthRegisterSuccess extends AuthState {
  const AuthRegisterSuccess({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

final class AuthConfirmEmailSuccess extends AuthState {
  const AuthConfirmEmailSuccess({this.autoLoggedIn = false});

  final bool autoLoggedIn;
}

final class AuthResendCodeSuccess extends AuthState {
  const AuthResendCodeSuccess();
}

final class AuthForgotPasswordSuccess extends AuthState {
  const AuthForgotPasswordSuccess({required this.email});

  final String email;
}

final class AuthVerifyResetCodeSuccess extends AuthState {
  const AuthVerifyResetCodeSuccess({
    required this.email,
    required this.code,
  });

  final String email;
  final String code;
}

final class AuthResetPasswordSuccess extends AuthState {
  const AuthResetPasswordSuccess();
}

final class AuthLogoutSuccess extends AuthState {
  const AuthLogoutSuccess();
}

final class AuthError extends AuthState {
  const AuthError({required this.message});

  final String message;
}
