import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/booking_terms_bottom_sheet.dart';
import 'package:egyptianrailways/features/booking/view/widgets/saved_passengers_picker_sheet.dart';
import 'package:egyptianrailways/features/seat_selection/data/seat_selection_dummy_data.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/coach_seat_map.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/coach_selector_strip.dart';
import 'package:egyptianrailways/features/seat_selection/view/widgets/seat_legend_row.dart';
import 'package:flutter/material.dart';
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
  int _selectedCoach = 5;
  int? _selectedSeat;
  late List<SeatModel> _seats;
  late PassengerModel _passenger;

  @override
  void initState() {
    super.initState();
    _seats = SeatSelectionDummyData.generateSeatsForCoach(_selectedCoach);
    _passenger = _passengersStore.value.first;
  }

  void _onCoachSelected(int coach) {
    if (coach == _selectedCoach) return;
    setState(() {
      _selectedCoach = coach;
      _selectedSeat = null;
      _seats = SeatSelectionDummyData.generateSeatsForCoach(coach);
    });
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

  Future<void> _confirmBooking() async {
    if (_selectedSeat == null) return;
    final depTime = widget.args.train.departureTime.isEmpty
        ? '07:05'
        : widget.args.train.departureTime;
    final arrTime = widget.args.train.arrivalTime.isEmpty
        ? '13:05'
        : widget.args.train.arrivalTime;

    final agreed = await showBookingTermsSheet(
      context,
      departureTime: depTime,
    );
    if (agreed != true || !mounted) return;

    final now = DateTime.now();
    final ticket = TicketDetailsModel(
      trainNumber: widget.args.train.trainNumber,
      fromStation: widget.args.fromStation,
      toStation: widget.args.toStation,
      dateLabel: _formatDateLabel(widget.args.departureDate),
      departureTime: depTime,
      arrivalTime: arrTime,
      carNumber: '$_selectedCoach',
      seatNumber: '$_selectedSeat',
      platform: '3',
      passengerName: _passenger.fullName,
      bookingNumber: 'ENR-48213907',
      bookingDateLabel: '${now.day} ${_arabicMonths[now.month - 1]} ${now.year}',
      activationDeadline: TicketDetailsModel.computeTimeOffset(
        depTime,
        -30,
        fallback: '06:35',
      ),
    );

    context.push(AppRoutes.bookingConfirmed, extra: ticket);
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
                    Text(
                      'عربة $_selectedCoach · قطار ${widget.args.train.trainNumber}',
                      style: AppTextStyle.caption,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CoachSelectorStrip(
                        coachCount: SeatSelectionDummyData.coachCount,
                        selectedCoach: _selectedCoach,
                        onCoachSelected: _onCoachSelected,
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: CoachSeatMap(
                          seats: _seats,
                          selectedSeat: _selectedSeat,
                          onSeatTap: _onSeatTap,
                        ),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                                '$_selectedCoach',
                                                '$_selectedSeat',
                                              ),
                                              style: AppTextStyle.captionBold
                                                  .copyWith(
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
                        text: AppStrings.confirmBooking,
                        height: 46,
                        borderRadius: 12,
                        fontSize: 13,
                        onPressed:
                            _selectedSeat != null ? _confirmBooking : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
