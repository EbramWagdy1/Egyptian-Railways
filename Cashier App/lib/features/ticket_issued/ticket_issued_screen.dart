import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/identity_verification_dialog.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../activation_success/activation_success_screen.dart';
import '../booking/booking_screen.dart';
import '../ticket_fine/ticket_fine_screen.dart';
import 'ticket_issued_widgets.dart';

class TicketIssuedScreen extends StatefulWidget {
  final TrainTripModel trip;
  final String fromStation;
  final String toStation;
  final List<int> seatNumbers;
  final int carriageNumber;
  final String fromStationId;
  final String toStationId;
  final List<String> seatHoldIds;
  final List<Map<String, dynamic>> passengers;

  const TicketIssuedScreen({
    super.key,
    required this.trip,
    required this.fromStation,
    required this.toStation,
    required this.seatNumbers,
    required this.carriageNumber,
    required this.fromStationId,
    required this.toStationId,
    required this.seatHoldIds,
    required this.passengers,
  });

  @override
  State<TicketIssuedScreen> createState() => _TicketIssuedScreenState();
}

class _TicketIssuedScreenState extends State<TicketIssuedScreen> {
  final CashierApiService _cashierApi = CashierApiService();
  Map<String, dynamic>? _booking;
  List<Map<String, dynamic>>? _tickets;
  final Set<String> _activatedTicketIds = {};
  Map<String, dynamic>? _firstActivationResult;
  bool _isIssuing = false;

  Future<void> _issueTicket(
    BuildContext context, {
    required bool showQr,
  }) async {
    if (_isIssuing) return;
    setState(() => _isIssuing = true);
    try {
      if (_booking == null) {
        final terms = await _cashierApi.bookingTerms();
        if (!mounted) return;
        final termsVersion = terms['version']?.toString().trim();
        if (termsVersion == null || termsVersion.isEmpty) {
          throw const FormatException(
            'The booking terms response did not include a version.',
          );
        }
        _booking = await _cashierApi.createWalkInBooking(
          tripRunId: widget.trip.id,
          fromStationId: widget.fromStationId,
          toStationId: widget.toStationId,
          seatHoldIds: widget.seatHoldIds,
          passengers: widget.passengers,
          termsVersion: termsVersion,
        );
        if (!mounted) return;
      }
      _tickets ??= (_booking?['tickets'] as List? ?? const [])
          .whereType<Map>()
          .map((ticket) => Map<String, dynamic>.from(ticket))
          .toList();
      if (_tickets!.isEmpty) {
        throw StateError('The booking response did not contain any tickets.');
      }

      if (!context.mounted) return;
      final passengers = <PassengerIdentityInfo>[
        for (var i = 0; i < _tickets!.length; i++)
          PassengerIdentityInfo.fromMap({
            ..._tickets![i],
            if (i < widget.passengers.length)
              for (final entry in widget.passengers[i].entries)
                if (entry.value != null &&
                    entry.value.toString().trim().isNotEmpty)
                  entry.key: entry.value,
          }),
      ];
      final identity = await showIdentityVerificationDialog(
        context,
        passengers: passengers,
      );
      if (identity == null || !context.mounted) return;

      for (final ticket in _tickets!) {
        final ticketId = ticket['ticketId']?.toString() ?? '';
        if (ticketId.isEmpty) {
          throw const FormatException(
            'A ticket in the booking response is missing its ID.',
          );
        }
        if (_activatedTicketIds.contains(ticketId)) continue;
        try {
          final activationResult = await _cashierApi.activateTicket(
            ticketId: ticketId,
            idVerified: identity.idVerified,
            nameMatches: identity.nameMatches,
            source: 'ManualEntry',
          );
          _firstActivationResult ??= activationResult;
          _activatedTicketIds.add(ticketId);
        } catch (error) {
          if (!_isFineDue(error, ticket)) rethrow;
          if (!context.mounted) return;
          final fineResult = await Navigator.push<Map<String, dynamic>>(
            context,
            MaterialPageRoute(
              builder: (_) => TicketFineScreen(
                scanResult: {'ticket': ticket, 'fineDue': true},
                source: 'ManualEntry',
                returnAfterActivation: true,
              ),
            ),
          );
          if (fineResult == null) return;
          _firstActivationResult ??= fineResult;
          _activatedTicketIds.add(ticketId);
        }
      }

      final qrTokens = _tickets!
          .map((ticket) => ticket['qrToken']?.toString() ?? '')
          .where((token) => token.isNotEmpty)
          .toList();
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ActivationSuccessScreen(
            activationResult: _firstActivationResult,
            qrTokens: showQr ? qrTokens : const [],
            returnToPreviousOnScanAnother: false,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _isIssuing = false);
    }
  }

  bool _isFineDue(Object error, Map<String, dynamic> ticket) {
    if (error is! ApiException || error.statusCode != 422) return false;
    final amount =
        num.tryParse(ticket['outstandingFineAmount']?.toString() ?? '') ?? 0;
    final details = '${error.message} ${error.details}'.toLowerCase();
    return amount > 0 ||
        details.contains('finedue') ||
        details.contains('fine due');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.ticketIssuedTitle,
                  style: AppFonts.sectionTitle.copyWith(fontSize: 24)),
              Text(
                'نقدي · ${formatCurrencyAmount(widget.trip.price * widget.passengers.length)} ${AppStrings.currency}',
                style: AppFonts.subtitle,
              ),
              const SizedBox(height: 18),
              IssuedTicketCard(
                trip: widget.trip,
                fromStation: widget.fromStation,
                toStation: widget.toStation,
                seatNumbers: widget.seatNumbers,
                carriageNumber: widget.carriageNumber,
              ),
              const Spacer(),
              PrimaryActionButton(
                label: AppStrings.activateAndViewQr,
                icon: Icons.check,
                onPressed: () => _issueTicket(context, showQr: true),
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.activateOnly,
                onPressed: () => _issueTicket(context, showQr: false),
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.bookAnotherTicket,
                isOutlined: true,
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const BookingScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
