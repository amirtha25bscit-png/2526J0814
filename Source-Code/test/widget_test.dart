import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login validates fields and opens app after valid input', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'planner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Wedding2026',
    );
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('Attirra'), findsOneWidget);
    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('Lookbook'), findsOneWidget);
    expect(find.text('Culture'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('attirra_remember_me'), isTrue);
    expect(
      preferences.getString('attirra_remembered_email'),
      'planner@example.com',
    );
  });

  testWidgets('Forgot password presents the local-demo limitation', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no email service'), findsOneWidget);
  });

  testWidgets('Remember me can be disabled', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('remember-me')));
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'planner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Wedding2026',
    );
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('attirra_remember_me'), isFalse);
    expect(preferences.getString('attirra_remembered_email'), isNull);
  });
}
