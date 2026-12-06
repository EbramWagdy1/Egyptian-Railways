import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/results/view/widgets/results_days_selector.dart';
import 'package:egyptianrailways/features/results/view/widgets/results_filter_chips.dart';
import 'package:egyptianrailways/features/results/view/widgets/results_top_bar.dart';
import 'package:egyptianrailways/features/results/view/widgets/train_result_card.dart';
import 'package:egyptianrailways/features/results/view_model/results_cubit.dart';
import 'package:egyptianrailways/features/results/view_model/results_state.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ResultsView extends StatefulWidget {
  const ResultsView({
    super.key,
    required this.args,
  });

  final ResultsArgs args;

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> {
  late DateTime _selectedDate;
  late List<DateTime> _dayStrip;
  TrainFilter _selectedFilter = TrainFilter.all;

  @override
  void initState() {
    super.initState();
    final dep = DateTime(
      widget.args.departureDate.year,
      widget.args.departureDate.month,
      widget.args.departureDate.day,
    );
    _selectedDate = dep;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDay = dep.isAfter(today)
        ? dep.subtract(const Duration(days: 1))
        : today;
    _dayStrip = List.generate(
      4,
      (index) => startDay.add(Duration(days: index)),
    );
  }

  List<TrainResultModel> _filterTrains(List<TrainResultModel> source) {
    final list = List<TrainResultModel>.from(source);
    switch (_selectedFilter) {
      case TrainFilter.all:
        return list;
      case TrainFilter.fastest:
        final available = list.where((t) => !t.isFull).toList()
          ..sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
        return available;
      case TrainFilter.firstClass:
        return list.where((t) => t.isFirstClass).toList();
      case TrainFilter.ac:
        return list.where((t) => t.isAc).toList();
    }
  }

  String _alertKey(TrainResultModel train) =>
      train.tripRunId.isNotEmpty ? train.tripRunId : train.trainNumber;

  PassengerModel _resolveDefaultPassenger() {
    var passenger = getIt<SavedPassengersStore>().value.first;
    final cachedName = getIt<HomeRepository>().getCachedUserName();
    if (cachedName != null &&
        cachedName.isNotEmpty &&
        passenger.fullName == BookingDummyData.defaultPassenger.fullName) {
      passenger = PassengerModel(
        id: passenger.id,
        fullName: cachedName,
        nationalId: passenger.nationalId,
        ticketType: passenger.ticketType,
        relationship: passenger.relationship,
      );
      getIt<SavedPassengersStore>().setDefaultPassengerName(cachedName);
    }
    return passenger;
  }

  void _onTrainTap(TrainResultModel train) {
    if (widget.args.isQuickBook) {
      final passenger = _resolveDefaultPassenger();
      context.read<ResultsCubit>().quickBookTrain(
            train: train,
            args: widget.args,
            passenger: passenger,
          );
      return;
    }

    context.push(
      AppRoutes.seatSelection,
      extra: SeatSelectionArgs(
        train: train,
        fromStation: widget.args.fromStation,
        toStation: widget.args.toStation,
        departureDate: _selectedDate,
        fromStationId: widget.args.fromStationId,
        toStationId: widget.args.toStationId,
        isRoundTrip: widget.args.isRoundTrip,
        returnDate: widget.args.returnDate,
        isReturnLeg: widget.args.isReturnLeg,
        outboundTicket: widget.args.outboundTicket,
      ),
    );
  }

  void _navigateToConfirmed(
    BookingConfirmationResult booking,
    TrainResultModel train,
  ) {
    final passenger = _resolveDefaultPassenger();
    final ticket = TicketDetailsModel.fromBookingConfirmation(
      ticketId: booking.ticketId,
      qrToken: booking.qrToken,
      rawStatus: booking.status,
      trainNumber: train.trainNumber,
      fromStation: widget.args.fromStation,
      toStation: widget.args.toStation,
      departureDate: _selectedDate,
      departureTime: train.departureTime,
      arrivalTime: train.arrivalTime,
      carriageNumber: booking.carriageNumber,
      seatNumber: booking.seatNumber,
      passengerName: booking.passengerName.isNotEmpty
          ? booking.passengerName
          : passenger.fullName,
      bookingReference: booking.reference,
    );

    getIt<TicketsRepository>().clearCache();
    getIt<HomeCubit>().loadHome(isRefresh: true);

    if (widget.args.isRoundTrip &&
        !widget.args.isReturnLeg &&
        widget.args.returnDate != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(AppStrings.outboundBookedSelectReturn),
            backgroundColor: AppColors.success,
          ),
        );
      context.push(
        AppRoutes.results,
        extra: ResultsArgs(
          fromStation: widget.args.toStation,
          toStation: widget.args.fromStation,
          fromStationId: widget.args.toStationId,
          toStationId: widget.args.fromStationId,
          departureDate: widget.args.returnDate!,
          returnDate: widget.args.returnDate,
          isRoundTrip: true,
          isReturnLeg: true,
          outboundTicket: ticket,
          isQuickBook: widget.args.isQuickBook,
        ),
      );
      return;
    }

    final tickets =
        (widget.args.isReturnLeg && widget.args.outboundTicket != null)
            ? [widget.args.outboundTicket!, ticket]
            : [ticket];

    context.push(
      AppRoutes.bookingConfirmed,
      extra: BookingConfirmedArgs(tickets: tickets),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsTopBar(
                fromStation: widget.args.fromStation,
                toStation: widget.args.toStation,
                onBackTap: () => context.pop(),
                onFilterTap: () {
                  setState(() {
                    final nextIndex =
                        (_selectedFilter.index + 1) % TrainFilter.values.length;
                    _selectedFilter = TrainFilter.values[nextIndex];
                  });
                },
              ),
              Expanded(
                child: BlocConsumer<ResultsCubit, ResultsState>(
                  listener: (context, state) {
                    if (state is! ResultsLoaded) return;
                    if (state.confirmedBooking != null &&
                        state.bookedTrain != null) {
                      final booking = state.confirmedBooking!;
                      final train = state.bookedTrain!;
                      context.read<ResultsCubit>().clearConfirmedBooking();
                      _navigateToConfirmed(booking, train);
                    } else if (state.actionErrorMessage != null) {
                      final msg = state.actionErrorMessage!;
                      context.read<ResultsCubit>().clearActionError();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(msg)));
                    }
                  },
                  builder: (context, state) {
                    final isQuickBooking =
                        state is ResultsLoaded && state.isQuickBooking;
                    return Stack(
                      children: [
                        SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (widget.args.isRoundTrip) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.sky,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.swap_horiz_rounded,
                                        size: 18,
                                        color: AppColors.ink,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          widget.args.isReturnLeg
                                              ? AppStrings.returnStepBanner
                                              : AppStrings.outboundStepBanner,
                                          style:
                                              AppTextStyle.captionBold.copyWith(
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              ResultsDaysSelector(
                                days: _dayStrip,
                                selectedDate: _selectedDate,
                                onDaySelected: (day) {
                                  if (day == _selectedDate) return;
                                  setState(() {
                                    _selectedDate = day;
                                  });
                                  context.read<ResultsCubit>().searchTrips(
                                        args: widget.args,
                                        overrideDate: day,
                                      );
                                },
                              ),
                              const SizedBox(height: 8),
                              ResultsFilterChips(
                                selectedFilter: _selectedFilter,
                                onFilterChanged: (filter) {
                                  setState(() {
                                    _selectedFilter = filter;
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                              _buildResultsBody(context, state),
                            ],
                          ),
                        ),
                        if (isQuickBooking)
                          Positioned.fill(
                            child: ColoredBox(
                              color: Colors.black26,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'جاري تأكيد الحجز السريع...',
                                        style: AppTextStyle.bodyBold,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsBody(BuildContext context, ResultsState state) {
    if (state is ResultsInitial || state is ResultsLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state is ResultsError) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          children: [
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: AppStrings.retryConnection,
              onPressed: () => context.read<ResultsCubit>().searchTrips(
                    args: widget.args,
                    overrideDate: _selectedDate,
                  ),
            ),
          ],
        ),
      );
    }

    final loaded = state as ResultsLoaded;
    final trains = _filterTrains(loaded.trains);

    if (trains.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Text(
          'لا توجد قطارات متاحة في هذا اليوم',
          textAlign: TextAlign.center,
          style: AppTextStyle.body.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < trains.length; i++) ...[
          TrainResultCard(
            train: trains[i],
            isNotified: loaded.notifiedIds.contains(_alertKey(trains[i])),
            actionLabel:
                widget.args.isQuickBook ? 'حجز سريع ‹' : 'اختيار الكرسي ‹',
            onTap: () => _onTrainTap(trains[i]),
            onNotifyTap: () =>
                context.read<ResultsCubit>().toggleSeatAlert(trains[i]),
          ),
          if (i < trains.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}
