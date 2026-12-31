import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/widgets/app_state_panel.dart';

void main() {
  testWidgets('status panel presents feedback and invokes its action', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppStatePanel(
            kind: AppStateKind.error,
            title: 'Could not load',
            message: 'Please try again.',
            actionLabel: 'Retry',
            onAction: () => retried = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load'), findsOneWidget);
    expect(find.text('Please try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
