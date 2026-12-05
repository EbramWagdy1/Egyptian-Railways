import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/account/data/account_repository.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/cancelled_trip_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/my_trips_filter_tabs.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/my_trips_top_bar.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/past_trip_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/return_trip_suggestion_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/trip_alerts_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/trip_fine_banner.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/upcoming_trip_card.dart';
import 'package:egyptianrailways/features/my_trips/view_model/my_trips_cubit.dart';
import 'package:egyptianrailways/features/my_trips/view_model/my_trips_state.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MyTripsView extends StatelessWidget {
  const MyTripsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MyTripsCubit>()..loadTrips(),
      child: const _MyTripsViewBody(),
    );
  }
}

class _MyTripsViewBody extends StatefulWidget {
  const _MyTripsViewBody();

  @override
  State<_MyTripsViewBody> createState() => _MyTripsViewBodyState();
}

class _MyTripsViewBodyState extends State<_MyTripsViewBody> {
  MyTripsTab _selectedTab = MyTripsTab.upcoming;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool _tripAlertsEnabled = true;
  bool _oneHourReminderEnabled = true;
  bool _seatAvailableAlertEnabled = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openRateTrip(MyTripModel trip) async {
    final cubit = context.read<MyTripsCubit>();
    final rating = await context.push<int>(
      AppRoutes.rateTrip,
      extra: trip,
    );
    if (rating == null || !mounted) return;
    cubit.markTripRated(trip.id, rating);
  }

  Future<void> _openTicket(MyTripModel trip) async {
    final cubit = context.read<MyTripsCubit>();
    final depTime = trip.departureTime ?? '07:05';
    final arrTime = trip.arrivalTime ?? depTime;
    final passengerName = trip.passengerName?.isNotEmpty == true
        ? trip.passengerName!
        : (getIt<AccountRepository>().cachedUser?.fullName ??
            getIt<HomeRepository>().getCachedUserName() ??
            '');

    final ticket = TicketDetailsModel(
      ticketId: trip.ticketId,
      rawStatus: trip.status == TripBookingStatus.activated
          ? 'Activated'
          : 'PendingActivation',
      trainNumber: trip.trainNumber,
      fromStation: trip.fromStation,
      toStation: trip.toStation,
      dateLabel: trip.dateLabel,
      departureTime: depTime,
      arrivalTime: arrTime,
      carNumber: trip.carNumber,
      seatNumber: trip.seatNumber,
      platform: '3',
      passengerName: passengerName,
      bookingNumber: trip.bookingReference,
      bookingDateLabel: trip.dateLabel,
      activationDeadline: TicketDetailsModel.computeTimeOffset(
        depTime,
        -30,
        fallback: depTime,
      ),
      isActivated: trip.status == TripBookingStatus.activated,
    );

    await context.push(
      AppRoutes.ticket,
      extra: TicketViewArgs(
        ticket: ticket,
        ticketId: trip.ticketId,
      ),
    );
    if (!mounted) return;
    // Will reload automatically if cache was invalidated (e.g., ticket cancelled).
    cubit.loadTrips();
  }

