import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/outfit_look.dart';
import 'package:rainwater_calculator/models/wedding_plan.dart';
import 'package:rainwater_calculator/models/wedding_visit.dart';
import 'package:rainwater_calculator/services/local_auth_service.dart';
import 'package:rainwater_calculator/services/outfit_builder_service.dart';
import 'package:rainwater_calculator/services/visit_service.dart';
import 'package:rainwater_calculator/services/wedding_plan_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('profile menu opens saved favorites, stats, and achievements', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const email = 'maya@example.com';
    await LocalAuthService().createAccount(
      name: 'Maya Rao',
      email: email,
      password: 'Wedding2026',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('attirra_dashboard_progress', ['0']);
    await preferences.setStringList('attirra_culture_bookmarks', [
      'sari',
      'hanbok',
      'kente-cloth',
    ]);
    await WeddingPlanService().save(
      WeddingPlan(
        weddingDate: DateTime(2027, 5, 1),
        culture: 'South Asian',
        role: 'Guest',
        attire: 'Sari',
        palette: 'Royal blue',
        budget: 1000,
        events: const ['Ceremony'],
        milestones: [
          WeddingMilestone(
            title: 'Book venue',
            dueDate: DateTime(2027, 1, 1),
            priority: WeddingMilestonePriority.high,
            isCompleted: true,
          ),
        ],
      ),
    );
    await OutfitBuilderService().save(
      const OutfitLook(
        attire: 'Sari',
        jewellery: 'Gold',
        footwear: 'Flats',
        accessories: 'Clutch',
      ),
    );
    await OutfitBuilderService().saveFavoritePaletteIds({'ruby-gold'});
    await VisitService().save(
      WeddingVisit(
        id: 'atelier',
        place: 'Silk Atelier',
        date: DateTime(2027, 2, 1),
        notes: '',
        isFavorite: true,
        status: VisitStatus.visited,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AttirraAppShell(email: email, onLogout: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-menu-item')));
    await tester.pumpAndSettle();

    expect(find.text('Maya Rao'), findsOneWidget);
    expect(find.text(email), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget);
    expect(find.text('5 saved'), findsOneWidget);
    expect(find.text('Silk Atelier'), findsOneWidget);
    expect(find.text('Ruby Gold'), findsOneWidget);
    expect(find.text('Hanbok'), findsOneWidget);
    expect(find.text('First steps'), findsOneWidget);
    expect(find.text('Culture collector'), findsOneWidget);
    expect(find.text('Unlocked'), findsNWidgets(5));
    expect(
      find.byKey(const Key('profile-achievement-planning-champion')),
      findsOneWidget,
    );
  });
}
