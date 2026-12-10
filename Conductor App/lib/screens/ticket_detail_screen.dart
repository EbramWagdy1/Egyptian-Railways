import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../widgets/cashier_ticket_widgets.dart';
import 'ticket_activated_screen.dart';
import 'ticket_already_activated_screen.dart';

class TicketDetailArgs {
  final CashierTicketDetails ticket;
  final bool fromScanner;

  const TicketDetailArgs({
    required this.ticket,
    this.fromScanner = true,
  });
}

/// Screen 42: Ticket details (normal / ready to activate).
/// Also hosts the shared ticket-review body used by Screen 43 (fine due).
class TicketDetailScreen extends StatelessWidget {
  final TicketDetailArgs args;

  const TicketDetailScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return CashierTicketReviewScaffold(
      args: args,
      isFineMode: false,
    );
  }
}

class CashierTicketReviewScaffold extends StatefulWidget {
  final TicketDetailArgs args;
  final bool isFineMode;

  const CashierTicketReviewScaffold({
    super.key,
    required this.args,
    required this.isFineMode,
  });

  @override
  State<CashierTicketReviewScaffold> createState() =>
      _CashierTicketReviewScaffoldState();
}

class _CashierTicketReviewScaffoldState
    extends State<CashierTicketReviewScaffold> {
  bool _isSubmitting = false;

  CashierTicketDetails get _ticket => widget.args.ticket;

  Future<void> _activate() async {
    if (_isSubmitting) return;
    if (_ticket.ticketId.isEmpty) {
      _showError('معرف التذكرة غير متوفر');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final response = await ApiService.activateCashierTicket(
        ticketId: _ticket.ticketId,
        collectFine: widget.isFineMode,
        fallbackTicket: _ticket,
      );
      if (!mounted) return;

      switch (response.outcome) {
        case CashierScanOutcome.readyToActivate:
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.ticketActivated,
            arguments: TicketActivatedArgs(
              result: CashierActivationResult(
                ticket: response.ticket,
                fineCollected: widget.isFineMode,
                message: response.message,
              ),
              fromScanner: widget.args.fromScanner,
            ),
          );
          break;
        case CashierScanOutcome.alreadyActivated:
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.ticketAlreadyActivated,
            arguments: TicketAlreadyActivatedArgs(
              ticket: response.ticket,
              fromScanner: widget.args.fromScanner,
            ),
          );
          break;
        case CashierScanOutcome.fineDue:
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.ticketFineDetail,
            arguments: TicketDetailArgs(
              ticket: response.ticket,
              fromScanner: widget.args.fromScanner,
            ),
          );
          break;
        case CashierScanOutcome.invalid:
          _showError(response.message);
          break;
      }
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;
    final referenceDisplay = ticket.bookingReference.isNotEmpty
        ? ticket.bookingReference
        : ticket.ticketId;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: CashierColors.bgColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const CashierTopBar(title: 'بيانات التذكرة'),
                      const SizedBox(height: 16),
                      CashierInfoCard(
                        rows: [
                          CashierInfoRow(
                            label: 'رقم الحجز',
                            value: referenceDisplay,
                          ),
                          CashierInfoRow(
                            label: 'حالة التذكرة',
                            valueWidget: CashierStatusPill.fromTicket(
                              ticket,
                              isFineMode: widget.isFineMode,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CashierTripCard(ticket: ticket),
                      const SizedBox(height: 12),
                      CashierInfoCard(
                        header: 'بيانات الراكب',
                        rows: [
                          CashierInfoRow(
                            label: 'الاسم',
                            value: ticket.passengerName,
                          ),
                          CashierInfoRow(
                            label: 'البطاقة',
                            value: ticket.formattedDocument,
                          ),
                          CashierInfoRow(
                            label: 'نوع الراكب',
                            value: ticket.localizedPassengerType,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (widget.isFineMode)
                        _buildFineNotice(ticket)
                      else
                        _buildIdentityNotice(),
                    ],
                  ),
                ),
              ),
              CashierActionButtons(
                primaryLabel: widget.isFineMode
                    ? 'تحصيل الغرامة وتفعيل التذكرة'
                    : 'تفعيل التذكرة',
                onPrimary: _activate,
                isLoading: _isSubmitting,
                secondaryLabel: 'مسح تذكرة تالية',
                onSecondary: () => CashierNavigation.goToNextScan(
                  context,
                  fromScanner: widget.args.fromScanner,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: CashierColors.amberBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CashierColors.amberBorder),
      ),
      child: const Text(
        'اطلب بطاقة الراكب وراجع الاسم قبل التفعيل',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: CashierColors.amberText,
        ),
      ),
    );
  }

  Widget _buildFineNotice(CashierTicketDetails ticket) {
    final amountText = ticket.formattedFineAmount;
    final detailParts = <String>[
      if (ticket.fineReason.isNotEmpty) ticket.fineReason,
      if (amountText.isNotEmpty) 'قيمة الغرامة المستحقة: $amountText',
      if (ticket.fineReason.isEmpty && amountText.isEmpty)
        'توجد غرامة مستحقة على التذكرة يجب تحصيلها قبل التفعيل',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CashierColors.redBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CashierColors.redBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: CashierColors.redText,
                size: 18,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'غرامة مستحقة على الراكب',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: CashierColors.redText,
                  ),
                ),
              ),
              if (amountText.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    amountText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: CashierColors.redText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            detailParts.join(' · '),
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: CashierColors.redText,
            ),
          ),
        ],
      ),
    );
  }
}
