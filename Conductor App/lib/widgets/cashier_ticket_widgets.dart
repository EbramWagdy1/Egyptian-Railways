import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../screens/scan_ticket_screen.dart';
import '../screens/ticket_already_activated_screen.dart';
import '../screens/ticket_detail_screen.dart';
import '../services/api_service.dart';

class CashierColors {
  CashierColors._();

  static const Color bgColor = Color(0xFFF3F5F9);
  static const Color primaryRed = Color(0xFFD92D2D);
  static const Color navy = Color(0xFF0B1F4B);
  static const Color cardNavy = Color(0xFF12254A);
  static const Color iconCircle = Color(0xFFE3ECF8);
  static const Color mutedText = Color(0xFF5B6475);
  static const Color border = Color(0xFFE8ECF2);
  static const Color green = Color(0xFF1B9A5A);
  static const Color greenBg = Color(0xFFD7EFE3);
  static const Color amberText = Color(0xFF92400E);
  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);
  static const Color redText = Color(0xFFB42020);
  static const Color redBg = Color(0xFFFDE8E8);
  static const Color redBorder = Color(0xFFF8B4B4);
}

class CashierFormatters {
  CashierFormatters._();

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

  /// Parses `"2026-12-08T07:05:00Z"` or `"07:05:00"` into `"07:05"`.
  static String hhmm(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '—';
    if (trimmed.contains('T') || trimmed.contains('-')) {
      final parsed = DateTime.tryParse(trimmed);
      if (parsed != null) {
        final dt = (trimmed.endsWith('Z') || trimmed.contains('+'))
            ? parsed.toLocal()
            : parsed;
        final h = dt.hour.toString().padLeft(2, '0');
        final m = dt.minute.toString().padLeft(2, '0');
        return '$h:$m';
      }
    }
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(trimmed);
    if (match == null) return trimmed;
    return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}';
  }

  /// `"2026-06-09"` -> `"الثلاثاء 9 يونيو"`
  static String arabicDate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return trimmed;
    final dt = (trimmed.endsWith('Z') || trimmed.contains('+'))
        ? parsed.toLocal()
        : parsed;
    return '${_weekdays[dt.weekday - 1]} ${dt.day} ${_months[dt.month - 1]}';
  }

  /// Formats previous activation time cleanly (e.g. `"اليوم 08:41"` or `"9 يونيو 08:41"`).
  static String activationWhen(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      final dt = (trimmed.endsWith('Z') || trimmed.contains('+'))
          ? parsed.toLocal()
          : parsed;
      final time =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      final now = DateTime.now();
      final isToday =
          dt.year == now.year && dt.month == now.month && dt.day == now.day;
      if (isToday) return 'اليوم $time';
      return '${dt.day} ${_months[dt.month - 1]} $time';
    }
    return hhmm(trimmed);
  }
}

class CashierNavigation {
  CashierNavigation._();

  /// Returns to the scanner screen ready for the next ticket.
  static void goToNextScan(BuildContext context, {required bool fromScanner}) {
    if (fromScanner) {
      var foundScanner = false;
      Navigator.popUntil(context, (route) {
        if (route.settings.name == AppRoutes.scanTicket) {
          foundScanner = true;
          return true;
        }
        return route.isFirst;
      });
      if (!foundScanner && context.mounted) {
        Navigator.pushNamed(
          context,
          AppRoutes.scanTicket,
          arguments: ScanTicketArgs.cashier(
            stationName: ApiService.staffStation ?? '',
            windowLabel: ApiService.staffWindow ?? '',
          ),
        );
      }
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.scanTicket,
      arguments: ScanTicketArgs.cashier(
        stationName: ApiService.staffStation ?? '',
        windowLabel: ApiService.staffWindow ?? '',
      ),
    );
  }

