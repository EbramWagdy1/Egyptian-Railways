import 'package:flutter/material.dart';

import '../models/cashier_models.dart';
import '../widgets/cashier_ticket_widgets.dart';

class TicketActivatedArgs {
  final CashierActivationResult result;
  final bool fromScanner;

  const TicketActivatedArgs({
    required this.result,
    this.fromScanner = true,
  });
}

/// Screen 44: Ticket activated successfully.
class TicketActivatedScreen extends StatelessWidget {
  final TicketActivatedArgs args;

  const TicketActivatedScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final ticket = args.result.ticket;
    final trainDisplay = ticket.trainNumber.isNotEmpty
        ? 'قطار ${ticket.trainNumber}'
        : 'القطار';
    final subtitle = ticket.trainNumber.isNotEmpty
        ? 'الراكب يقدر يركب $trainDisplay دلوقتي'
        : (args.result.message.isNotEmpty
            ? args.result.message
            : 'التذكرة مفعّلة وجاهزة للصعود');

    final trainAndRoute = <String>[
      if (ticket.trainNumber.isNotEmpty) ticket.trainNumber,
      if (ticket.routeLabel.isNotEmpty) ticket.routeLabel,
    ].join(' · ');

    final activationTime = ticket.activatedAt.isNotEmpty
        ? CashierFormatters.hhmm(ticket.activatedAt)
        : '';
    final windowDisplay = _formatWindow(ticket.activatedWindow);
    final activationDetails = <String>[
      if (activationTime.isNotEmpty && activationTime != '—') activationTime,
      if (windowDisplay.isNotEmpty) windowDisplay,
      if (ticket.activatedStation.isNotEmpty) ticket.activatedStation,
    ].join(' · ');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: CashierColors.bgColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: CashierColors.green,
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'تم تفعيل التذكرة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: CashierColors.navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CashierColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 24),
                      CashierInfoCard(
                        rows: [
                          if (ticket.bookingReference.isNotEmpty)
                            CashierInfoRow(
                              label: 'رقم الحجز',
                              value: ticket.bookingReference,
                            ),
                          CashierInfoRow(
                            label: 'الراكب',
                            value: ticket.passengerName,
                          ),
                          CashierInfoRow(
                            label: 'القطار',
                            value: trainAndRoute,
                          ),
                          CashierInfoRow(
                            label: 'العربة والكرسي',
                            value: ticket.carriageAndSeatLabel,
                          ),
                          CashierInfoRow(
                            label: 'وقت التفعيل',
                            value: activationDetails.isEmpty
                                ? 'الآن'
                                : activationDetails,
                            valueColor: CashierColors.green,
                          ),
                          if (args.result.fineCollected &&
                              ticket.formattedFineAmount.isNotEmpty)
                            CashierInfoRow(
                              label: 'الغرامة المحصلة',
                              value: ticket.formattedFineAmount,
                              valueColor: CashierColors.green,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              CashierActionButtons(
                primaryLabel: 'مسح تذكرة تالية',
                onPrimary: () => CashierNavigation.goToNextScan(
                  context,
                  fromScanner: args.fromScanner,
                ),
                secondaryLabel: 'الرجوع للرئيسية',
                onSecondary: () => CashierNavigation.goHome(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatWindow(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains('شباك')) return trimmed;
    return 'شباك $trimmed';
  }
}