  bool _matchesSearch(MyTripModel trip) {
    final trimmed = _searchQuery.trim();
    if (trimmed.isEmpty) return true;
    return trip.fromStation.contains(trimmed) ||
        trip.toStation.contains(trimmed) ||
        trip.trainNumber.contains(trimmed) ||
        trip.dateLabel.contains(trimmed);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MyTripsTopBar(onSearchTap: _toggleSearch),
              if (_isSearching)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    style: AppTextStyle.body,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchTripsHint,
                      hintStyle: AppTextStyle.body.copyWith(
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.card,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.ink),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: BlocBuilder<MyTripsCubit, MyTripsState>(
                  builder: (context, state) {
                    if (state.isLoading &&
                        state.upcomingTrips.isEmpty &&
                        state.pastTrips.isEmpty &&
                        state.cancelledTrips.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    if (state.errorMessage != null &&
                        state.upcomingTrips.isEmpty &&
                        state.pastTrips.isEmpty &&
                        state.cancelledTrips.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage!,
                                textAlign: TextAlign.center,
                                style: AppTextStyle.body,
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                text: AppStrings.retryConnection,
                                width: 180,
                                height: 46,
                                onPressed: () => context
                                    .read<MyTripsCubit>()
                                    .loadTrips(forceRefresh: true),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => context
                          .read<MyTripsCubit>()
                          .loadTrips(forceRefresh: true),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.fineMessage != null &&
                                _selectedTab == MyTripsTab.upcoming) ...[
                              TripFineBanner(message: state.fineMessage!),
                              const SizedBox(height: 12),
                            ],
                            MyTripsFilterTabs(
                              selectedTab: _selectedTab,
                              onTabChanged: (tab) {
                                setState(() {
                                  _selectedTab = tab;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            ..._buildTabBody(context, state),
                          ],
                        ),
                      ),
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

  List<Widget> _buildTabBody(BuildContext context, MyTripsState state) {
    switch (_selectedTab) {
      case MyTripsTab.upcoming:
        return _buildUpcomingTab(context, state);
      case MyTripsTab.past:
        return _buildTripsList(
          state.pastTrips.where(_matchesSearch).toList(),
          (trip) => PastTripCard(
            trip: trip,
            onRateTap: () => _openRateTrip(trip),
          ),
        );
      case MyTripsTab.cancelled:
        return _buildTripsList(
          state.cancelledTrips.where(_matchesSearch).toList(),
          (trip) => CancelledTripCard(trip: trip),
        );
    }
  }

  List<Widget> _buildUpcomingTab(BuildContext context, MyTripsState state) {
    final upcoming = state.upcomingTrips.where(_matchesSearch).toList();
    final showExtras = !_isSearching || _searchQuery.trim().isEmpty;

    return [
      if (upcoming.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text(
            AppStrings.noTripsFound,
            textAlign: TextAlign.center,
            style: AppTextStyle.small,
          ),
        )
      else
        for (int i = 0; i < upcoming.length; i++) ...[
          UpcomingTripCard(
            trip: upcoming[i],
            onViewTicketTap: () => _openTicket(upcoming[i]),
          ),
          const SizedBox(height: 12),
        ],
      if (showExtras) ...[
        if (state.returnSuggestion != null) ...[
          ReturnTripSuggestionCard(
            suggestion: state.returnSuggestion!,
            onBookReturnTap: () {
              final suggestion = state.returnSuggestion!;
              context.push(
                AppRoutes.results,
                extra: ResultsArgs(
                  fromStation: suggestion.fromStation,
                  toStation: suggestion.toStation,
                  departureDate: suggestion.suggestedDate,
                  fromStationId: suggestion.fromStationId,
                  toStationId: suggestion.toStationId,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        TripAlertsCard(
          tripAlertsEnabled: _tripAlertsEnabled,
          onTripAlertsChanged: (value) {
            setState(() {
              _tripAlertsEnabled = value;
            });
          },
          oneHourReminderEnabled: _oneHourReminderEnabled,
          onOneHourReminderChanged: (value) {
            setState(() {
              _oneHourReminderEnabled = value;
            });
          },
          seatAvailableAlertEnabled: _seatAvailableAlertEnabled,
          onSeatAvailableAlertChanged: (value) {
            setState(() {
              _seatAvailableAlertEnabled = value;
            });
          },
        ),
      ],
    ];
  }

  List<Widget> _buildTripsList(
    List<MyTripModel> trips,
    Widget Function(MyTripModel trip) itemBuilder,
  ) {
    if (trips.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            AppStrings.noTripsFound,
            textAlign: TextAlign.center,
            style: AppTextStyle.small,
          ),
        ),
      ];
    }

    return [
      for (int i = 0; i < trips.length; i++) ...[
        itemBuilder(trips[i]),
        if (i < trips.length - 1) const SizedBox(height: 12),
      ],
    ];
  }
}
