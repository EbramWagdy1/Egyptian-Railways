import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/auth/data/auth_repository.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view_model/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  Future<void> _runAction(Future<void> Function() action) async {
    if (isClosed) return;
    emit(const AuthLoading());
    try {
      await action();
    } catch (error) {
      if (!isClosed) {
        emit(AuthError(message: ApiErrorHandler.parseError(error)));
      }
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) =>
      _runAction(() async {
        await _repository.login(email: email, password: password);
        if (!isClosed) emit(const AuthLoginSuccess());
      });

  Future<void> register(RegisterRequestModel request) => _runAction(() async {
        await _repository.register(request);
        if (!isClosed) {
          emit(
            AuthRegisterSuccess(
              email: request.email,
              password: request.password,
            ),
          );
        }
      });

  Future<void> confirmEmail({
    required String email,
    required String code,
    String? password,
  }) =>
      _runAction(() async {
        await _repository.confirmEmail(email: email, code: code);
        var autoLoggedIn = false;
        if (password != null && password.isNotEmpty) {
          try {
            await _repository.login(email: email, password: password);
            autoLoggedIn = true;
          } catch (_) {
            autoLoggedIn = false;
          }
        }
        if (!isClosed) {
          emit(AuthConfirmEmailSuccess(autoLoggedIn: autoLoggedIn));
        }
      });

  Future<void> resendConfirmationCode({required String email}) =>
      _runAction(() async {
        await _repository.resendConfirmationCode(email: email);
        if (!isClosed) emit(const AuthResendCodeSuccess());
      });

  Future<void> forgotPassword({required String email}) => _runAction(() async {
        await _repository.forgotPassword(email: email);
        if (!isClosed) emit(AuthForgotPasswordSuccess(email: email));
      });

  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) =>
      _runAction(() async {
        await _repository.verifyResetCode(email: email, code: code);
        if (!isClosed) {
          emit(AuthVerifyResetCodeSuccess(email: email, code: code));
        }
      });

  Future<void> resendResetCode({required String email}) => _runAction(() async {
        await _repository.resendResetCode(email: email);
        if (!isClosed) emit(const AuthResendCodeSuccess());
      });

  Future<void> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) =>
      _runAction(() async {
        await _repository.resetPassword(
          email: email,
          otpCode: otpCode,
          newPassword: newPassword,
        );
        if (!isClosed) emit(const AuthResetPasswordSuccess());
      });

  Future<void> logout() => _runAction(() async {
        await _repository.logout();
        if (!isClosed) emit(const AuthLogoutSuccess());
      });
}
