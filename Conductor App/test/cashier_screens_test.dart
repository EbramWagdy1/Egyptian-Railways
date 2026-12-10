import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/cashier_models.dart';
import 'package:flutter_application_1/routes/app_routes.dart';
import 'package:flutter_application_1/screens/ticket_activated_screen.dart';
import 'package:flutter_application_1/screens/ticket_already_activated_screen.dart';
import 'package:flutter_application_1/screens/ticket_detail_screen.dart';
import 'package:flutter_application_1/screens/ticket_fine_detail_screen.dart';

void main() {
  group('CashierTicketDetails parsing', () {
    test('parses flat and nested JSON payloads flexibly', () {
      final ticket = CashierTicketDetails.fromJson({
        'data': {
          'ticketId': 't-100',
          'bookingReference': 'ENR-482913',
          'status': 'PendingActivation',
          'trip': {
            'trainNumber': '976',
            'originStationName': 'أسيوط',
            'destinationStationName': 'القاهرة',
            'departureTime': '2026-06-09T07:05:00',
            'arrivalTime': '2026-06-09T13:05:00',
            'travelDate': '2026-06-09',
          },
          'carriageNumber': 4,
          'seatNumber': '1',
          'passenger': {
            'fullName': 'محمد أحمد علي',
            'nationalId': '29901011231412',
            'nationalityType': 'Egyptian',
          },
        },
      });

      expect(ticket.ticketId, 't-100');
      expect(ticket.bookingReference, 'ENR-482913');
      expect(ticket.localizedStatusLabel, 'بانتظار التفعيل');
      expect(ticket.routeLabel, 'أسيوط ← القاهرة');
      expect(ticket.trainNumber, '976');
      expect(ticket.carriageAndSeatLabel, '4 · 1');
      expect(ticket.passengerName, 'محمد أحمد علي');
      expect(ticket.formattedDocument, 'تنتهي بـ 1412');
      expect(ticket.localizedPassengerType, 'مصري');
    });

    test('parses fine due and previous activation fields', () {
      final fineTicket = CashierTicketDetails.fromJson({
        'ticketId': 't-200',
        'fineAmount': 50,
        'fineReason': 'فرق درجة أو تأخير',
      });
      expect(fineTicket.hasFine, isTrue);
      expect(fineTicket.formattedFineAmount, '50 جنيه');

      final prevTicket = CashierTicketDetails.fromJson({
        'ticketId': 't-300',
        'activatedAt': '2026-12-09T08:41:00',
        'activatedStation': 'أسيوط',
        'activatedWindow': '1',
      });
      expect(prevTicket.activatedStation, 'أسيوط');
      expect(prevTicket.activatedWindow, '1');
    });
  });

  group('Cashier Screens 42-45 UI', () {
    const sampleTicket = CashierTicketDetails(
      ticketId: 't-1',
      bookingReference: 'ENR-482913',
      status: 'Pending',
      origin: 'أسيوط',
      destination: 'القاهرة',
      departureTime: '07:05',
      arrivalTime: '13:05',
      travelDate: '2026-06-09',
      trainNumber: '976',
      carriageNumber: '4',
      seatNumber: '1',
      passengerName: 'محمد أحمد علي',
      passengerDocument: '1412',
      passengerType: 'Egyptian',
    );

    testWidgets('Screen 42 renders normal ticket detail and buttons',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const TicketDetailScreen(
            args: TicketDetailArgs(ticket: sampleTicket),
          ),
        ),
      );

      expect(find.text('بيانات التذكرة'), findsOneWidget);
      expect(find.text('ENR-482913'), findsOneWidget);
      expect(find.text('بانتظار التفعيل'), findsOneWidget);
      expect(find.text('أسيوط ← القاهرة'), findsOneWidget);
      expect(find.text('محمد أحمد علي'), findsOneWidget);
      expect(find.text('تنتهي بـ 1412'), findsOneWidget);
      expect(find.text('مصري'), findsOneWidget);
      expect(
        find.text('اطلب بطاقة الراكب وراجع الاسم قبل التفعيل'),
        findsOneWidget,
      );
      expect(find.text('تفعيل التذكرة'), findsOneWidget);
      expect(find.text('مسح تذكرة تالية'), findsOneWidget);
    });

    testWidgets('Screen 43 renders fine due alert and collect-fine button',
        (tester) async {
      const fineTicket = CashierTicketDetails(
        ticketId: 't-2',
        bookingReference: 'ENR-482913',
        origin: 'أسيوط',
        destination: 'القاهرة',
        departureTime: '07:05',
        arrivalTime: '13:05',
        trainNumber: '976',
        carriageNumber: '4',
        seatNumber: '1',
        passengerName: 'محمد أحمد علي',
        passengerDocument: '1412',
        passengerType: 'Egyptian',
        fineAmount: 50,
        fineReason: 'تذكرة بدون حجز مسبق للدرجة',
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const TicketFineDetailScreen(
            args: TicketDetailArgs(ticket: fineTicket),
          ),
        ),
      );

      expect(find.text('غرامة مستحقة على الراكب'), findsOneWidget);
      expect(find.text('50 جنيه'), findsOneWidget);
      expect(find.text('تحصيل الغرامة وتفعيل التذكرة'), findsOneWidget);
      expect(find.text('مسح تذكرة تالية'), findsOneWidget);
    });

    testWidgets('Screen 44 renders activated confirmation and actions',
        (tester) async {
      const activatedTicket = CashierTicketDetails(
        ticketId: 't-3',
        bookingReference: 'ENR-482913',
        origin: 'أسيوط',
        destination: 'القاهرة',
        trainNumber: '976',
        carriageNumber: '4',
        seatNumber: '1',
        passengerName: 'محمد أحمد علي',
        activatedAt: '09:12',
        activatedWindow: '2',
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const TicketActivatedScreen(
            args: TicketActivatedArgs(
              result: CashierActivationResult(ticket: activatedTicket),
            ),
          ),
        ),
      );

      expect(find.text('تم تفعيل التذكرة'), findsOneWidget);
      expect(find.text('الراكب يقدر يركب قطار 976 دلوقتي'), findsOneWidget);
      expect(find.text('09:12 · شباك 2'), findsOneWidget);
      expect(find.text('مسح تذكرة تالية'), findsOneWidget);
      expect(find.text('الرجوع للرئيسية'), findsOneWidget);
    });

    testWidgets('Screen 45 renders already activated details and warning',
        (tester) async {
      const alreadyTicket = CashierTicketDetails(
        ticketId: 't-4',
        bookingReference: 'ENR-482913',
        origin: 'أسيوط',
        destination: 'القاهرة',
        trainNumber: '976',
        carriageNumber: '4',
        seatNumber: '1',
        passengerName: 'محمد أحمد علي',
        activatedAt: '08:41',
        activatedWindow: '1',
        activatedStation: 'أسيوط',
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const TicketAlreadyActivatedScreen(
            args: TicketAlreadyActivatedArgs(ticket: alreadyTicket),
          ),
        ),
      );

      expect(find.text('التذكرة مفعّلة قبل كده'), findsOneWidget);
      expect(
        find.text('اتفعلت 08:41 · شباك 1 · محطة أسيوط'),
        findsOneWidget,
      );
      expect(
        find.text('لو الراكب بيقول إنها ماتفعّلتش، حوّله للمشرف.'),
        findsOneWidget,
      );
      expect(find.text('مسح تذكرة تالية'), findsOneWidget);
      expect(find.text('الرجوع للرئيسية'), findsOneWidget);
    });
  });
}
