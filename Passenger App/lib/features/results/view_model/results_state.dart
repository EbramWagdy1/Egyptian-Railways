import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';

sealed class ResultsState {
  const ResultsState();
}

final class ResultsInitial extends ResultsState {
  const ResultsInitial();
}

final class ResultsLoading extends ResultsState {
  const ResultsLoading();
}

final class ResultsLoaded extends ResultsState {
  const ResultsLoaded({
    required this.trains,
    this.notifiedIds = const {},
    this.alertLoadingIds = const {},
    this.actionErrorMessage,
    this.isQuickBooking = false,
    this.confirmedBooking,
    this.bookedTrain,
  });

  final List<TrainResultModel> trains;
  final Set<String> notifiedIds;
  final Set<String> alertLoadingIds;
  final String? actionErrorMessage;
  final bool isQuickBooking;
  final BookingConfirmationResult? confirmedBooking;
  final TrainResultModel? bookedTrain;

  ResultsLoaded copyWith({
    List<TrainResultModel>? trains,
    Set<String>? notifiedIds,
    Set<String>? alertLoadingIds,
    String? actionErrorMessage,
    bool clearActionError = false,
    bool? isQuickBooking,
    BookingConfirmationResult? confirmedBooking,
    TrainResultModel? bookedTrain,
    bool clearConfirmedBooking = false,
  }) {
    return ResultsLoaded(
      trains: trains ?? this.trains,
      notifiedIds: notifiedIds ?? this.notifiedIds,
      alertLoadingIds: alertLoadingIds ?? this.alertLoadingIds,
      actionErrorMessage: clearActionError
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
      isQuickBooking: isQuickBooking ?? this.isQuickBooking,
      confirmedBooking: clearConfirmedBooking
          ? null
          : (confirmedBooking ?? this.confirmedBooking),
      bookedTrain: clearConfirmedBooking
          ? null
          : (bookedTrain ?? this.bookedTrain),
    );
  }
}

final class ResultsError extends ResultsState {
  const ResultsError({required this.message});

  final String message;
}
