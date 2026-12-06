import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/home/view/widgets/booking_search_card.dart';
import 'package:egyptianrailways/features/home/view/widgets/frequent_routes_card.dart';
import 'package:egyptianrailways/features/home/view/widgets/home_top_bar.dart';
import 'package:egyptianrailways/features/home/view/widgets/next_trip_ticket_card.dart';
import 'package:egyptianrailways/features/home/view/widgets/quick_actions_row.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/home/view_model/home_state.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final PageController _tripsPageController = PageController();
  String _fromStation = 'أسيوط';
  String _toStation = 'القاهرة';
  bool _isRoundTrip = false;
  DateTime? _departureDate;
  DateTime? _returnDate;

  @override
  void dispose() {
    _tripsPageController.dispose();
    super.dispose();
  }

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

  String? get _selectedDateLabel {
    if (_departureDate == null) return null;
    final dep = '${_departureDate!.day} ${_arabicMonths[_departureDate!.month - 1]}';
    if (!_isRoundTrip) return dep;
    if (_returnDate == null) return '$dep · اختار العودة';
    final ret = '${_returnDate!.day} ${_arabicMonths[_returnDate!.month - 1]}';
    return '$dep ← $ret';
  }

  void _swapStations() {
    setState(() {
      final temp = _fromStation;
      _fromStation = _toStation;
      _toStation = temp;
    });
  }

  Future<void> _selectStation({required bool isFrom}) async {
    final current = isFrom ? _fromStation : _toStation;
    final selected = await context.push<String>(
      AppRoutes.selectStation,
      extra: current,
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isFrom) {
        if (selected == _toStation) {
          _toStation = _fromStation;
        }
        _fromStation = selected;
      } else {
        if (selected == _fromStation) {
          _fromStation = _toStation;
        }
        _toStation = selected;
      }
    });
  }

  Future<void> _pickDate() async {
    final result = await context.push<SelectedDateResult>(
      AppRoutes.selectDate,
      extra: SelectDateArgs(
        fromStation: _fromStation,
        toStation: _toStation,
        isRoundTrip: _isRoundTrip,
        initialDeparture: _departureDate,
        initialReturn: _returnDate,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _departureDate = result.departureDate;
        _returnDate = result.returnDate;
      });
    }
  }

  void _openResults() {
    if (_departureDate == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('من فضلك اختر تاريخ الرحلة أولاً'),
          ),
        );
      return;
    }
    if (_isRoundTrip && _returnDate == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('من فضلك اختر تاريخ العودة أولاً'),
          ),
        );
      return;
    }

    context.push(
      AppRoutes.results,
      extra: ResultsArgs(
        fromStation: _fromStation,
        toStation: _toStation,
        departureDate: _departureDate!,
        returnDate: _returnDate,
        isRoundTrip: _isRoundTrip,
      ),
    );
  }

  void _openQuickBookResults(QuickBookModel quickBook) {
    final from =
        quickBook.fromStation.isNotEmpty ? quickBook.fromStation : _fromStation;
    final to =
        quickBook.toStation.isNotEmpty ? quickBook.toStation : _toStation;
    context.push(
      AppRoutes.results,
      extra: ResultsArgs(
        fromStation: from,
        toStation: to,
        fromStationId:
            quickBook.fromStation.isNotEmpty ? quickBook.fromStationId : null,
        toStationId:
            quickBook.toStation.isNotEmpty ? quickBook.toStationId : null,
        departureDate: quickBook.departureDate ?? _departureDate ?? DateTime.now(),
        returnDate: _returnDate,
        isRoundTrip: quickBook.isRoundTrip,
        isQuickBook: true,
      ),
    );
  }

  String _resolveTopBarName(HomeState state) {
    if (state is HomeLoaded) return state.userName;
    if (state is HomeLoading) return state.cachedUserName ?? '';
    if (state is HomeError) return state.cachedUserName ?? '';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: BlocConsumer<HomeCubit, HomeState>(
            listener: (context, state) {
              if (state is! HomeLoaded) return;
              if (state.quickBookResult != null) {
                final quickBook = state.quickBookResult!;
                context.read<HomeCubit>().clearQuickBookResult();
                _openQuickBookResults(quickBook);
              } else if (state.actionErrorMessage != null) {
                final msg = state.actionErrorMessage!;
                context.read<HomeCubit>().clearActionError();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  HomeTopBar(
                    userName: _resolveTopBarName(state),
                    onNotificationTap: () {},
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

  Widget _buildBody(BuildContext context, HomeState state) {
    if (state is HomeInitial || state is HomeLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state is HomeError) {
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
                onPressed: () => context.read<HomeCubit>().loadHome(),
              ),
            ],
          ),
        ),
      );
    }

    final loaded = state as HomeLoaded;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<HomeCubit>().loadHome(isRefresh: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (loaded.upcomingTrips.length > 1) ...[
              SizedBox(
                height: 168,
                child: PageView.builder(
                  controller: _tripsPageController,
                  itemCount: loaded.upcomingTrips.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: NextTripTicketCard(
                      trip: loaded.upcomingTrips[index],
                      onTap: () => context.go(AppRoutes.trips),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: SmoothPageIndicator(
                  controller: _tripsPageController,
                  count: loaded.upcomingTrips.length,
                  effect: const ExpandingDotsEffect(
                    dotHeight: 6,
                    dotWidth: 6,
                    expansionFactor: 3,
                    activeDotColor: AppColors.primary,
                    dotColor: AppColors.line,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ] else if (loaded.bookedTrip != null ||
                loaded.upcomingTrips.isNotEmpty) ...[
              NextTripTicketCard(
                trip: loaded.upcomingTrips.isNotEmpty
                    ? loaded.upcomingTrips.first
                    : loaded.bookedTrip!,
                onTap: () => context.go(AppRoutes.trips),
              ),
              const SizedBox(height: 20),
            ],
            BookingSearchCard(
              fromStation: _fromStation,
              toStation: _toStation,
              isRoundTrip: _isRoundTrip,
              selectedDateLabel: _selectedDateLabel,
              onFromTap: () => _selectStation(isFrom: true),
              onToTap: () => _selectStation(isFrom: false),
              onSwapTap: _swapStations,
              onDateTap: _pickDate,
              onTripTypeChanged: (isRoundTrip) {
                setState(() {
                  _isRoundTrip = isRoundTrip;
                  if (!isRoundTrip) {
                    _returnDate = null;
                  }
                });
              },
              onBookTap: _openResults,
            ),
            const SizedBox(height: 20),
            QuickActionsRow(
              onQuickBookTap: () =>
                  context.read<HomeCubit>().triggerQuickBook(),
              onTrackTrainTap: () => context.go(AppRoutes.track),
              onStationsTap: () => context.push(AppRoutes.stations),
              onMyTicketsTap: () => context.go(AppRoutes.trips),
            ),
            if (loaded.frequentRoutes.isNotEmpty) ...[
              const SizedBox(height: 20),
              FrequentRoutesCard(
                routes: loaded.frequentRoutes,
                onViewAllTap: () => context.go(AppRoutes.trips),
                onRouteTap: (route) {
                  setState(() {
                    _fromStation = route.fromStation;
                    _toStation = route.toStation;
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
