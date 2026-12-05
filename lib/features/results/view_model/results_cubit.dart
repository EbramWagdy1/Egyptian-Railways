import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/results/data/results_repository.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/results/view_model/results_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit(this._repository) : super(const ResultsInitial());

  final ResultsRepository _repository;

  Future<void> searchTrips({
    required ResultsArgs args,
    DateTime? overrideDate,
  }) async {
    if (isClosed) return;
    emit(const ResultsLoading());

    try {
      final trains = await _repository.searchTrips(
        fromStation: args.fromStation,
        toStation: args.toStation,
        departureDate: overrideDate ?? args.departureDate,
        returnDate: args.returnDate,
        isRoundTrip: args.isRoundTrip,
        fromStationId: args.fromStationId,
        toStationId: args.toStationId,
      );
      if (isClosed) return;

      final notified = trains
          .where((t) => t.isAlertSubscribed)
          .map((t) => _alertKey(t))
          .toSet();

      emit(
        ResultsLoaded(
          trains: trains,
          notifiedIds: notified,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(ResultsError(message: ApiErrorHandler.parseError(error)));
      }
    }
  }

  String _alertKey(TrainResultModel train) =>
      train.tripRunId.isNotEmpty ? train.tripRunId : train.trainNumber;

  Future<void> toggleSeatAlert(TrainResultModel train) async {
    final current = state;
    if (current is! ResultsLoaded || isClosed) return;

    final key = _alertKey(train);
    if (current.alertLoadingIds.contains(key)) return;

    final isCurrentlyNotified = current.notifiedIds.contains(key);
    final nextLoading = Set<String>.from(current.alertLoadingIds)..add(key);

    emit(
      current.copyWith(
        alertLoadingIds: nextLoading,
        clearActionError: true,
      ),
    );

    try {
      if (isCurrentlyNotified) {
        await _repository.unsubscribeSeatAlert(key);
      } else {
        await _repository.subscribeSeatAlert(key);
      }
      if (isClosed) return;

      final latest = state;
      if (latest is! ResultsLoaded) return;

      final updatedNotified = Set<String>.from(latest.notifiedIds);
      if (isCurrentlyNotified) {
        updatedNotified.remove(key);
      } else {
        updatedNotified.add(key);
      }
      final updatedLoading = Set<String>.from(latest.alertLoadingIds)
        ..remove(key);

      emit(
        latest.copyWith(
          notifiedIds: updatedNotified,
          alertLoadingIds: updatedLoading,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final latest = state;
      if (latest is! ResultsLoaded) return;

      final updatedLoading = Set<String>.from(latest.alertLoadingIds)
        ..remove(key);
      emit(
        latest.copyWith(
          alertLoadingIds: updatedLoading,
          actionErrorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  void clearActionError() {
    final current = state;
    if (current is ResultsLoaded && current.actionErrorMessage != null) {
      emit(current.copyWith(clearActionError: true));
    }
  }
}
