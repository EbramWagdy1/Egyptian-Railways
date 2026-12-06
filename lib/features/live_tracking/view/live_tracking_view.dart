import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/booked_train_switcher.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/live_tracking_top_bar.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/manual_report_bottom_sheet.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/next_station_banner_card.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/route_stations_timeline_card.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/share_train_location_sheet.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/train_speed_share_card.dart';
import 'package:egyptianrailways/features/live_tracking/view/widgets/trip_progress_card.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_cubit.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_state.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LiveTrackingView extends StatelessWidget {
  const LiveTrackingView({super.key});

  Future<void> _shareTrip(
    BuildContext context,
    LiveTrackingModel tracking,
  ) async {
    final summary =
        '${AppStrings.trackTrainNumber(tracking.trainNumber)} · '
        '${AppStrings.nextStation}: ${tracking.nextStationName} (${tracking.nextStationTime}) · '
        '${AppStrings.expectedArrival}: ${tracking.expectedArrivalTime}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.tripShareCopied),
        ),
      );
  }

  Future<void> _onShareTap(
    BuildContext context,
    LiveTrackingState state,
    LiveTrackingModel tracking,
  ) async {
    final cubit = context.read<LiveTrackingCubit>();
    final choice = await ShareTrainLocationSheet.show(
      context,
      currentMode: state.locationShareMode,
    );
    if (choice == null || !context.mounted) return;

    switch (choice) {
      case ShareTrainLocationChoice.continuous:
        await cubit.startContinuousLocationSharing();
      case ShareTrainLocationChoice.once:
        await cubit.shareLocationOnce();
      case ShareTrainLocationChoice.manual:
        await _openManualReport(context, tracking.stations);
      case ShareTrainLocationChoice.copySummary:
        await _shareTrip(context, tracking);
    }
  }

  Future<void> _openManualReport(
    BuildContext context,
    List<TrackingStationModel> stations,
  ) async {
    final cubit = context.read<LiveTrackingCubit>();
    final result = await ManualReportBottomSheet.show(
      context,
      stations: stations,
    );
    if (result == null || !context.mounted) return;
    await cubit.submitManualReport(
      stationId: result.stationId,
      stationName: result.stationName,
      status: result.status,
      delayMinutes: result.delayMinutes,
      note: result.note,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: BlocConsumer<LiveTrackingCubit, LiveTrackingState>(
            listenWhen: (prev, curr) =>
                curr.feedbackMessage != null &&
                curr.feedbackMessage != prev.feedbackMessage,
            listener: (context, state) {
              final message = state.feedbackMessage;
              if (message == null) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: state.feedbackIsError
                        ? AppColors.error
                        : AppColors.ink,
                  ),
                );
              context.read<LiveTrackingCubit>().clearFeedback();
            },
            builder: (context, state) {
              if (state.isLoading && state.bookedTrains.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (state.bookedTrains.isEmpty) {
                if (state.errorMessage != null) {
                  return _TrackingErrorState(
                    message: state.errorMessage!,
                    onRetry: () => context
                        .read<LiveTrackingCubit>()
                        .loadBookedTrains(forceRefresh: true),
                  );
                }
                return _EmptyTrackingState(
                  onBookTap: () => context.go(AppRoutes.home),
                  onRefresh: () => context
                      .read<LiveTrackingCubit>()
                      .loadBookedTrains(forceRefresh: true),
                );
              }

              final selectedTrain = state.selectedTrain!;
              final tracking = state.tracking;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LiveTrackingTopBar(
                    trainNumber:
                        tracking?.trainNumber ?? selectedTrain.trainNumber,
                    statusLabel: tracking?.statusLabel ?? AppStrings.onTime,
                    isOnTime: tracking?.isOnTime ?? true,
                  ),
                  if (state.bookedTrains.length > 1) ...[
                    BookedTrainSwitcher(
                      trains: state.bookedTrains,
                      selectedTripRunId: selectedTrain.tripRunId,
                      onSelectTrain: (tripRunId) => context
                          .read<LiveTrackingCubit>()
                          .selectTrain(tripRunId),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => context
                          .read<LiveTrackingCubit>()
                          .loadBookedTrains(forceRefresh: true),
                      child: _buildBody(context, state, tracking),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    LiveTrackingState state,
    LiveTrackingModel? tracking,
  ) {
    if (state.isLoadingTracking && tracking == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (tracking == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: _TrackingErrorState(
              message: state.errorMessage ?? AppStrings.unexpectedError,
              onRetry: () => context
                  .read<LiveTrackingCubit>()
                  .fetchTrackingForSelectedTrain(),
            ),
          ),
        ],
      );
    }

    final cubit = context.read<LiveTrackingCubit>();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NextStationBannerCard(
            stationName: tracking.nextStationName,
            arrivalTime: tracking.nextStationTime,
            etaLabel: tracking.nextStationEta,
          ),
          const SizedBox(height: 12),
          TripProgressCard(
            progress: tracking.progress,
            remainingDistance: tracking.remainingDistanceLabel,
            expectedArrival: tracking.expectedArrivalTime,
          ),
          if (state.locationShareMode == LocationShareMode.continuous) ...[
            const SizedBox(height: 12),
            _ActiveSharingBanner(
              lastSentAt: state.lastLocationSentAt,
              onStopTap: cubit.stopLocationSharing,
            ),
          ],
          if (tracking.stations.isNotEmpty) ...[
            const SizedBox(height: 12),
            RouteStationsTimelineCard(
              stations: tracking.stations,
            ),
          ],
          const SizedBox(height: 12),
          TrainSpeedShareCard(
            currentSpeed: tracking.currentSpeedLabel,
            onShareTap: () => _onShareTap(context, state, tracking),
          ),
        ],
      ),
    );
  }
}

class _ActiveSharingBanner extends StatelessWidget {
  const _ActiveSharingBanner({
    required this.lastSentAt,
    required this.onStopTap,
  });

  final DateTime? lastSentAt;
  final VoidCallback onStopTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.podcasts_rounded,
            size: 18,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              lastSentAt != null
                  ? 'مشاركة الموقع التلقائية شغّالة · آخر تحديث ${TicketsRepository.formatHm(lastSentAt!)}'
                  : 'مشاركة الموقع التلقائية شغّالة طوال الرحلة',
              style: AppTextStyle.captionBold.copyWith(
                color: AppColors.success,
              ),
            ),
          ),
          TextButton(
            onPressed: onStopTap,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('إيقاف'),
          ),
        ],
      ),
    );
  }
}

class _EmptyTrackingState extends StatelessWidget {
  const _EmptyTrackingState({
    required this.onBookTap,
    required this.onRefresh,
  });

  final VoidCallback onBookTap;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.sky,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.train_outlined,
                size: 34,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'مفيش قطارات محجوزة للتتبع حالياً',
              style: AppTextStyle.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'لما تحجز رحلة، تقدر تتابع القطر لحظة بلحظة وتبدل بين رحلاتك من هنا.',
              style: AppTextStyle.caption.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'احجز رحلتك دلوقتي',
              onPressed: onBookTap,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onRefresh,
              child: const Text('تحديث'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingErrorState extends StatelessWidget {
  const _TrackingErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: AppStrings.retryConnection,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
