import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/services/local_auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Local auth stores a profile and checks its password hash', () async {
    final service = LocalAuthService();
    expect(
      await service.createAccount(
        name: 'Asha Rao',
        email: 'asha@example.com',
        password: 'Wedding2026',
        profileImage: 'encoded-photo',
      ),
      AccountCreationResult.created,
    );
    expect(
      await service.createAccount(
        name: 'Asha Rao',
        email: 'ASHA@example.com',
        password: 'Wedding2026',
      ),
      AccountCreationResult.alreadyExists,
    );
    expect(
      await service.authenticate(
        email: 'asha@example.com',
        password: 'Wedding2026',
      ),
      isTrue,
    );
    expect(
      await service.authenticate(
        email: 'asha@example.com',
        password: 'Incorrect2026',
      ),
      isFalse,
    );
    final stored = (await SharedPreferences.getInstance()).getString(
      'attirra_local_accounts',
    )!;
    expect(stored, contains('encoded-photo'));
    expect(stored, isNot(contains('Wedding2026')));
  });

  testWidgets('Signup validates inputs and opens app after account creation', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('open-signup')));
    await tester.tap(find.byKey(const Key('open-signup')));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('create-account')));
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter your name (at least 2 characters).'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('signup-name')), 'Asha Rao');
    await tester.enterText(
      find.byKey(const Key('signup-email')),
      'planner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('signup-password')),
      'Wedding2026',
    );
    await tester.enterText(
      find.byKey(const Key('signup-confirm-password')),
      'Wedding2025',
    );
    await tester.ensureVisible(find.byKey(const Key('create-account')));
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('signup-confirm-password')),
      'Wedding2026',
    );
    await tester.ensureVisible(find.byKey(const Key('create-account')));
    await tester.tap(find.byKey(const Key('create-account')));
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
    final authService = LocalAuthService();
    expect(
      await authService.authenticate(
        email: 'planner@example.com',
        password: 'Wedding2026',
      ),
      isTrue,
    );
    expect(
      await authService.authenticate(
        email: 'planner@example.com',
        password: 'WrongPass1',
      ),
      isFalse,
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
    await LocalAuthService().createAccount(
      name: 'Planner',
      email: 'planner@example.com',
      password: 'Wedding2026',
    );
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'planner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Wedding2026',
    );
    await tester.tap(find.byKey(const Key('remember-me')));
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('attirra_remember_me'), isFalse);
    expect(preferences.getString('attirra_remembered_email'), isNull);
  });

  testWidgets(
    'Remembered session restores and logout clears only the session',
    (tester) async {
      final authService = LocalAuthService();
      await authService.createAccount(
        name: 'Planner',
        email: 'planner@example.com',
        password: 'Wedding2026',
      );
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('attirra_remember_me', true);
      await preferences.setString(
        'attirra_remembered_email',
        'planner@example.com',
      );

      await tester.pumpWidget(const RainWaterApp());
      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text('Planner'), findsOneWidget);
      expect(find.byKey(const Key('login-email')), findsNothing);

      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logout-menu-item')));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-logout')));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(preferences.getBool('attirra_remember_me'), isFalse);
      expect(preferences.getString('attirra_remembered_email'), isNull);
      expect(await authService.hasAccount('planner@example.com'), isTrue);
    },
  );

  testWidgets('Home progress saves and feature cards open their screens', (
    tester,
  ) async {
    await LocalAuthService().createAccount(
      name: 'Planner',
      email: 'planner@example.com',
      password: 'Wedding2026',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('attirra_remember_me', true);
    await preferences.setString(
      'attirra_remembered_email',
      'planner@example.com',
    );

    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Your planning progress'), findsOneWidget);
    expect(find.text('0 of 4'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('dashboard-progress-0')));
    await tester.tap(find.byKey(const Key('dashboard-progress-0')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);
    expect(preferences.getStringList('attirra_dashboard_progress'), ['0']);

    await tester.ensureVisible(find.byKey(const Key('feature-planner')));
    await tester.tap(find.byKey(const Key('feature-planner')));
    await tester.pumpAndSettle();
    expect(find.text('Wardrobe planner'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('feature-lookbook')));
    await tester.tap(find.byKey(const Key('feature-lookbook')));
    await tester.pumpAndSettle();
    expect(find.text('Lookbook'), findsNWidgets(2));

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('feature-culture')));
    await tester.tap(find.byKey(const Key('feature-culture')));
    await tester.pumpAndSettle();
    expect(find.text('Explore culture'), findsOneWidget);
  });

  testWidgets('Culture explore searches, filters, and saves bookmarks', (
    tester,
  ) async {
    await LocalAuthService().createAccount(
      name: 'Planner',
      email: 'planner@example.com',
      password: 'Wedding2026',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('attirra_remember_me', true);
    await preferences.setString(
      'attirra_remembered_email',
      'planner@example.com',
    );

    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Culture'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('culture-search')), 'uchikake');
    await tester.pumpAndSettle();
    expect(find.text('Uchikake'), findsOneWidget);
    expect(find.text('Hanbok'), findsNothing);

    await tester.enterText(find.byKey(const Key('culture-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('culture-filter-east-asia')));
    await tester.pumpAndSettle();
    expect(find.text('Uchikake'), findsOneWidget);
    expect(find.text('Hanbok'), findsOneWidget);
    expect(find.text('Kente cloth'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const Key('bookmark-japan-uchikake')),
    );
    await tester.tap(find.byKey(const Key('bookmark-japan-uchikake')));
    await tester.pumpAndSettle();
    expect(preferences.getStringList('attirra_culture_bookmarks'), [
      'japan-uchikake',
    ]);

    await tester.ensureVisible(find.byKey(const Key('saved-only-filter')));
    await tester.tap(find.byKey(const Key('saved-only-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Uchikake'), findsOneWidget);
    expect(find.text('Hanbok'), findsNothing);
  });
}
