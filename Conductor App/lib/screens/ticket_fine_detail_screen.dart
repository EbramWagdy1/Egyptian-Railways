import 'package:flutter/material.dart';

import 'ticket_detail_screen.dart';

/// Screen 43: Ticket details when a fine is due (422 FineDue).
class TicketFineDetailScreen extends StatelessWidget {
  final TicketDetailArgs args;

  const TicketFineDetailScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return CashierTicketReviewScaffold(
      args: args,
      isFineMode: true,
    );
  }
}
