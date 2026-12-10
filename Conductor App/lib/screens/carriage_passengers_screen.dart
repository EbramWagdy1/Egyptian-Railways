import 'package:flutter/material.dart';

import '../services/api_service.dart';

class CarriagePassengersArgs {
  final String tripRunId;
  final String trainNumber;
  final int carriageNumber;
  final List<int> carriages;

  const CarriagePassengersArgs({
    required this.tripRunId,
    required this.trainNumber,
    required this.carriageNumber,
    this.carriages = const [],
  });
}

class CarriagePassengersScreen extends StatefulWidget {
  final CarriagePassengersArgs args;

  const CarriagePassengersScreen({super.key, required this.args});

  @override
  State<CarriagePassengersScreen> createState() =>
      _CarriagePassengersScreenState();
}

class _CarriagePassengersScreenState extends State<CarriagePassengersScreen> {
  static const _bgColor = Color(0xFFF3F5F9);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _navy = Color(0xFF0B1F4B);
  static const _iconCircle = Color(0xFFE3ECF8);
  static const _mutedText = Color(0xFF5B6475);
  static const _green = Color(0xFF1B9A5A);
  static const _greenBg = Color(0xFFD7EFE3);
  static const _redText = Color(0xFFB42020);
  static const _redBg = Color(0xFFFCDADA);
  static const _blueBg = Color(0xFFE3ECF8);

  static const _statusOptions = <(String, String)>[
    ('all', 'الكل'),
    ('checked', 'صالحة'),
    ('notChecked', 'لم تُفحص'),
    ('inactive', 'غير مفعّلة'),
  ];

