import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/account/view_model/account_state.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountCubit extends Cubit<AccountState> {
  AccountCubit({required this.repository, required this.passengersStore})
    : super(const AccountLoading());

  final AccountRepository repository;
  final SavedPassengersStore passengersStore;

  Future<void> loadAccount({bool forceRefresh = false}) async {
    if (!forceRefresh && repository.cachedUser != null) {
      final cachedPassengers =
          repository.cachedPassengers ?? const <PassengerModel>[];
      passengersStore.setPassengers(
        cachedPassengers,
        accountOwnerName: repository.cachedUser!.fullName,
      );
      if (!isClosed) {
        emit(
          AccountLoaded(
            user: repository.cachedUser!,
            savedPassengers: cachedPassengers,
          ),
        );
      }
      return;
    }

    final current = state;
    if (current is! AccountLoaded && !isClosed) {
      emit(const AccountLoading());
    }

    try {
      final user = await repository.getAccountSummary(
        forceRefresh: forceRefresh,
      );
      List<PassengerModel> passengers = passengersStore.value;
      try {
        final remotePassengers = await repository.getSavedPassengers(
          forceRefresh: forceRefresh,
        );
        passengers = remotePassengers;
        passengersStore.setPassengers(
          remotePassengers,
          accountOwnerName: user.fullName,
        );
      } catch (_) {
        // Keep locally cached passengers if passengers list fails independently.
      }

      if (!isClosed) {
        emit(AccountLoaded(user: user, savedPassengers: passengers));
      }
    } catch (error) {
      if (isClosed) return;
      final message = ApiErrorHandler.parseError(error);
      if (current is AccountLoaded) {
        emit(current.copyWith(errorMessage: message, clearMessages: false));
      } else {
        emit(AccountLoadError(message: message));
      }
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    final current = state;
    if (current is! AccountLoaded || isClosed) return;

    emit(
      current.copyWith(
        isActionLoading: true,
        clearMessages: true,
        emailConfirmationRequired: false,
      ),
    );

    final emailChanged =
        email.trim().toLowerCase() != current.user.email.trim().toLowerCase();

    try {
      final result = await repository.updateProfile(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
      );
      var updatedUser = current.user.copyWith(
        fullName: result.fullName.isNotEmpty ? result.fullName : fullName,
        email: result.email.isNotEmpty ? result.email : email,
        phoneNumber: result.phoneNumber.isNotEmpty
            ? result.phoneNumber
            : phoneNumber,
      );
      try {
        updatedUser = await repository.getAccountSummary(forceRefresh: true);
      } catch (_) {
        repository.updateCachedUser(updatedUser);
      }
      if (!isClosed) {
        emit(
          current.copyWith(
            user: updatedUser,
            isActionLoading: false,
            successMessage: AppStrings.profileUpdatedSuccess,
            emailConfirmationRequired:
                result.emailConfirmationRequired || emailChanged,
          ),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          current.copyWith(
            isActionLoading: false,
            errorMessage: ApiErrorHandler.parseError(error),
          ),
        );
      }
    }
  }

  Future<void> savePassenger(PassengerModel passenger) async {
    final current = state;
    if (current is! AccountLoaded || isClosed) return;

    emit(
      current.copyWith(
        isActionLoading: true,
        clearMessages: true,
        emailConfirmationRequired: false,
      ),
    );

    try {
      final saved = await repository.savePassenger(passenger);
      passengersStore.addPassenger(saved);
      final updatedList = List<PassengerModel>.from(current.savedPassengers)
        ..add(saved);
      final updatedUser = current.user.copyWith(
        savedPassengerCount: updatedList.length,
      );
      repository.updateCachedUser(updatedUser);
      repository.updateCachedPassengers(updatedList);
      if (!isClosed) {
        emit(
          current.copyWith(
            user: updatedUser,
            savedPassengers: updatedList,
            isActionLoading: false,
            successMessage: AppStrings.passengerAdded,
          ),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          current.copyWith(
            isActionLoading: false,
            errorMessage: ApiErrorHandler.parseError(error),
          ),
        );
      }
    }
  }

  Future<String?> deletePassenger(PassengerModel passenger) async {
    final id = passenger.id?.trim() ?? '';
    final current = state;
    if (id.isEmpty || current is! AccountLoaded || isClosed) return null;

    emit(
      current.copyWith(
        isActionLoading: true,
        clearMessages: true,
        emailConfirmationRequired: false,
      ),
    );

    try {
      final message = await repository.deleteSavedPassenger(id);
      passengersStore.removePassengerById(id);
      final updatedList = current.savedPassengers
          .where((p) => p.id != id)
          .toList();
      final updatedUser = current.user.copyWith(
        savedPassengerCount: updatedList.length,
      );
      repository.updateCachedUser(updatedUser);
      repository.updateCachedPassengers(updatedList);
      if (!isClosed) {
        emit(
          current.copyWith(
            user: updatedUser,
            savedPassengers: updatedList,
            isActionLoading: false,
          ),
        );
      }
      return message;
    } catch (_) {
      if (!isClosed) {
        emit(current.copyWith(isActionLoading: false));
      }
      rethrow;
    }
  }

  void clearEmailConfirmation() {
    final current = state;
    if (current is AccountLoaded &&
        current.emailConfirmationRequired &&
        !isClosed) {
      emit(current.copyWith(emailConfirmationRequired: false));
    }
  }
}
