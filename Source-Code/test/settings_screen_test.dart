import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/services/theme_settings_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('settings updates theme and confirms sign out', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ThemeMode? selectedTheme;
    var signedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        home: AttirraAppShell(
          email: 'planner@example.com',
          themeMode: ThemeMode.system,
          onThemeChanged: (themeMode) async {
            selectedTheme = themeMode;
            await ThemeSettingsService().save(themeMode);
          },
          onLogout: () async {
            signedOut = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-menu-item')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(
      find.textContaining('stored locally on this device'),
      findsOneWidget,
    );
    expect(find.text('Completed planning tasks'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(selectedTheme, ThemeMode.dark);
    expect(await ThemeSettingsService().load(), ThemeMode.dark);

    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(signedOut, isFalse);

    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-confirm-logout')));
    await tester.pumpAndSettle();
    expect(signedOut, isTrue);
  });
}
