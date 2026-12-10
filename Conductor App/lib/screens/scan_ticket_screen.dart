import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/api_service.dart';
import '../widgets/cashier_ticket_widgets.dart';

class ScanTicketArgs {
  final String tripRunId;
  final int carriageNumber;
  final int checked;
  final int total;
  final bool isCashier;
  final String stationName;
  final String windowLabel;

  const ScanTicketArgs({
    required this.tripRunId,
    required this.carriageNumber,
    required this.checked,
    required this.total,
    this.isCashier = false,
    this.stationName = '',
    this.windowLabel = '',
  });

  const ScanTicketArgs.cashier({
    this.stationName = '',
    this.windowLabel = '',
  })  : tripRunId = '',
        carriageNumber = 0,
        checked = 0,
        total = 0,
        isCashier = true;
}

class ScanTicketScreen extends StatefulWidget {
  final ScanTicketArgs args;

  const ScanTicketScreen({super.key, required this.args});

  @override
  State<ScanTicketScreen> createState() => _ScanTicketScreenState();
}

class _ScanTicketScreenState extends State<ScanTicketScreen> {
  final MobileScannerController _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 800,
    formats: const [BarcodeFormat.qrCode],
  );

  late int _checked = widget.args.checked;
  bool _isBusy = false;
  bool _torchOn = false;

  static const _bgColor = Color(0xFF0A1730);
  static const _frameColor = Color(0xFF14284B);
  static const _pillColor = Color(0xFF1E3764);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _navy = Color(0xFF0B1F4B);
  static const _green = Color(0xFF1B9A5A);
  static const _mutedText = Color(0xFF9AA3B2);

  bool get _isCashierMode => widget.args.isCashier;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isBusy || capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue?.trim();
    if (code == null || code.isEmpty) return;
    if (_isCashierMode) {
      await _processCashier(() => ApiService.cashierScanQr(code));
      return;
    }
    if (widget.args.tripRunId.isEmpty) {
      _showMessage('بيانات الرحلة غير متوفرة حالياً');
      return;
    }
    await _process(
      () => ApiService.scanQr(tripRunId: widget.args.tripRunId, code: code),
    );
  }

  Future<void> _processCashier(
    Future<CashierScanResponse> Function() action,
  ) async {
    setState(() => _isBusy = true);
    try {
      final response = await action();
      if (!mounted) return;
      await CashierNavigation.handleScanResponse(
        context,
        response,
        fromScanner: true,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Runs a scan request, then shows the valid / invalid result.
  Future<void> _process(Future<ScanResult> Function() action) async {
    setState(() => _isBusy = true);
    try {
      final result = await action();
      if (!mounted) return;
      if (result.isValid && !result.alreadyChecked) {
        setState(() => _checked++);
      }
      await _showResult(result);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _manualEntry() async {
    if (_isCashierMode) {
      await CashierNavigation.runManualLookup(
        context,
        fromScanner: true,
        onBusyChanged: (busy) {
          if (mounted) setState(() => _isBusy = busy);
        },
      );
      return;
    }

    if (widget.args.tripRunId.isEmpty) {
      _showMessage('بيانات الرحلة غير متوفرة حالياً');
      return;
    }

    final reference = await showDialog<String>(
      context: context,
      builder: (_) => const _ReferenceDialog(),
    );
    if (reference == null || reference.trim().isEmpty || !mounted) return;

    setState(() => _isBusy = true);
    List<BookingTicket> tickets;
    try {
      tickets = await ApiService.lookupBooking(
        tripRunId: widget.args.tripRunId,
        reference: reference.trim(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
      return;
    }
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (tickets.isEmpty) {
      _showMessage('مفيش تذاكر بالرقم ده في العربات بتاعتك');
      return;
    }

    final picked = tickets.length == 1 ? tickets.first : await _pickTicket(tickets);
    if (picked == null || !mounted) return;
    await _process(
      () => ApiService.scanTicket(
        tripRunId: widget.args.tripRunId,
        ticketId: picked.ticketId,
      ),
    );
  }

  Future<BookingTicket?> _pickTicket(List<BookingTicket> tickets) {
    return showModalBottomSheet<BookingTicket>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'اختار الراكب',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: tickets.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final ticket = tickets[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          ticket.passengerName.isEmpty
                              ? 'راكب ${index + 1}'
                              : ticket.passengerName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        subtitle: (ticket.carriageNumber > 0 || ticket.seat.isNotEmpty)
                            ? Text(
                                [
                                  if (ticket.carriageNumber > 0)
                                    'عربة ${ticket.carriageNumber}',
                                  if (ticket.seat.isNotEmpty)
                                    'مقعد ${ticket.seat}',
                                ].join(' · '),
                              )
                            : null,
                        onTap: () => Navigator.pop(sheetContext, ticket),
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

  Future<void> _addNoteForTicket(String ticketId) async {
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
    try {
      await ApiService.addConductorNote(
        trainRunId: widget.args.tripRunId,
        ticketId: ticketId,
        text: note.trim(),
      );
      if (!mounted) return;
      _showMessage('تم حفظ الملاحظة بنجاح');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _showResult(ScanResult result) {
    const amber = Color(0xFFD97706);
    final Color color;
    final String title;
    final IconData icon;
    if (!result.isValid) {
      color = _primaryRed;
      title = 'تذكرة غير صالحة';
      icon = Icons.close_rounded;
    } else if (result.alreadyChecked) {
      color = amber;
      title = 'تم فحص التذكرة مسبقاً';
      icon = Icons.info_outline_rounded;
    } else {
      color = _green;
      title = 'تذكرة صالحة';
      icon = Icons.check_rounded;
    }

    final details = <String>[
      if (result.passengerName != null) result.passengerName!,
      if (result.carriageNumber != null) 'عربة ${result.carriageNumber}',
      if (result.seat != null) 'مقعد ${result.seat}',
    ].join(' · ');

    final hasFine = result.fineAmount != null && result.fineAmount! > 0;
    final fineText = hasFine
        ? '${result.fineAmount! % 1 == 0 ? result.fineAmount!.toInt() : result.fineAmount!.toStringAsFixed(2)} جنيه'
        : '';

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    details,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                ],
                if (result.bookingReference != null &&
                    result.bookingReference!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'رقم الحجز: ${result.bookingReference}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5B6475),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  result.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF5B6475)),
                ),
                if (result.warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final warning in result.warnings)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        warning,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: amber,
                        ),
                      ),
                    ),
                ],
                if (hasFine) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCDADA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFB42020),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'غرامة مستحقة: $fineText',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB42020),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'فحص التذكرة اللي بعدها',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (result.ticketId != null && result.ticketId!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _addNoteForTicket(result.ticketId!);
                    },
                    child: const Text(
                      'إضافة ملاحظة',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleTorch() async {
    try {
      await _scanner.toggleTorch();
      if (mounted) setState(() => _torchOn = !_torchOn);
    } catch (_) {
      if (!mounted) return;
      _showMessage('الفلاش مش متاح على الجهاز ده');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isCashier = _isCashierMode;
    final carriage = widget.args.carriageNumber;
    final String pillText;
    if (isCashier) {
      final window = widget.args.windowLabel.isNotEmpty
          ? widget.args.windowLabel
          : (ApiService.staffWindow ?? '');
      final station = widget.args.stationName.isNotEmpty
          ? widget.args.stationName
          : (ApiService.staffStation ?? '');
      final parts = <String>[
        if (window.isNotEmpty)
          (window.contains('شباك') ? window : 'شباك $window'),
        if (station.isNotEmpty)
          (station.contains('محطة') ? station : 'محطة $station'),
      ];
      pillText = parts.isEmpty ? 'شباك التذاكر · تفعيل التذاكر' : parts.join(' · ');
    } else {
      final pill = StringBuffer('تم فحص $_checked / ${widget.args.total}');
      if (carriage > 0) pill.write(' · عربة $carriage');
      pillText = pill.toString();
    }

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
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: _pillColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isCashier ? 'امسح التذكرة' : 'فحص التذكرة',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _pillColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pillText,
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildScannerFrame(),
                      const SizedBox(height: 32),
                      Text(
                        isCashier
                            ? 'وجّه الكاميرا على QR التذكرة'
                            : 'امسح QR الراكب',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isCashier
                            ? 'هيتقرأ تلقائي، وبعدها تراجع بيانات الراكب وتفعّل التذكرة'
                            : 'النتيجة بتظهر فوراً: صالحة أو غير صالحة',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: _mutedText),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _isBusy ? null : _manualEntry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pillColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _pillColor,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'إدخال يدوي',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: _toggleTorch,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: _torchOn ? Colors.white : _mutedText,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'الفلاش',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScannerFrame() {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        color: _frameColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _scanner,
              onDetect: _onDetect,
              errorBuilder: (context, error) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'مش قادر أفتح الكاميرا، اسمح بصلاحية الكاميرا من الإعدادات',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: _mutedText),
                  ),
                ),
              ),
            ),
            Center(child: Container(height: 2, color: _primaryRed)),
            if (_isBusy)
              Container(
                color: const Color(0x990A1730),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceDialog extends StatefulWidget {
  const _ReferenceDialog();

  @override
  State<_ReferenceDialog> createState() => _ReferenceDialogState();
}

class _ReferenceDialogState extends State<_ReferenceDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text(
          'إدخال يدوي',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'رقم الحجز'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text(
              'بحث',
              style: TextStyle(color: Color(0xFFD92D2D)),
            ),
          ),
        ],
      ),
    );
  }
}
