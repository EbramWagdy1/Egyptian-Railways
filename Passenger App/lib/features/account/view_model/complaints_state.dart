import 'package:egyptianrailways/features/account/model/complaint_model.dart';

class ComplaintsState {
  const ComplaintsState({
    this.complaints = const [],
    this.isLoadingList = false,
    this.listError,
    this.isSubmitting = false,
    this.submitSuccess = false,
    this.submitError,
  });

  final List<ComplaintModel> complaints;
  final bool isLoadingList;
  final String? listError;
  final bool isSubmitting;
  final bool submitSuccess;
  final String? submitError;

  ComplaintsState copyWith({
    List<ComplaintModel>? complaints,
    bool? isLoadingList,
    String? listError,
    bool? isSubmitting,
    bool? submitSuccess,
    String? submitError,
    bool clearListError = false,
    bool clearSubmitFeedback = false,
  }) {
    return ComplaintsState(
      complaints: complaints ?? this.complaints,
      isLoadingList: isLoadingList ?? this.isLoadingList,
      listError: clearListError ? null : (listError ?? this.listError),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitSuccess:
          clearSubmitFeedback ? false : (submitSuccess ?? this.submitSuccess),
      submitError:
          clearSubmitFeedback ? null : (submitError ?? this.submitError),
    );
  }
}
