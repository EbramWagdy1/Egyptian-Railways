import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/screens/staff_login_screen.dart';

void main() {
  group('StaffLoginScreen tests', () {
    testWidgets('renders title, fields, and login button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StaffLoginScreen(),
        ),
      );

      expect(find.text('دخول الموظفين'), findsOneWidget);
      expect(find.text('كود الموظف'), findsOneWidget);
      expect(find.text('الرقم السري'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('shows validation snackbar when code or password is empty',
            (tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: StaffLoginScreen(),
            ),
          );

          await tester.tap(find.text('تسجيل الدخول'));
          await tester.pump();

          expect(
            find.text('من فضلك اكتب كود الموظف والرقم السري'),
            findsOneWidget,
          );
        });

    testWidgets('enters credentials and shows loading indicator on submit',
            (tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: StaffLoginScreen(),
            ),
          );

          final fields = find.byType(TextField);
          await tester.enterText(fields.at(0), 'EMP-20418');
          await tester.enterText(fields.at(1), '123456');

          await tester.tap(find.text('تسجيل الدخول'));
          await tester.pump();

          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          await tester.pump(const Duration(seconds: 16));
        });
  });
}