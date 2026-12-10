import 'package:egyptianrailways/features/account/model/account_model.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

sealed class AccountState {
  const AccountState();
}

final class AccountLoading extends AccountState {
  const AccountLoading();
}

final class AccountLoadError extends AccountState {
  const AccountLoadError({required this.message});

  final String message;
}

final class AccountLoaded extends AccountState {
  const AccountLoaded({
    required this.user,
    required this.savedPassengers,
    this.isActionLoading = false,
    this.successMessage,
    this.errorMessage,
    this.emailConfirmationRequired = false,
  });

  final AccountUserModel user;
  final List<PassengerModel> savedPassengers;
  final bool isActionLoading;
  final String? successMessage;
  final String? errorMessage;
  final bool emailConfirmationRequired;

  AccountLoaded copyWith({
    AccountUserModel? user,
    List<PassengerModel>? savedPassengers,
    bool? isActionLoading,
    String? successMessage,
    String? errorMessage,
    bool? emailConfirmationRequired,
    bool clearMessages = false,
  }) {
    return AccountLoaded(
      user: user ?? this.user,
      savedPassengers: savedPassengers ?? this.savedPassengers,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      emailConfirmationRequired:
          emailConfirmationRequired ??
          (clearMessages ? false : this.emailConfirmationRequired),
    );
  }
}
