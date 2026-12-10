import 'package:flutter/material.dart';

import '../models/cashier_models.dart';
import '../widgets/cashier_ticket_widgets.dart';

class TicketAlreadyActivatedArgs {
  final CashierTicketDetails ticket;
  final bool fromScanner;

  const TicketAlreadyActivatedArgs({
    required this.ticket,
    this.fromScanner = true,
  });
}

/// Screen 45: Ticket was already activated (409 AlreadyActivated).
class TicketAlreadyActivatedScreen extends StatelessWidget {
  final TicketAlreadyActivatedArgs args;

  const TicketAlreadyActivatedScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final ticket = args.ticket;
    final when = CashierFormatters.activationWhen(ticket.activatedAt);
    final windowDisplay = _formatWindow(ticket.activatedWindow);
    final stationDisplay = _formatStation(ticket.activatedStation);

    final previousParts = <String>[
      if (when.isNotEmpty && when != '—') 'اتفعلت $when',
      if (windowDisplay.isNotEmpty) windowDisplay,
      if (stationDisplay.isNotEmpty) stationDisplay,
    ];
    final subtitle = previousParts.isNotEmpty
        ? previousParts.join(' · ')
        : (ticket.message.isNotEmpty
            ? ticket.message
            : 'تم تفعيل هذه التذكرة مسبقاً');

    final trainAndRoute = <String>[
      if (ticket.trainNumber.isNotEmpty) ticket.trainNumber,
      if (ticket.routeLabel.isNotEmpty) ticket.routeLabel,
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
                        backgroundColor: CashierColors.redBg,
                        child: Icon(
                          Icons.close_rounded,
                          color: CashierColors.primaryRed,
                          size: 42,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'التذكرة مفعّلة قبل كده',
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
                          if (when.isNotEmpty && when != '—')
                            CashierInfoRow(
                              label: 'وقت التفعيل السابق',
                              value: when,
                              valueColor: CashierColors.redText,
                            ),
                          if (stationDisplay.isNotEmpty ||
                              windowDisplay.isNotEmpty)
                            CashierInfoRow(
                              label: 'المحطة والشباك',
                              value: [
                                if (stationDisplay.isNotEmpty) stationDisplay,
                                if (windowDisplay.isNotEmpty) windowDisplay,
                              ].join(' · '),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: CashierColors.redBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: CashierColors.redBorder),
                        ),
                        child: const Text(
                          'لو الراكب بيقول إنها ماتفعّلتش، حوّله للمشرف.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CashierColors.redText,
                          ),
                        ),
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

  String _formatStation(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains('محطة')) return trimmed;
    return 'محطة $trimmed';
  }
}
