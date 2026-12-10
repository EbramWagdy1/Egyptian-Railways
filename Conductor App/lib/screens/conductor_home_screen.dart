import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import 'carriage_passengers_screen.dart';
import 'scan_ticket_screen.dart';

class ConductorHomeScreen extends StatefulWidget {
  const ConductorHomeScreen({super.key});

  @override
  State<ConductorHomeScreen> createState() => _ConductorHomeScreenState();
}

class _ConductorHomeScreenState extends State<ConductorHomeScreen> {
  ConductorRun? _run;
  CarriageCounts? _counts;
  int? _selectedCarriage;

  // Each section loads (and fails) on its own.
  bool _loadingRun = true;
  bool _loadingCounts = true;
  String? _runError;
  String? _countsError;

  static const _bgColor = Color(0xFFF3F5F9);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _navy = Color(0xFF0B1F4B);
  static const _cardNavy = Color(0xFF12254A);
  static const _iconCircle = Color(0xFFE3ECF8);
  static const _mutedText = Color(0xFF5B6475);
  static const _green = Color(0xFF1B9A5A);
  static const _greenBg = Color(0xFFD7EFE3);
  static const _redText = Color(0xFFB42020);
  static const _redBg = Color(0xFFFCDADA);
  static const _blueBg = Color(0xFFE3ECF8);
  static const _trackColor = Color(0xFFDDE2EA);

  static const _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const _months = [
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _loadRun();
    await _loadCounts();
  }