  /// Returns to the app's home screen (Cashier Home or Conductor Home).
  static void goHome(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  /// Dispatches a [CashierScanResponse] to Screen 42, 43, 45, or an error sheet.
  static Future<void> handleScanResponse(
    BuildContext context,
    CashierScanResponse response, {
    bool fromScanner = true,
  }) async {
    if (!context.mounted) return;
    switch (response.outcome) {
      case CashierScanOutcome.readyToActivate:
        await Navigator.pushNamed(
          context,
          AppRoutes.ticketDetail,
          arguments: TicketDetailArgs(
            ticket: response.ticket,
            fromScanner: fromScanner,
          ),
        );
        break;
      case CashierScanOutcome.fineDue:
        await Navigator.pushNamed(
          context,
          AppRoutes.ticketFineDetail,
          arguments: TicketDetailArgs(
            ticket: response.ticket,
            fromScanner: fromScanner,
          ),
        );
        break;
      case CashierScanOutcome.alreadyActivated:
        await Navigator.pushNamed(
          context,
          AppRoutes.ticketAlreadyActivated,
          arguments: TicketAlreadyActivatedArgs(
            ticket: response.ticket,
            fromScanner: fromScanner,
          ),
        );
        break;
      case CashierScanOutcome.invalid:
        await showInvalidTicketSheet(context, response.message);
        break;
    }
  }

  /// Prompts for a booking reference, fetches tickets, lets the cashier pick
  /// one if there are multiple passengers, scans it, and navigates to 42/43/45.
  static Future<void> runManualLookup(
    BuildContext context, {
    required bool fromScanner,
    ValueChanged<bool>? onBusyChanged,
  }) async {
    final reference = await showDialog<String>(
      context: context,
      builder: (_) => const CashierReferenceDialog(),
    );
    if (reference == null || reference.trim().isEmpty || !context.mounted) {
      return;
    }

    onBusyChanged?.call(true);
    List<CashierTicketDetails> tickets;
    try {
      tickets = await ApiService.cashierLookupBooking(reference.trim());
    } catch (e) {
      onBusyChanged?.call(false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
      return;
    }
    onBusyChanged?.call(false);
    if (!context.mounted) return;

    if (tickets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مفيش تذاكر برقم الحجز ده')),
      );
      return;
    }

    final picked =
        tickets.length == 1 ? tickets.first : await _pickTicket(context, tickets);
    if (picked == null || !context.mounted) return;

    onBusyChanged?.call(true);
    try {
      final response = await ApiService.cashierScanTicket(
        picked.ticketId,
        fallbackTicket: picked,
      );
      onBusyChanged?.call(false);
      if (!context.mounted) return;
      await handleScanResponse(context, response, fromScanner: fromScanner);
    } catch (e) {
      onBusyChanged?.call(false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  static Future<CashierTicketDetails?> _pickTicket(
    BuildContext context,
    List<CashierTicketDetails> tickets,
  ) {
    return showModalBottomSheet<CashierTicketDetails>(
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
                    color: CashierColors.navy,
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
                            color: CashierColors.navy,
                          ),
                        ),
                        subtitle: Text(
                          ticket.carriageAndSeatLabel == '—'
                              ? ticket.bookingReference
                              : ticket.carriageAndSeatLabel,
                        ),
                        trailing: CashierStatusPill.fromTicket(ticket),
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

  static Future<void> showInvalidTicketSheet(
    BuildContext context,
    String message,
  ) {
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
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: CashierColors.primaryRed,
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'التذكرة غير صالحة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: CashierColors.primaryRed,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: CashierColors.mutedText,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CashierColors.primaryRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'حسناً',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class CashierReferenceDialog extends StatefulWidget {
  const CashierReferenceDialog({super.key});

  @override
  State<CashierReferenceDialog> createState() => _CashierReferenceDialogState();
}

class _CashierReferenceDialogState extends State<CashierReferenceDialog> {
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
          'إدخال رقم الحجز',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'مثال: ENR-482913'),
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
              style: TextStyle(color: CashierColors.primaryRed),
            ),
          ),
        ],
      ),
    );
  }
}

class CashierTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const CashierTopBar({
    super.key,
    required this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: CashierColors.iconCircle,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: CashierColors.navy,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: CashierColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

class CashierStatusPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;

  const CashierStatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.textColor,
  });

  factory CashierStatusPill.fromTicket(
    CashierTicketDetails ticket, {
    bool isFineMode = false,
  }) {
    final normalized = ticket.status.toLowerCase();
    if (isFineMode || normalized.contains('fine')) {
      return CashierStatusPill(
        label: normalized.contains('fine')
            ? ticket.localizedStatusLabel
            : 'غرامة مستحقة',
        background: CashierColors.redBg,
        textColor: CashierColors.redText,
      );
    }
    if (normalized.contains('already') || normalized == 'activated') {
      return CashierStatusPill(
        label: ticket.localizedStatusLabel,
        background: CashierColors.greenBg,
        textColor: CashierColors.green,
      );
    }
    return CashierStatusPill(
      label: ticket.localizedStatusLabel,
      background: CashierColors.amberBg,
      textColor: CashierColors.amberText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class CashierInfoRow {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;

  const CashierInfoRow({
    required this.label,
    this.value,
    this.valueWidget,
    this.valueColor,
  });
}

class CashierInfoCard extends StatelessWidget {
  final String? header;
  final List<CashierInfoRow> rows;

  const CashierInfoCard({
    super.key,
    this.header,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CashierColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null && header!.isNotEmpty) ...[
            Text(
              header!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: CashierColors.navy,
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: CashierColors.border),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0 || (header != null && header!.isNotEmpty))
              const SizedBox(height: 11),
            Row(
              children: [
                Text(
                  rows[i].label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CashierColors.mutedText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: rows[i].valueWidget ??
                        Text(
                          (rows[i].value == null || rows[i].value!.isEmpty)
                              ? '—'
                              : rows[i].value!,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: rows[i].valueColor ?? CashierColors.navy,
                          ),
                        ),
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1) ...[
              const SizedBox(height: 11),
              const Divider(height: 1, color: CashierColors.border),
            ],
          ],
        ],
      ),
    );
  }
}

class CashierTripCard extends StatelessWidget {
  final CashierTicketDetails ticket;

  const CashierTripCard({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (ticket.trainNumber.isNotEmpty) 'قطر ${ticket.trainNumber}',
      if (ticket.travelDate.isNotEmpty)
        CashierFormatters.arabicDate(ticket.travelDate),
      if (ticket.carriageNumber.isNotEmpty) 'عربة ${ticket.carriageNumber}',
      if (ticket.seatNumber.isNotEmpty) 'كرسي ${ticket.seatNumber}',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CashierColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ticket.routeLabel.isEmpty ? 'تفاصيل الرحلة' : ticket.routeLabel,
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
                CashierFormatters.hhmm(ticket.departureTime),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                CashierFormatters.hhmm(ticket.arrivalTime),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          if (subtitleParts.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitleParts.join(' · '),
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFB8C2D6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CashierActionButtons extends StatelessWidget {
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool isLoading;
  final String secondaryLabel;
  final VoidCallback? onSecondary;

  const CashierActionButtons({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.isLoading = false,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : onPrimary,
              style: ElevatedButton.styleFrom(
                backgroundColor: CashierColors.primaryRed,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    CashierColors.primaryRed.withValues(alpha: 0.7),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      primaryLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : onSecondary,
              style: ElevatedButton.styleFrom(
                backgroundColor: CashierColors.iconCircle,
                foregroundColor: CashierColors.navy,
                disabledBackgroundColor:
                    CashierColors.iconCircle.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                secondaryLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
