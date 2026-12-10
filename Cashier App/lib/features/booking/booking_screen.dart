import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../home/home_screen.dart';
import '../activate_ticket/activate_ticket_screen.dart';
import '../transactions/transactions_screen.dart';
import '../shift_closing/shift_closing_screen.dart';
import '../seat_selection/seat_selection_screen.dart';
import 'booking_widgets.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _fromStation = '';
  String _toStation = '';
  String _fromStationId = '';
  String _toStationId = '';
  String _date = '';
  int _passengerCount = 1;
  int _selectedTripIndex = 0;
  final CashierApiService _cashierApi = CashierApiService();
  List<Map<String, dynamic>> _stations = [];
  List<TrainTripModel> _trips = [];
  bool _isLoadingStations = true;
  bool _isLoadingTrips = false;
  String? _loadError;
  int _tripRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    try {
      final response = await _cashierApi.stations();
      final stations = response
          .whereType<Map>()
          .map((station) => Map<String, dynamic>.from(station))
          .where((station) => (station['id']?.toString() ?? '').isNotEmpty)
          .toList();
      if (!mounted) return;
      if (stations.isEmpty) {
        setState(() {
          _stations = [];
          _isLoadingStations = false;
          _loadError = 'لم يتم العثور على محطات';
        });
        return;
      }
      final first = stations.first;
      final second = stations.length > 1 ? stations[1] : stations.first;
      setState(() {
        _stations = stations;
        _fromStation = _stationName(first);
        _toStation = _stationName(second);
        _fromStationId = first['id']?.toString() ?? '';
        _toStationId = second['id']?.toString() ?? '';
        _date = _formatDate(DateTime.now());
        _isLoadingStations = false;
        if (_fromStationId == _toStationId) {
          _loadError = 'اختر محطتين مختلفتين لعرض الرحلات';
        }
      });
      if (_fromStationId != _toStationId) await _loadTrips();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingStations = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _loadTrips() async {
    if (_fromStationId.isEmpty || _toStationId.isEmpty || _date.isEmpty) return;
    if (_fromStationId == _toStationId) {
      setState(() {
        _trips = [];
        _isLoadingTrips = false;
        _loadError = 'اختر محطتين مختلفتين لعرض الرحلات';
      });
      return;
    }
    final requestId = ++_tripRequestId;
    setState(() {
      _isLoadingTrips = true;
      _loadError = null;
      _trips = [];
    });
    try {
      final trips = await _cashierApi.trips(
        fromStationId: _fromStationId,
        toStationId: _toStationId,
        date: _date,
        passengerCount: _passengerCount,
      );
      if (!mounted || requestId != _tripRequestId) return;
      setState(() {
        _trips = trips
            .whereType<Map>()
            .map((item) =>
                TrainTripModel.fromJson(Map<String, dynamic>.from(item)))
            .where((trip) =>
                trip.isBookable && trip.availableSeats >= _passengerCount)
            .toList();
        _selectedTripIndex = 0;
        _isLoadingTrips = false;
      });
    } catch (error) {
      if (!mounted || requestId != _tripRequestId) return;
      setState(() {
        _isLoadingTrips = false;
        _loadError = error.toString();
      });
    }
  }

  String _stationName(Map<String, dynamic> station) =>
      station['nameAr']?.toString() ??
      station['nameEn']?.toString() ??
      station['code']?.toString() ??
      '';

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _selectStation(bool isFrom) async {
    final station = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final item in _stations.where(
              (item) =>
                  item['id']?.toString() !=
                  (isFrom ? _toStationId : _fromStationId),
            ))
              ListTile(
                title: Text(_stationName(item)),
                subtitle: Text(item['id']?.toString() ?? ''),
                onTap: () => Navigator.pop(context, item),
              ),
          ],
        ),
      ),
    );
    if (station == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _fromStation = _stationName(station);
        _fromStationId = station['id']?.toString() ?? '';
      } else {
        _toStation = _stationName(station);
        _toStationId = station['id']?.toString() ?? '';
      }
    });
    await _loadTrips();
  }

  Future<void> _selectDate() async {
    final initialDate = DateTime.tryParse(_date) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate:
          initialDate.isBefore(DateTime.now()) ? DateTime.now() : initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    setState(() => _date = _formatDate(date));
    await _loadTrips();
  }

  Future<void> _selectPassengerCount() async {
    final count = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('عدد الركاب'),
        children: [
          for (var count = 1; count <= 4; count++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, count),
              child: Text('$count'),
            ),
        ],
      ),
    );
    if (count == null || !mounted || count == _passengerCount) return;
    setState(() => _passengerCount = count);
    await _loadTrips();
  }

  void _swapStations() {
    if (_fromStationId == _toStationId) return;
    setState(() {
      final temp = _fromStation;
      _fromStation = _toStation;
      _toStation = temp;
      final tempId = _fromStationId;
      _fromStationId = _toStationId;
      _toStationId = tempId;
    });
    _loadTrips();
  }

  @override
  Widget build(BuildContext context) {
    final trips = _trips;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: (i) {
          if (i == 1) return;
          final pages = [
            const HomeScreen(),
            const BookingScreen(),
            const ActivateTicketScreen(),
            const TransactionsScreen(),
            const ShiftClosingScreen(),
          ];
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => pages[i]));
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircularBackButton(),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.bookNewTicketTitle,
                          style: AppFonts.sectionTitle.copyWith(fontSize: 22)),
                      const Text(AppStrings.step1Subtitle,
                          style: AppFonts.subtitle),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildPickerBox(
                            label: AppStrings.fromStation,
                            value: _fromStation,
                            icon: Icons.location_on_outlined,
                            onTap: _isLoadingStations
                                ? null
                                : () => _selectStation(true),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(top: 20, left: 8, right: 8),
                          child: InkWell(
                          onTap: _fromStationId == _toStationId
                              ? null
                              : _swapStations,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.softBlueBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.swap_vert,
                                  color: AppColors.navyDark),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildPickerBox(
                            label: AppStrings.toStation,
                            value: _toStation,
                            icon: Icons.location_on_outlined,
                            onTap: _isLoadingStations
                                ? null
                                : () => _selectStation(false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildPickerBox(
                            label: AppStrings.travelDate,
                            value: _date.isEmpty ? '--' : _date,
                            icon: Icons.access_time,
                            onTap: _selectDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPickerBox(
                            label: AppStrings.passengersCount,
                            value: '$_passengerCount',
                            centerText: true,
                            onTap: _selectPassengerCount,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '${AppStrings.availableTrips} (${trips.length})',
                style: AppFonts.sectionTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _isLoadingStations || _isLoadingTrips
                    ? const Center(child: CircularProgressIndicator())
                    : _loadError != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _loadError!,
                                  style: AppFonts.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                if (!_isLoadingStations)
                                  TextButton(
                                    onPressed: _loadStations,
                                    child: const Text('إعادة المحاولة'),
                                  ),
                              ],
                            ),
                          )
                        : trips.isEmpty
                            ? const Center(
                                child: Text(
                                  'لا توجد رحلات متاحة لهذه البيانات',
                                  style: AppFonts.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : ListView.builder(
                                itemCount: trips.length,
                                itemBuilder: (context, index) {
                                  return TripOptionCard(
                                    trip: trips[index],
                                    isSelected: _selectedTripIndex == index,
                                    onTap: () => setState(
                                      () => _selectedTripIndex = index,
                                    ),
                                  );
                                },
                              ),
              ),
              PrimaryActionButton(
                label: AppStrings.nextSelectSeat,
                onPressed: trips.isEmpty
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ابحث عن رحلة متاحة أولاً'),
                          ),
                        )
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SeatSelectionScreen(
                              trip: trips[_selectedTripIndex],
                              fromStation: _fromStation,
                              toStation: _toStation,
                              fromStationId: _fromStationId,
                              toStationId: _toStationId,
                              passengerCount: _passengerCount,
                            ),
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickerBox({
    required String label,
    required String value,
    IconData? icon,
    bool centerText = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppFonts.subtitle),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              mainAxisAlignment: centerText
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: AppColors.slateGray),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    value,
                    style: AppFonts.bodyBold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