  late int _carriageNumber =
      widget.args.carriageNumber > 0 ? widget.args.carriageNumber : 1;
  String _statusFilter = 'all';
  String _searchQuery = '';
  bool _loading = true;
  String? _error;
  List<ConductorPassenger> _passengers = const [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPassengers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPassengers() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.getCarriagePassengers(
        tripRunId: widget.args.tripRunId,
        carriageNumber: _carriageNumber,
        status: _statusFilter,
      );
      if (!mounted) return;
      setState(() => _passengers = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<ConductorPassenger> get _filteredPassengers {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _passengers;
    return _passengers.where((p) {
      return p.passengerName.toLowerCase().contains(q) ||
          p.bookingReference.toLowerCase().contains(q) ||
          p.seatNumber.toString().contains(q);
    }).toList();
  }

  String _formatLocalTime(String value) {
    if (value.isEmpty) return '';
    final parsed = DateTime.tryParse(value);
    if (parsed != null &&
        (value.contains('T') ||
            value.contains('Z') ||
            RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(value))) {
      final local = parsed.toLocal();
      return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) return value;
    return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}';
  }

  (String, Color, Color) _statusBadge(String rawStatus) {
    final s = rawStatus.toLowerCase();
    if (s.contains('not') || s.contains('uncheck') || s.contains('pending')) {
      return ('لم تُفحص', _mutedText, _blueBg);
    }
    if (s.contains('inactive') ||
        s.contains('unactivated') ||
        s.contains('cancel') ||
        s.contains('invalid') ||
        s.contains('fine')) {
      return ('غير مفعّلة', _redText, _redBg);
    }
    if (s.contains('checked') || s.contains('valid')) {
      return ('صالحة', _green, _greenBg);
    }
    return (rawStatus.isEmpty ? 'غير معروفة' : rawStatus, _mutedText, _blueBg);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openPassengerSheet(ConductorPassenger passenger) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PassengerDetailSheet(
        tripRunId: widget.args.tripRunId,
        carriageNumber: _carriageNumber,
        passenger: passenger,
        formatTime: _formatLocalTime,
        statusBadge: _statusBadge,
        onActionDone: () {
          _loadPassengers();
        },
        onMessage: _showMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredPassengers;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildTopBar(),
                if (widget.args.carriages.length > 1) ...[
                  const SizedBox(height: 12),
                  _buildCarriageChips(),
                ],
                const SizedBox(height: 12),
                _buildStatusChips(),
                const SizedBox(height: 12),
                _buildSearchField(),
                const SizedBox(height: 12),
                Expanded(
                  child: RefreshIndicator(
                    color: _primaryRed,
                    onRefresh: _loadPassengers,
                    child: _buildListBody(items),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: _iconCircle,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: _navy,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ركاب عربة $_carriageNumber',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              if (widget.args.trainNumber.isNotEmpty)
                Text(
                  'قطر ${widget.args.trainNumber}',
                  style: const TextStyle(fontSize: 12, color: _mutedText),
                ),
            ],
          ),
        ),
        Text(
          '${_passengers.length} راكب',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _mutedText,
          ),
        ),
      ],
    );
  }

  Widget _buildCarriageChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.args.carriages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final number = widget.args.carriages[index];
          final selected = number == _carriageNumber;
          return GestureDetector(
            onTap: () {
              if (number == _carriageNumber) return;
              setState(() => _carriageNumber = number);
              _loadPassengers();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _navy : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? _navy : const Color(0xFFE1E5EC),
                ),
              ),
              child: Text(
                'عربة $number',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : _navy,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _statusOptions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final (value, label) = _statusOptions[index];
          final selected = value == _statusFilter;
          return GestureDetector(
            onTap: () {
              if (value == _statusFilter) return;
              setState(() => _statusFilter = value);
              _loadPassengers();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _primaryRed : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? _primaryRed : const Color(0xFFE1E5EC),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : _mutedText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (v) => setState(() => _searchQuery = v),
      style: const TextStyle(fontSize: 13, color: _navy),
      decoration: InputDecoration(
        hintText: 'ابحث بالاسم أو رقم الحجز أو رقم المقعد',
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9AA3B2)),
        prefixIcon: const Icon(Icons.search_rounded, color: _mutedText, size: 20),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.close_rounded, color: _mutedText, size: 18),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE1E5EC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE1E5EC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primaryRed),
        ),
      ),
    );
  }

  Widget _buildListBody(List<ConductorPassenger> items) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryRed),
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE1E5EC)),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: _iconCircle,
                  child: Icon(Icons.error_outline_rounded, color: _primaryRed),
                ),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: _mutedText),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _loadPassengers,
                  child: const Text(
                    'إعادة المحاولة',
                    style: TextStyle(color: _primaryRed, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE1E5EC)),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: _iconCircle,
                  child: Icon(Icons.groups_outlined, color: _navy),
                ),
                const SizedBox(height: 12),
                Text(
                  _searchQuery.trim().isNotEmpty
                      ? 'مفيش نتائج مطابقة للبحث ده'
                      : 'مفيش ركاب في عربة $_carriageNumber حالياً',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final p = items[index];
        final (label, color, bg) = _statusBadge(p.status);
        final checkedTime = _formatLocalTime(p.checkedAt);
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openPassengerSheet(p),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE1E5EC)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _iconCircle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'مقعد',
                        style: TextStyle(fontSize: 10, color: _mutedText),
                      ),
                      Text(
                        p.seatNumber > 0 ? '${p.seatNumber}' : '—',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.passengerName.isEmpty ? 'راكب' : p.passengerName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.bookingReference.isEmpty
                            ? 'بدون رقم حجز'
                            : p.bookingReference,
                        style: const TextStyle(fontSize: 12, color: _mutedText),
                      ),
                      if (checkedTime.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'اتّفحص الساعة $checkedTime',
                          style: const TextStyle(fontSize: 11, color: _green),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PassengerDetailSheet extends StatefulWidget {
  final String tripRunId;
  final int carriageNumber;
  final ConductorPassenger passenger;
  final String Function(String) formatTime;
  final (String, Color, Color) Function(String) statusBadge;
  final VoidCallback onActionDone;
  final void Function(String) onMessage;

  const _PassengerDetailSheet({
    required this.tripRunId,
    required this.carriageNumber,
    required this.passenger,
    required this.formatTime,
    required this.statusBadge,
    required this.onActionDone,
    required this.onMessage,
  });

  @override
  State<_PassengerDetailSheet> createState() => _PassengerDetailSheetState();
}

class _PassengerDetailSheetState extends State<_PassengerDetailSheet> {
  static const _navy = Color(0xFF0B1F4B);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _mutedText = Color(0xFF5B6475);
  static const _green = Color(0xFF1B9A5A);

  bool _loadingDetail = true;
  bool _submitting = false;
  ConductorTicketDetail? _detail;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    if (widget.passenger.ticketId.isEmpty) {
      if (mounted) setState(() => _loadingDetail = false);
      return;
    }
    try {
      final d = await ApiService.getConductorTicket(widget.passenger.ticketId);
      if (!mounted) return;
      setState(() => _detail = d);
    } catch (_) {
      // Graceful fallback to list row data.
    } finally {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  Future<void> _checkTicket() async {
    if (_submitting || widget.passenger.ticketId.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final result = await ApiService.scanTicket(
        tripRunId: widget.tripRunId,
        ticketId: widget.passenger.ticketId,
      );
      if (!mounted) return;
      Navigator.pop(context);
      widget.onMessage(result.message);
      widget.onActionDone();
    } catch (e) {
      if (!mounted) return;
      widget.onMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _addNote() async {
    final controller = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'إضافة ملاحظة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'اكتب الملاحظة هنا...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text(
                'حفظ',
                style: TextStyle(color: _primaryRed),
              ),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (note == null || note.trim().isEmpty || !mounted) return;

    setState(() => _submitting = true);
    try {
      await ApiService.addConductorNote(
        trainRunId: widget.tripRunId,
        ticketId: widget.passenger.ticketId,
        text: note.trim(),
      );
      if (!mounted) return;
      widget.onMessage('تم حفظ الملاحظة بنجاح');
    } catch (e) {
      if (!mounted) return;
      widget.onMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _detail;
    final p = widget.passenger;
    final statusRaw = d != null && d.status.isNotEmpty ? d.status : p.status;
    final (statusLabel, statusColor, statusBg) = widget.statusBadge(statusRaw);
    final name = d != null && d.passengerName.isNotEmpty
        ? d.passengerName
        : (p.passengerName.isEmpty ? 'راكب' : p.passengerName);
    final ref = d != null && d.bookingReference.isNotEmpty
        ? d.bookingReference
        : p.bookingReference;
    final carriage =
        d != null && d.carriageNumber > 0 ? d.carriageNumber : widget.carriageNumber;
    final seat = d != null && d.seatNumber > 0 ? d.seatNumber : p.seatNumber;
    final isChecked = d?.isChecked ?? p.isChecked;
    final route = d != null && d.fromStation.isNotEmpty && d.toStation.isNotEmpty
        ? '${d.fromStation} ← ${d.toStation}'
        : '';
    final depTime = d != null ? widget.formatTime(d.departure) : '';
    final fine = d?.outstandingFineAmount ?? 0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loadingDetail)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primaryRed,
                      ),
                    ),
                  ),
                ),
              if (ref.isNotEmpty) _infoRow('رقم الحجز', ref),
              _infoRow('الموقع', 'عربة $carriage · مقعد $seat'),
              if (route.isNotEmpty) _infoRow('المسار', route),
              if (depTime.isNotEmpty) _infoRow('موعد التحرك', depTime),
              if (fine > 0)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCDADA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFB42020),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'غرامة مستحقة: ${fine % 1 == 0 ? fine.toInt() : fine.toStringAsFixed(2)} جنيه',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB42020),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              if (!isChecked && p.ticketId.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _checkTicket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'تأكيد فحص التذكرة',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: _submitting ? null : _addNote,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _navy,
                    side: const BorderSide(color: Color(0xFFE1E5EC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'إضافة ملاحظة',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 13, color: _mutedText),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