  /// Trip details (header, trip card, carriage tabs).
  Future<void> _loadRun() async {
    if (!mounted) return;
    setState(() {
      _loadingRun = true;
      _runError = null;
    });
    try {
      final run = await ApiService.getCurrentRun();
      if (!mounted) return;
      setState(() {
        _run = run;
        _selectedCarriage ??= run.carriageNumber > 0
            ? run.carriageNumber
            : (run.carriages.isNotEmpty ? run.carriages.first : 0);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _runError = _cleanError(e));
    } finally {
      if (mounted) setState(() => _loadingRun = false);
    }
  }

  /// Check statistics (progress + the three tiles).
  Future<void> _loadCounts() async {
    final run = _run;
    final carriage = _selectedCarriage ?? 0;
    if (!mounted) return;
    if (run == null) {
      setState(() {
        _loadingCounts = false;
        _countsError = 'الإحصائيات هتظهر بعد ما بيانات الرحلة تتحمّل';
      });
      return;
    }
    setState(() {
      _loadingCounts = true;
      _countsError = null;
    });
    try {
      final CarriageCounts counts;
      if (run.tripRunId.isNotEmpty && carriage > 0) {
        counts = await ApiService.getCarriageCounts(
          tripRunId: run.tripRunId,
          carriageNumber: carriage,
        );
      } else {
        counts = run.counts;
      }
      if (!mounted) return;
      setState(() => _counts = counts);
    } catch (e) {
      if (!mounted) return;
      setState(() => _countsError = _cleanError(e));
    } finally {
      if (mounted) setState(() => _loadingCounts = false);
    }
  }

  Future<void> _selectCarriage(int number) async {
    if (_run == null || number == _selectedCarriage) return;
    // Drop the previous carriage's numbers so stale counts are never shown.
    setState(() {
      _selectedCarriage = number;
      _counts = null;
    });
    await _loadCounts();
  }

  Future<void> _openScanner() async {
    final run = _run;
    final carriage = _selectedCarriage ?? 0;
    if (run == null || run.tripRunId.isEmpty) {
      _showMessage('بيانات الرحلة لسه محملتش، جرّب تعيد المحاولة');
      return;
    }
    await Navigator.pushNamed(
      context,
      AppRoutes.scanTicket,
      arguments: ScanTicketArgs(
        tripRunId: run.tripRunId,
        carriageNumber: carriage,
        checked: _counts?.checked ?? 0,
        total: _counts?.total ?? 0,
      ),
    );
    if (mounted) _load();
  }

  Future<void> _onPassengerList() async {
    final run = _run;
    if (run == null || run.tripRunId.isEmpty) {
      _showMessage('بيانات الرحلة لسه محملتش، جرّب تعيد المحاولة');
      return;
    }
    final carriage = _selectedCarriage ??
        (run.carriages.isNotEmpty ? run.carriages.first : 1);
    await Navigator.pushNamed(
      context,
      AppRoutes.carriagePassengers,
      arguments: CarriagePassengersArgs(
        tripRunId: run.tripRunId,
        trainNumber: run.trainNumber,
        carriageNumber: carriage > 0 ? carriage : 1,
        carriages: run.carriages,
      ),
    );
    if (mounted) _load();
  }

  Future<void> _openNotifications() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _NotificationsSheet(formatTime: _hhmm),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'تسجيل الخروج',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: const Text('هل تريد تسجيل الخروج من حسابك؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'خروج',
                style: TextStyle(color: _primaryRed),
              ),
            ),
          ],
        ),
      ),
    );
    if (shouldLogout != true || !mounted) return;
    ApiService.clearToken();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.staffLogin,
      (_) => false,
    );
  }

  String _cleanError(Object e) => e.toString().replaceFirst('Exception: ', '');

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// "2026-12-09T16:00:00+00:00" -> local "18:00"
  /// "07:05:00" -> "07:05"
  String _hhmm(String value) {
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

  /// "2026-06-09" -> "الثلاثاء 9 يونيو"
  String _arabicDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    final date = parsed.toLocal();
    return '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    final run = _run;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: _primaryRed,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 16),
                  _buildHeader(run),
                  const SizedBox(height: 16),
                  if (run != null)
                    _buildTripCard(run)
                  else
                    _buildPlaceholder(
                      icon: Icons.train_rounded,
                      loading: _loadingRun,
                      message: _runError ?? 'تعذر تحميل بيانات الرحلة',
                      onRetry: _load,
                      height: 150,
                    ),
                  if (run != null) ...[
                    const SizedBox(height: 12),
                    _buildCarriageChips(run),
                  ],
                  const SizedBox(height: 12),
                  if (_counts != null)
                    _buildStatsCard(_counts!)
                  else
                    _buildPlaceholder(
                      icon: Icons.fact_check_outlined,
                      loading: _loadingCounts,
                      message: _countsError ?? 'تعذر تحميل إحصائيات الفحص',
                      onRetry: _loadCounts,
                      height: 150,
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _buildActions(),
        ],
      ),
    );
  }

  /// Shown in place of a section that is loading or failed to load.
  Widget _buildPlaceholder({
    required IconData icon,
    required bool loading,
    required String message,
    required VoidCallback onRetry,
    required double height,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E5EC)),
      ),
      child: loading
          ? const Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: _primaryRed,
                ),
              ),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _iconCircle,
                  child: Icon(icon, color: _mutedText, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _mutedText),
                ),
                const SizedBox(height: 2),
                TextButton(
                  onPressed: onRetry,
                  child: const Text(
                    'إعادة المحاولة',
                    style: TextStyle(color: _primaryRed, fontSize: 12),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader(ConductorRun? run) {
    final carriage = _selectedCarriage ?? 0;
    final trainNumber = run?.trainNumber ?? '';
    final parts = <String>[
      if (trainNumber.isNotEmpty) 'قطر $trainNumber',
      if (carriage > 0) 'عربة $carriage',
    ];
    if (parts.isEmpty) parts.add('الرحلة الحالية');
    return Row(
      children: [
        Text(
          parts.join(' · '),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const Spacer(),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: _iconCircle,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: _openNotifications,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: _navy,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: _iconCircle,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: _confirmLogout,
            icon: const Icon(
              Icons.logout_rounded,
              color: _navy,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTripCard(ConductorRun run) {
    final subtitle = <String>[
      if (run.className.isNotEmpty) run.className,
      if (run.travelDate.isNotEmpty) _arabicDate(run.travelDate),
    ].join(' · ');

    final String routeTitle;
    if (run.origin.isNotEmpty && run.destination.isNotEmpty) {
      routeTitle = '${run.origin} ← ${run.destination}';
    } else if (run.origin.isNotEmpty) {
      routeTitle = run.origin;
    } else if (run.destination.isNotEmpty) {
      routeTitle = run.destination;
    } else {
      routeTitle = 'قطر ${run.trainNumber}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardNavy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            routeTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _hhmm(run.departureTime),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (run.arrivalTime.isNotEmpty)
                Text(
                  _hhmm(run.arrivalTime),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Color(0xFFB8C2D6)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCarriageChips(ConductorRun run) {
    if (run.carriages.length < 2) return const SizedBox.shrink();
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: run.carriages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final number = run.carriages[index];
          final selected = number == _selectedCarriage;
          return GestureDetector(
            onTap: () => _selectCarriage(number),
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

  Widget _buildStatsCard(CarriageCounts c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'تم فحص ${c.checked} من ${c.total} راكب',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const Spacer(),
              Text(
                '${c.percent}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: _green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: c.progress,
              minHeight: 7,
              backgroundColor: _trackColor,
              valueColor: const AlwaysStoppedAnimation<Color>(_green),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatTile(
                value: c.valid,
                label: 'صالحة',
                background: _greenBg,
                color: _green,
              ),
              const SizedBox(width: 8),
              _buildStatTile(
                value: c.invalid,
                label: 'غير مفعّلة',
                background: _redBg,
                color: _redText,
              ),
              const SizedBox(width: 8),
              _buildStatTile(
                value: c.unchecked,
                label: 'لم تُفحص',
                background: _blueBg,
                color: _mutedText,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required int value,
    required String label,
    required Color background,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 8),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _openScanner,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'امسح QR التذكرة',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _onPassengerList,
              style: ElevatedButton.styleFrom(
                backgroundColor: _iconCircle,
                foregroundColor: _navy,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'قايمة ركاب العربة',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsSheet extends StatefulWidget {
  final String Function(String) formatTime;

  const _NotificationsSheet({required this.formatTime});

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  static const _navy = Color(0xFF0B1F4B);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _mutedText = Color(0xFF5B6475);
  static const _iconCircle = Color(0xFFE3ECF8);

  bool _loading = true;
  String? _error;
  List<AppNotification> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.getNotifications();
      if (!mounted) return;
      setState(() => _items = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ApiService.markAllNotificationsRead();
      if (!mounted) return;
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'الإشعارات',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const Spacer(),
                    if (_items.any((n) => !n.isRead))
                      TextButton(
                        onPressed: _markAllRead,
                        child: const Text(
                          'تحديد الكل كمقروء',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _primaryRed,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: CircularProgressIndicator(color: _primaryRed),
                  )
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: _mutedText),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _load,
                          child: const Text(
                            'إعادة المحاولة',
                            style: TextStyle(color: _primaryRed),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: _iconCircle,
                          child: Icon(
                            Icons.notifications_off_outlined,
                            color: _navy,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'مفيش إشعارات حالياً',
                          style: TextStyle(fontSize: 13, color: _mutedText),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final n = _items[index];
                        final time = widget.formatTime(n.createdAt);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                n.isRead ? _iconCircle : const Color(0xFFFCDADA),
                            child: Icon(
                              Icons.notifications_rounded,
                              size: 18,
                              color: n.isRead ? _navy : _primaryRed,
                            ),
                          ),
                          title: Text(
                            n.title.isEmpty ? 'إشعار' : n.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  n.isRead ? FontWeight.w600 : FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                          subtitle: n.body.isEmpty
                              ? null
                              : Text(
                                  n.body,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _mutedText,
                                  ),
                                ),
                          trailing: time.isEmpty
                              ? null
                              : Text(
                                  time,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: _mutedText,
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
      ),
    );
  }
}
