import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../ticket_issued/ticket_issued_screen.dart';
import 'seat_selection_widgets.dart';

class SeatSelectionScreen extends StatefulWidget {
  final TrainTripModel trip;
  final String fromStation;
  final String toStation;
  final String fromStationId;
  final String toStationId;
  final int passengerCount;

  const SeatSelectionScreen({
    super.key,
    required this.trip,
    required this.fromStation,
    required this.toStation,
    required this.fromStationId,
    required this.toStationId,
    required this.passengerCount,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  int _carriageNumber = 1;
  final Set<int> _bookedSeats = {};
  final Set<int> _selectedSeats = {};
  final Map<int, String> _seatIds = {};
  List<int> _seatNumbers = [];
  bool _isLoadingSeats = true;
  String? _loadError;
  final CashierApiService _cashierApi = CashierApiService();

  @override
  void initState() {
    super.initState();
    _loadSeats();
  }

  Future<void> _loadSeats() async {
    try {
      final carriages = await _cashierApi.carriages(
        widget.trip.id,
        fromStationId: widget.fromStationId,
        toStationId: widget.toStationId,
      );
      if (!mounted) return;
      if (carriages.isEmpty || carriages.first is! Map) {
        setState(() {
          _isLoadingSeats = false;
          _loadError = 'لا توجد عربات متاحة لهذه الرحلة';
        });
        return;
      }
      final carriageDtos = carriages
          .whereType<Map>()
          .map((carriage) => Map<String, dynamic>.from(carriage))
          .toList();
      final selectedCarriage = carriageDtos.firstWhere(
        (carriage) =>
            (carriage['class']?.toString().toLowerCase() ?? '') ==
            widget.trip.trainClass.toLowerCase(),
        orElse: () => carriageDtos.first,
      );
      final first = selectedCarriage;
      final carriageNumber = int.tryParse(
            first['carriageNumber']?.toString() ?? '',
          ) ??
          1;
      final seats = await _cashierApi.seats(
        widget.trip.id,
        carriageNumber,
        fromStationId: widget.fromStationId,
        toStationId: widget.toStationId,
      );
      if (!mounted) return;
      final seatDtos = seats
          .whereType<Map>()
          .map((seat) => Map<String, dynamic>.from(seat))
          .toList()
        ..sort((a, b) => _seatNumber(a).compareTo(_seatNumber(b)));
      setState(() {
        _carriageNumber = carriageNumber;
        _isLoadingSeats = false;
        _seatNumbers = seatDtos.map(_seatNumber).where((n) => n > 0).toList();
        _selectedSeats.clear();
        _seatIds
          ..clear()
          ..addEntries(seatDtos.map((seat) {
            final number = _seatNumber(seat);
            return MapEntry(number, seat['seatId']?.toString() ?? '');
          }));
        _bookedSeats
          ..clear()
          ..addAll(
              seatDtos.where((seat) => !_isAvailable(seat)).map(_seatNumber));
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingSeats = false;
        _loadError = error.toString();
      });
    }
  }

  int _seatNumber(Map<String, dynamic> seat) =>
      int.tryParse(seat['number']?.toString() ?? '') ?? 0;

  bool _isAvailable(Map<String, dynamic> seat) =>
      (seat['state']?.toString().toLowerCase() ?? '') == 'available';

  @override
  Widget build(BuildContext context) {
    final selectedSeatNumbers = _selectedSeats.toList()..sort();
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: (_) => Navigator.pop(context),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            children: [
              Row(
                children: [
                  const CircularBackButton(),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.selectSeatTitle,
                          style: AppFonts.sectionTitle.copyWith(fontSize: 22)),
                      Text(
                        'الخطوة 2 من 2 · قطار ${widget.trip.trainNumber} · عربة $_carriageNumber',
                        style: AppFonts.subtitle,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SeatLegendItem(
                    color: AppColors.white,
                    label: AppStrings.available,
                    hasBorder: true,
                  ),
                  SizedBox(width: 16),
                  SeatLegendItem(
                    color: AppColors.borderLight,
                    label: AppStrings.booked,
                  ),
                  SizedBox(width: 16),
                  SeatLegendItem(
                    color: AppColors.primaryRed,
                    label: AppStrings.selected,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: _isLoadingSeats
                      ? const Center(child: CircularProgressIndicator())
                      : _loadError != null
                          ? Center(
                              child: Text(
                                _loadError!,
                                style: AppFonts.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            )
                          : _seatNumbers.isEmpty
                              ? const Center(
                                  child: Text('لا توجد مقاعد في هذه العربة'),
                                )
                              : ListView.separated(
                                  itemCount: (_seatNumbers.length + 3) ~/ 4,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, rowIndex) {
                                    final base = rowIndex * 4;
                                    return Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            _buildSeatAt(base),
                                            const SizedBox(width: 10),
                                            _buildSeatAt(base + 1),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            _buildSeatAt(base + 2),
                                            const SizedBox(width: 10),
                                            _buildSeatAt(base + 3),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      'عربة $_carriageNumber · كراسي ${selectedSeatNumbers.join(', ')}',
                      style: AppFonts.bodyBold),
                  Text(
                    '${formatCurrencyAmount(widget.trip.price * widget.passengerCount)} ${AppStrings.currency}',
                    style: AppFonts.bodyBold.copyWith(fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PrimaryActionButton(
                label: AppStrings.confirmIssueTicket,
                onPressed: _confirmSeat,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSeat() async {
    if (_selectedSeats.length != widget.passengerCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اختر ${widget.passengerCount} مقعدًا للمتابعة'),
        ),
      );
      return;
    }
    final selectedSeats = _selectedSeats.toList()..sort();
    final seatIds = selectedSeats.map((seat) => _seatIds[seat] ?? '').toList();
    if (seatIds.any((id) => id.isEmpty) ||
        seatIds.toSet().length != widget.passengerCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديد مقاعد مختلفة للركاب')),
      );
      return;
    }
    final passengers = await _promptPassengers(widget.passengerCount);
    if (passengers == null || !mounted) return;
    try {
      final holds = await _cashierApi.holdSeats(
        tripRunId: widget.trip.id,
        seatIds: seatIds,
        fromStationId: widget.fromStationId,
        toStationId: widget.toStationId,
      );
      final holdBySeatId = <String, String>{};
      final uniqueHoldIds = <String>{};
      for (final hold in holds.whereType<Map>()) {
        final seatId = hold['seatId']?.toString() ?? '';
        final holdId = hold['holdId']?.toString() ?? '';
        if (seatId.isEmpty ||
            holdId.isEmpty ||
            holdBySeatId.containsKey(seatId) ||
            !uniqueHoldIds.add(holdId)) {
          throw Exception('أعاد الخادم حجوزات مقاعد غير متطابقة');
        }
        holdBySeatId[seatId] = holdId;
      }
      if (holdBySeatId.length != seatIds.length ||
          seatIds.any((seatId) => !holdBySeatId.containsKey(seatId))) {
        throw Exception('لم يتم حجز مقعد مستقل لكل راكب');
      }
      final holdIds = seatIds.map((seatId) => holdBySeatId[seatId]!).toList();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketIssuedScreen(
            trip: widget.trip,
            fromStation: widget.fromStation,
            toStation: widget.toStation,
            seatNumbers: selectedSeats,
            carriageNumber: _carriageNumber,
            fromStationId: widget.fromStationId,
            toStationId: widget.toStationId,
            seatHoldIds: holdIds,
            passengers: passengers,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<List<Map<String, dynamic>>?> _promptPassengers(int count) async {
    return showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (_) => PassengerDetailsDialog(passengerCount: count),
    );
  }

  Widget _buildSeatAt(int index) {
    if (index >= _seatNumbers.length) return const SizedBox(width: 48);
    final number = _seatNumbers[index];
    return SeatTile(
      seatNumber: number,
      isBooked: _bookedSeats.contains(number),
      isSelected: _selectedSeats.contains(number),
      onTap: () {
        _toggleSeat(number);
      },
    );
  }

  void _toggleSeat(int number) {
    if (_bookedSeats.contains(number)) return;
    setState(() {
      if (_selectedSeats.contains(number)) {
        _selectedSeats.remove(number);
      } else if (_selectedSeats.length < widget.passengerCount) {
        _selectedSeats.add(number);
      }
    });
  }
}

class PassengerDetailsDialog extends StatefulWidget {
  final int passengerCount;

  const PassengerDetailsDialog({
    super.key,
    required this.passengerCount,
  });

  @override
  State<PassengerDetailsDialog> createState() => _PassengerDetailsDialogState();
}

class _PassengerDetailsDialogState extends State<PassengerDetailsDialog> {
  late final List<TextEditingController> _nameControllers;
  late final List<TextEditingController> _nationalIdControllers;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    _nameControllers = List.generate(
      widget.passengerCount,
      (_) => TextEditingController(),
    );
    _nationalIdControllers = List.generate(
      widget.passengerCount,
      (_) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (final controller in _nameControllers) {
      controller.dispose();
    }
    for (final controller in _nationalIdControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final passengers = <Map<String, dynamic>>[];
    for (var index = 0; index < widget.passengerCount; index++) {
      final name = _nameControllers[index].text.trim();
      final nationalId = _nationalIdControllers[index].text.trim();
      if (name.isEmpty || nationalId.isEmpty) {
        setState(
          () =>
              _validationMessage = 'أدخل الاسم الكامل والرقم القومي لكل الركاب',
        );
        return;
      }
      passengers.add({
        'fullName': name,
        'passengerType': 'Egyptian',
        'nationalId': nationalId,
      });
    }
    Navigator.of(context).pop(passengers);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('بيانات الركاب (${widget.passengerCount})'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < widget.passengerCount; index++) ...[
              if (widget.passengerCount > 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('الراكب ${index + 1}'),
                ),
              TextField(
                controller: _nameControllers[index],
                decoration: const InputDecoration(labelText: 'الاسم الكامل'),
              ),
              TextField(
                controller: _nationalIdControllers[index],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الرقم القومي'),
              ),
            ],
            if (_validationMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _validationMessage!,
                  style: const TextStyle(color: AppColors.primaryRed),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text('متابعة'),
        ),
      ],
    );
  }
}
