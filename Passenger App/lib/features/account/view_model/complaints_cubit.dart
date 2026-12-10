import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/account/model/complaint_model.dart';
import 'package:egyptianrailways/features/account/view_model/complaints_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ComplaintsCubit extends Cubit<ComplaintsState> {
  ComplaintsCubit({required this.repository})
      : super(const ComplaintsState(isLoadingList: true));

  final AccountRepository repository;

  Future<void> loadComplaints() async {
    if (isClosed) return;
    emit(state.copyWith(isLoadingList: true, clearListError: true));

    try {
      final list = await repository.getComplaints();
      if (isClosed) return;
      emit(state.copyWith(complaints: list, isLoadingList: false));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingList: false,
          listError: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  Future<void> submitComplaint({
    required String type,
    required String message,
    String? ticketId,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(isSubmitting: true, clearSubmitFeedback: true));

    try {
      final created = await repository.submitComplaint(
        SubmitComplaintRequest(
          ticketId: ticketId,
          type: type,
          message: message,
        ),
      );
      if (isClosed) return;

      if (created != null) {
        final updated = [created, ...state.complaints];
        emit(
          state.copyWith(
            complaints: updated,
            isSubmitting: false,
            submitSuccess: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isSubmitting: false,
            submitSuccess: true,
          ),
        );
        await loadComplaints();
      }
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          submitError: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  void clearFeedback() {
    if (isClosed) return;
    emit(state.copyWith(clearSubmitFeedback: true));
  }
}
