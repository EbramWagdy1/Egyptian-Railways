import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/app_snack_bar.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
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
  const SeatSelectionView({super.key, required this.args});

  final SeatSelectionArgs args;

  @override
  State<SeatSelectionView> createState() => _SeatSelectionViewState();
}

class _SeatSelectionViewState extends State<SeatSelectionView> {
  final SavedPassengersStore _passengersStore = getIt<SavedPassengersStore>();
  final AccountRepository _accountRepository = getIt<AccountRepository>();
  int? _selectedSeat;
  bool _isSavingPassenger = false;
  late PassengerModel _passenger;

  @override
  void initState() {
    super.initState();
    final ownerName =
        _accountRepository.cachedUser?.fullName ??
        getIt<HomeRepository>().getCachedUserName();
    if (ownerName != null && ownerName.trim().isNotEmpty) {
      _passenger = _passengersStore.ensureAccountOwner(ownerName);
    } else {
      _passenger = _passengersStore.value.first;
    }
    _syncSavedPassengers(ownerName);
  }

  Future<void> _syncSavedPassengers(String? ownerName) async {
    try {
      final remote = await _accountRepository.getSavedPassengers();
      if (!mounted || remote.isEmpty) return;
      _passengersStore.setPassengers(
        remote,
        accountOwnerName: ownerName,
      );
    } catch (_) {
      // Keep current in-memory passengers if fetch fails.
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
    if (_isSavingPassenger) return;
    final saved = _passengersStore.value;
    if (saved.isNotEmpty) {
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
    if (created == null || !mounted) return;

    setState(() => _isSavingPassenger = true);
    try {
      final persisted = await _accountRepository.savePassenger(created);
      _passengersStore.addPassenger(persisted);

      final existingCached = _accountRepository.cachedPassengers;
      if (existingCached != null) {
        final updatedCached = List<PassengerModel>.from(existingCached)
          ..add(persisted);
        _accountRepository.updateCachedPassengers(updatedCached);

        final cachedUser = _accountRepository.cachedUser;
        if (cachedUser != null) {
          _accountRepository.updateCachedUser(
            cachedUser.copyWith(savedPassengerCount: updatedCached.length),
          );
        }
      }

      if (!mounted) return;
      setState(() {
        _passenger = persisted;
      });
      AppSnackBar.success(context, AppStrings.passengerAdded);
    } catch (error) {
      if (!mounted) return;
      AppSnackBar.error(context, ApiErrorHandler.parseError(error));
    } finally {
      if (mounted) {
        setState(() => _isSavingPassenger = false);
      }
    }
  }

  Future<void> _confirmBooking(SeatSelectionLoaded loaded) async {
    if (_selectedSeat == null || loaded.isBooking) return;

    if (_passenger.nationalId.trim().length != 14) {
      AppSnackBar.warning(context, AppStrings.invalidNationalId);
      final updated = await context.push<PassengerModel>(
        AppRoutes.addPassenger,
        extra: _passenger,
      );
      if (updated == null || !mounted) return;
      final completed = PassengerModel(
        id: null,
        fullName: updated.fullName,
        nationalId: updated.nationalId,
        ticketType: updated.ticketType,
        relationship: updated.relationship,
      );
      _passengersStore.addPassenger(completed);
      setState(() {
        _passenger = completed;
      });
    }

    final selectedModel = loaded.seats.firstWhere(
      (s) => s.number == _selectedSeat,
      orElse: () =>
          SeatModel(number: _selectedSeat!, status: SeatStatus.available),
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
    final ticket = TicketDetailsModel.fromBookingConfirmation(
      ticketId: booking.ticketId,
      qrToken: booking.qrToken,
      rawStatus: booking.status,
      trainNumber: widget.args.train.trainNumber,
      fromStation: widget.args.fromStation,
      toStation: widget.args.toStation,
      departureDate: widget.args.departureDate,
      departureTime: widget.args.train.departureTime,
      arrivalTime: widget.args.train.arrivalTime,
      carriageNumber: booking.carriageNumber,
      seatNumber: booking.seatNumber,
      passengerName: booking.passengerName.isNotEmpty
          ? booking.passengerName
          : _passenger.fullName,
      bookingReference: booking.reference,
    );

    getIt<TicketsRepository>().clearCache();
    getIt<HomeCubit>().loadHome(isRefresh: true);

    if (widget.args.isRoundTrip &&
        !widget.args.isReturnLeg &&
        widget.args.returnDate != null) {
      AppSnackBar.success(context, AppStrings.outboundBookedSelectReturn);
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
    return Scaffold(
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
                AppSnackBar.error(context, msg);
              }
            },
            builder: (context, state) {
              final currentCoach = state is SeatSelectionLoaded
                  ? state.selectedCarriage
                  : 1;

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
                            Text(
                              AppStrings.selectSeatTitle,
                              style: AppTextStyle.h3,
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${AppStrings.coachNumber(currentCoach)} · ${AppStrings.trainNumber(widget.args.train.trainNumber)}',
                            style: AppTextStyle.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _buildBody(context, state)),
                ],
              );
            },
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
          AppStrings.noCarriagesAvailable,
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
            carriageNumbers: loaded.carriages
                .map((c) => c.carriageNumber)
                .toList(),
            selectedCoach: loaded.selectedCarriage,
            onCoachSelected: (coach) =>
                _onCoachSelected(coach, loaded.selectedCarriage),
          ),
          const SizedBox(height: 10),
          Expanded(child: _buildSeatsArea(context, loaded)),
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
                              Icon(
                                AppL10n.isArabic
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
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
            text: loaded.isBooking
                ? AppStrings.bookingInProgress
                : AppStrings.confirmBooking,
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
