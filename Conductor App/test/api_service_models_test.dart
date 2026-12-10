import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/api_service.dart';

void main() {
  group('CarriageCounts', () {
    test('calculates total, checked, invalid, unchecked, and progress', () {
      final counts = CarriageCounts.fromPassengers([
        {'status': 'valid'},
        {'status': 'checked'},
        {'status': 'invalid'},
        {'status': 'pending'},
      ]);

      expect(counts.total, 4);
      expect(counts.checked, 2);
      expect(counts.valid, 2);
      expect(counts.invalid, 1);
      expect(counts.unchecked, 1);
      expect(counts.progress, closeTo(0.5, 0.0001));
      expect(counts.percent, 50);
    });
  });

  group('ConductorRun.fromJson', () {
    test('parses trip run details and sorts carriage numbers', () {
      final run = ConductorRun.fromJson({
        'tripRunId': 'run-77',
        'trainNumber': '976',
        'originStationName': 'أسيوط',
        'destinationStationName': 'القاهرة',
        'departureTime': '07:05',
        'arrivalTime': '13:05',
        'className': 'VIP',
        'travelDate': '2026-06-09',
        'carriageNumber': 5,
        'carriages': [5, 2, 4],
        'totalPassengers': 120,
        'validCount': 60,
        'invalidCount': 5,
      });

      expect(run.tripRunId, 'run-77');
      expect(run.trainNumber, '976');
      expect(run.origin, 'أسيوط');
      expect(run.destination, 'القاهرة');
      expect(run.carriageNumber, 5);
      expect(run.carriages, [2, 4, 5]);
      expect(run.counts.total, 120);
      expect(run.counts.valid, 60);
      expect(run.counts.invalid, 5);
      expect(run.counts.unchecked, 55);
    });
  });

  group('ScanResult and BookingTicket', () {
    test('parses valid and invalid scan envelopes', () {
      final validScan = ScanResult.fromEnvelope({
        'isSuccess': true,
        'data': {
          'isValid': true,
          'message': 'تذكرة صالحة',
          'passengerName': 'أحمد محمود',
          'seatNumber': '14',
        },
      });
      expect(validScan.isValid, isTrue);
      expect(validScan.message, 'تذكرة صالحة');
      expect(validScan.passengerName, 'أحمد محمود');
      expect(validScan.seat, '14');

      final invalidScan = ScanResult.fromEnvelope({
        'isSuccess': true,
        'data': {
          'status': 'invalid',
          'message': 'التذكرة غير صالحة لرحلة اليوم',
        },
      });
      expect(invalidScan.isValid, isFalse);
      expect(invalidScan.message, 'التذكرة غير صالحة لرحلة اليوم');
    });

    test('parses booking ticket item', () {
      final ticket = BookingTicket.fromJson({
        'ticketId': 'tk-9',
        'fullName': 'سارة علي',
        'seatNumber': '22',
      });
      expect(ticket.ticketId, 'tk-9');
      expect(ticket.passengerName, 'سارة علي');
      expect(ticket.seat, '22');
    });

    test('parses real backend ConductorDashboardDto payload', () {
      final run = ConductorRun.fromJson({
        'tripRunId': '8c3919a9-bbba-4cb6-a32b-d617518ce3ff',
        'trainNumber': '916',
        'route': 'Alexandria - Cairo',
        'carriageNumbers': [1, 2, 3, 4, 5],
        'departure': '2026-12-09T16:00:00+00:00',
        'checked': 4,
        'total': 10,
        'notChecked': 5,
        'inactive': 1,
      });

      expect(run.tripRunId, '8c3919a9-bbba-4cb6-a32b-d617518ce3ff');
      expect(run.trainNumber, '916');
      expect(run.origin, 'Alexandria');
      expect(run.destination, 'Cairo');
      expect(run.carriageNumber, 1);
      expect(run.carriages, [1, 2, 3, 4, 5]);
      expect(run.departureTime, '2026-12-09T16:00:00+00:00');
      expect(run.counts.total, 10);
      expect(run.counts.valid, 4);
      expect(run.counts.invalid, 1);
      expect(run.counts.unchecked, 5);
    });

    test('counts checked, notChecked, and inactive statuses correctly', () {
      final counts = CarriageCounts.fromPassengers([
        {'status': 'Checked'},
        {'status': 'notChecked'},
        {'status': 'Inactive'},
      ]);

      expect(counts.total, 3);
      expect(counts.valid, 1);
      expect(counts.invalid, 1);
      expect(counts.unchecked, 1);
    });

    test('parses ConductorPassenger.fromJson', () {
      final p = ConductorPassenger.fromJson({
        'ticketId': 't-1',
        'bookingReference': 'ENR-AE4E7F8B3E',
        'seatNumber': 3,
        'passengerName': 'eslam',
        'status': 'NotChecked',
        'checkedAt': null,
      });

      expect(p.ticketId, 't-1');
      expect(p.bookingReference, 'ENR-AE4E7F8B3E');
      expect(p.seatNumber, 3);
      expect(p.passengerName, 'eslam');
      expect(p.isChecked, isFalse);
      expect(p.isInactive, isFalse);
    });

    test('parses real backend ConductorScanDto envelope', () {
      final scan = ScanResult.fromEnvelope({
        'isSuccess': true,
        'message': 'Ticket scanned successfully.',
        'data': {
          'result': 'Valid',
          'alreadyChecked': true,
          'fineAmount': 50.0,
          'warnings': ['تم فحصها من قبل'],
          'ticket': {
            'ticketId': 'tk-10',
            'bookingReference': 'ENR-1234',
            'passengerName': 'محمد علي',
            'carriageNumber': 2,
            'seatNumber': 7,
            'status': 'Checked',
          },
        },
      });

      expect(scan.isValid, isTrue);
      expect(scan.alreadyChecked, isTrue);
      expect(scan.fineAmount, 50.0);
      expect(scan.warnings, ['تم فحصها من قبل']);
      expect(scan.message, 'تم فحصها من قبل');
      expect(scan.passengerName, 'محمد علي');
      expect(scan.carriageNumber, '2');
      expect(scan.seat, '7');
      expect(scan.ticketId, 'tk-10');
      expect(scan.bookingReference, 'ENR-1234');
    });

    test('localizes PascalCase backend ApiErrorResponse codes', () {
      final msg = ApiService.localizeConductorError({
        'IsSuccess': false,
        'Message': 'The trip run is not assigned to this conductor.',
        'Data': {'code': 'TripRunNotAssigned', 'details': null},
        'Errors': [],
      }, statusCode: 403);

      expect(msg, 'الرحلة دي مش مسندة ليك ككمسري');

      final noTripMsg = ApiService.localizeConductorError({
        'IsSuccess': false,
        'Message': 'No assigned train run is available for this conductor today.',
        'Data': {'code': 'NoActiveTrip', 'details': null},
        'Errors': [],
      }, statusCode: 404);

      expect(noTripMsg, 'مفيش رحلة مسندة ليك النهاردة حالياً');
    });
  });
}