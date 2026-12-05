import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/booking_terms_bottom_sheet.dart';
import 'package:egyptianrailways/features/booking/view/widgets/saved_passengers_picker_sheet.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/seat_selection/data/seat_selection_repository.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/coach_seat_map.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/coach_selector_strip.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/seat_legend_row.dart';
import 'package:egyptianrailways/features/seat_selection/view_model/seat_selection_cubit.dart';
import 'package:egyptianrailways/features/seat_selection/view_model/seat_selection_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SeatSelectionView extends StatefulWidget {
  const SeatSelectionView({
    super.key,
    required this.args,
  });

  final SeatSelectionArgs args;

  @override
  State<SeatSelectionView> createState() => _SeatSelectionViewState();
}

class _SeatSelectionViewState extends State<SeatSelectionView> {
  static const List<String> _arabicWeekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  final SavedPassengersStore _passengersStore = getIt<SavedPassengersStore>();
  int? _selectedSeat;
  late PassengerModel _passenger;

  @override
  void initState() {
    super.initState();
    _passenger = _passengersStore.value.first;
    final cachedName = getIt<HomeRepository>().getCachedUserName();
    if (cachedName != null && cachedName.isNotEmpty) {
      if (_passenger.fullName == BookingDummyData.defaultPassenger.fullName) {
        _passenger = PassengerModel(
          id: _passenger.id,
          fullName: cachedName,
          nationalId: _passenger.nationalId,
          ticketType: _passenger.ticketType,
          relationship: _passenger.relationship,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _passengersStore.setDefaultPassengerName(cachedName);
        }
      });
    }
  }

  void _onCoachSelected(int coach, int currentCoach) {
    if (coach == currentCoach) return;
    setState(() {
      _selectedSeat = null;
    });
    context.read<SeatSelectionCubit>().selectCarriage(coach);
  }

  void _onSeatTap(int seatNumber) {
    setState(() {
      _selectedSeat = _selectedSeat == seatNumber ? null : seatNumber;
    });
  }

  Future<void> _selectOrAddPassenger() async {
    final saved = _passengersStore.value;
    if (saved.length > 1) {
      final result = await showSavedPassengersPickerSheet(
        context,
        passengers: saved,
        selectedPassenger: _passenger,
      );
      if (result == null || !mounted) return;
      if (result.selectedPassenger != null) {
        setState(() {
          _passenger = result.selectedPassenger!;
        });
        return;
      }
      if (!result.addNew) return;
    }

    final created = await context.push<PassengerModel>(AppRoutes.addPassenger);
    if (created != null && mounted) {
      _passengersStore.addPassenger(created);
      setState(() {
        _passenger = created;
      });
    }
  }

  String _formatDateLabel(DateTime date) {
    final weekday = _arabicWeekdays[date.weekday - 1];
    final month = _arabicMonths[date.month - 1];
    return '$weekday ${date.day} $month';
  }

  Future<void> _confirmBooking(SeatSelectionLoaded loaded) async {
    if (_selectedSeat == null || loaded.isBooking) return;
    final selectedModel = loaded.seats.firstWhere(
      (s) => s.number == _selectedSeat,
      orElse: () => SeatModel(number: _selectedSeat!, status: SeatStatus.available),
    );

    final depTime = widget.args.train.departureTime.isEmpty
        ? '07:05'
        : widget.args.train.departureTime;

    final terms = await getIt<SeatSelectionRepository>().getBookingTerms();
    if (!mounted) return;

    final agreed = await showBookingTermsSheet(
      context,
      departureTime: depTime,
      terms: terms,
    );
    if (agreed != true || !mounted) return;

    context.read<SeatSelectionCubit>().confirmBooking(
          seat: selectedModel,
          passenger: _passenger,
          termsVersion: terms.version,
        );
  }

  void _navigateToConfirmed(BookingConfirmationResult booking) {
    final depTime = widget.args.train.departureTime.isEmpty
        ? '07:05'
        : widget.args.train.departureTime;
    final arrTime = widget.args.train.arrivalTime.isEmpty
        ? '13:05'
        : widget.args.train.arrivalTime;
    final now = DateTime.now();

    final ticket = TicketDetailsModel(
      ticketId: booking.ticketId,
      qrToken: booking.qrToken,
      rawStatus: booking.status,
      trainNumber: widget.args.train.trainNumber,
      fromStation: widget.args.fromStation,
      toStation: widget.args.toStation,
      dateLabel: _formatDateLabel(widget.args.departureDate),
      departureTime: depTime,
      arrivalTime: arrTime,
      carNumber: '${booking.carriageNumber}',
      seatNumber: '${booking.seatNumber}',
      platform: '3',
      passengerName: booking.passengerName.isNotEmpty
          ? booking.passengerName
          : _passenger.fullName,
      bookingNumber:
          booking.reference.isNotEmpty ? booking.reference : 'ENR-BOOKED',
      bookingDateLabel: '${now.day} ${_arabicMonths[now.month - 1]} ${now.year}',
      activationDeadline: TicketDetailsModel.computeTimeOffset(
        depTime,
        -30,
        fallback: '06:35',
      ),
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
        ),
      );
      return;
    }

    final tickets = (widget.args.isReturnLeg && widget.args.outboundTicket != null)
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
          child: BlocConsumer<SeatSelectionCubit, SeatSelectionState>(
            listener: (context, state) {
              if (state is! SeatSelectionLoaded) return;
              if (state.confirmedBooking != null) {
                final booking = state.confirmedBooking!;
                context.read<SeatSelectionCubit>().clearConfirmedBooking();
                _navigateToConfirmed(booking);
              } else if (state.bookingErrorMessage != null) {
                final msg = state.bookingErrorMessage!;
                context.read<SeatSelectionCubit>().clearBookingError();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            builder: (context, state) {
              final currentCoach =
                  state is SeatSelectionLoaded ? state.selectedCarriage : 1;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CustomCircleIconButton(
                              assetPath: AppAssets.iconBack,
                              backgroundColor: AppColors.sky,
                              iconColor: AppColors.ink,
                              onTap: () => context.pop(),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              AppStrings.selectSeatTitle,
                              style: AppTextStyle.h3,
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'عربة $currentCoach · قطار ${widget.args.train.trainNumber}',
                            style: AppTextStyle.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _buildBody(context, state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SeatSelectionState state) {
    if (state is SeatSelectionInitial || state is SeatSelectionLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state is SeatSelectionError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: AppTextStyle.body,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: AppStrings.retryConnection,
                onPressed: () =>
                    context.read<SeatSelectionCubit>().loadInitial(widget.args),
              ),
            ],
          ),
        ),
      );
    }

    final loaded = state as SeatSelectionLoaded;
    if (loaded.carriages.isEmpty) {
      return Center(
        child: Text(
          'لا توجد عربات متاحة لهذا القطار',
          style: AppTextStyle.body.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoachSelectorStrip(
            carriageNumbers:
                loaded.carriages.map((c) => c.carriageNumber).toList(),
            selectedCoach: loaded.selectedCarriage,
            onCoachSelected: (coach) =>
                _onCoachSelected(coach, loaded.selectedCarriage),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _buildSeatsArea(context, loaded),
          ),
          const SizedBox(height: 10),
          const SeatLegendRow(),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _selectOrAddPassenger,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ValueListenableBuilder<List<PassengerModel>>(
                    valueListenable: _passengersStore,
                    builder: (context, passengers, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                passengers.length > 1
                                    ? '${AppStrings.passenger} (${passengers.length})'
                                    : AppStrings.passenger,
                                style: AppTextStyle.caption,
                              ),
                              if (_selectedSeat != null)
                                Text(
                                  AppStrings.carAndSeat(
                                    '${loaded.selectedCarriage}',
                                    '$_selectedSeat',
                                  ),
                                  style: AppTextStyle.captionBold.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                _passenger.fullName,
                                style: AppTextStyle.captionBold,
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_left_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: loaded.isBooking ? 'جاري تأكيد الحجز...' : AppStrings.confirmBooking,
            height: 46,
            borderRadius: 12,
            fontSize: 13,
            onPressed: (_selectedSeat != null && !loaded.isBooking)
                ? () => _confirmBooking(loaded)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSeatsArea(BuildContext context, SeatSelectionLoaded loaded) {
    if (loaded.isLoadingSeats) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (loaded.seatsErrorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loaded.seatsErrorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyle.body,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: AppStrings.retryConnection,
                onPressed: () => context
                    .read<SeatSelectionCubit>()
                    .selectCarriage(loaded.selectedCarriage),
              ),
            ],
          ),
        ),
      );
    }

    return CoachSeatMap(
      seats: loaded.seats,
      selectedSeat: _selectedSeat,
      onSeatTap: _onSeatTap,
    );
  }
}
