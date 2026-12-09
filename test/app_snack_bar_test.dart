import 'package:egyptianrailways/core/widgets/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestApp(void Function(BuildContext) onPressed) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => onPressed(context),
            child: const Text('Trigger'),
          ),
        ),
      ),
    );
  }

  testWidgets('renders warning snackbar with icon and dismisses on close tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        (context) => AppSnackBar.warning(context, 'من فضلك اختر تاريخ الرحلة أولاً'),
      ),
    );

    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    expect(find.text('من فضلك اختر تاريخ الرحلة أولاً'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('من فضلك اختر تاريخ الرحلة أولاً'), findsNothing);
  });

  testWidgets('renders success, error, and info icons', (tester) async {
    await tester.pumpWidget(
      buildTestApp((context) => AppSnackBar.success(context, 'تم بنجاح')),
    );
    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp((context) => AppSnackBar.error(context, 'حدث خطأ')),
    );
    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp((context) => AppSnackBar.info(context, 'معلومة')),
    );
    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
  });
}
