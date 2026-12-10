import 'package:flutter/material.dart';

import '../models/cashier_models.dart';
import '../screens/carriage_passengers_screen.dart';
import '../screens/cashier_home_screen.dart';
import '../screens/conductor_home_screen.dart';
import '../screens/scan_ticket_screen.dart';
import '../screens/staff_login_screen.dart';
import '../screens/ticket_activated_screen.dart';
import '../screens/ticket_already_activated_screen.dart';
import '../screens/ticket_detail_screen.dart';
import '../screens/ticket_fine_detail_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String staffLogin = '/staff-login';
  static const String conductorHome = '/conductor-home';
  static const String carriagePassengers = '/carriage-passengers';
  static const String cashierHome = '/cashier-home';
  static const String scanTicket = '/scan-ticket';
  static const String ticketDetail = '/ticket-detail';
  static const String ticketFineDetail = '/ticket-fine-detail';
  static const String ticketActivated = '/ticket-activated';
  static const String ticketAlreadyActivated = '/ticket-already-activated';

  static const String initial = staffLogin;
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case staffLogin:
        return MaterialPageRoute(
          builder: (_) => const StaffLoginScreen(),
          settings: settings,
        );
      case conductorHome:
        return MaterialPageRoute(
          builder: (_) => const ConductorHomeScreen(),
          settings: settings,
        );
      case carriagePassengers:
        final args = settings.arguments as CarriagePassengersArgs? ??
            const CarriagePassengersArgs(
              tripRunId: '',
              trainNumber: '',
              carriageNumber: 1,
            );
        return MaterialPageRoute(
          builder: (_) => CarriagePassengersScreen(args: args),
          settings: settings,
        );
      case cashierHome:
        return MaterialPageRoute(
          builder: (_) => const CashierHomeScreen(),
          settings: settings,
        );
      case scanTicket:
        final args =
            settings.arguments as ScanTicketArgs? ?? const ScanTicketArgs.cashier();
        return MaterialPageRoute(
          builder: (_) => ScanTicketScreen(args: args),
          settings: settings,
        );
      case ticketDetail:
        final args = _asDetailArgs(settings.arguments);
        return MaterialPageRoute(
          builder: (_) => TicketDetailScreen(args: args),
          settings: settings,
        );
      case ticketFineDetail:
        final args = _asDetailArgs(settings.arguments);
        return MaterialPageRoute(
          builder: (_) => TicketFineDetailScreen(args: args),
          settings: settings,
        );
      case ticketActivated:
        final raw = settings.arguments;
        final args = raw is TicketActivatedArgs
            ? raw
            : TicketActivatedArgs(
                result: raw is CashierActivationResult
                    ? raw
                    : CashierActivationResult(
                        ticket: raw is CashierTicketDetails
                            ? raw
                            : const CashierTicketDetails(ticketId: ''),
                      ),
              );
        return MaterialPageRoute(
          builder: (_) => TicketActivatedScreen(args: args),
          settings: settings,
        );
      case ticketAlreadyActivated:
        final raw = settings.arguments;
        final args = raw is TicketAlreadyActivatedArgs
            ? raw
            : TicketAlreadyActivatedArgs(
                ticket: raw is CashierTicketDetails
                    ? raw
                    : const CashierTicketDetails(ticketId: ''),
              );
        return MaterialPageRoute(
          builder: (_) => TicketAlreadyActivatedScreen(args: args),
          settings: settings,
        );
      default:
        return null;
    }
  }

  static TicketDetailArgs _asDetailArgs(Object? raw) {
    if (raw is TicketDetailArgs) return raw;
    if (raw is CashierTicketDetails) return TicketDetailArgs(ticket: raw);
    return const TicketDetailArgs(
      ticket: CashierTicketDetails(ticketId: ''),
    );
  }
}
