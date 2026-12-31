import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/outfit_look.dart';
import 'package:rainwater_calculator/models/wedding_plan.dart';
import 'package:rainwater_calculator/models/wedding_visit.dart';
import 'package:rainwater_calculator/screens/dashboard_screen.dart';
import 'package:rainwater_calculator/services/dashboard_progress_service.dart';
import 'package:rainwater_calculator/services/outfit_builder_service.dart';
import 'package:rainwater_calculator/services/visit_service.dart';
import 'package:rainwater_calculator/services/wedding_plan_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads completion counts across saved planning features', () async {
    await WeddingPlanService().save(
      WeddingPlan(
        weddingDate: DateTime(2027, 5, 1),
        culture: 'South Asian',
        role: 'Guest',
        attire: 'Sari',
        palette: 'Blue',
        budget: 1000,
        events: const ['Ceremony'],
        milestones: [
          WeddingMilestone(
            title: 'Book venue',
            dueDate: DateTime(2027, 1, 1),
            priority: WeddingMilestonePriority.high,
            isCompleted: true,
          ),
          WeddingMilestone(
            title: 'Choose attire',
            dueDate: DateTime(2027, 2, 1),
            priority: WeddingMilestonePriority.medium,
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
    await OutfitBuilderService().saveFavoritePaletteIds({'ruby-gold', 'blue'});
    await VisitService().save(
      WeddingVisit(
        id: 'visited',
        place: 'Atelier',
        date: DateTime(2027, 2, 1),
        notes: '',
        isFavorite: false,
        status: VisitStatus.visited,
        checklist: const [
          VisitChecklistItem(id: '1', label: 'Review samples', isDone: true),
        ],
      ),
    );
    await VisitService().save(
      WeddingVisit(
        id: 'planned',
        place: 'Tailor',
        date: DateTime(2027, 2, 2),
        notes: '',
        isFavorite: false,
        status: VisitStatus.planned,
        checklist: const [
          VisitChecklistItem(id: '2', label: 'Bring fabric', isDone: false),
        ],
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('attirra_culture_bookmarks', [
      'sari',
      'hanbok',
      'kente',
    ]);

    final statistics = await DashboardProgressService().load();

    expect(statistics.hasWeddingPlan, isTrue);
    expect(statistics.completedWeddingMilestones, 1);
    expect(statistics.weddingMilestones, 2);
    expect(statistics.hasSavedOutfit, isTrue);
    expect(statistics.completedVisits, 1);
    expect(statistics.totalVisits, 2);
    expect(statistics.completedVisitChecklistItems, 1);
    expect(statistics.totalVisitChecklistItems, 2);
    expect(statistics.favoritePalettes, 2);
    expect(statistics.bookmarkedTraditions, 3);
  });

  testWidgets('dashboard displays the completion statistics', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await WeddingPlanService().save(
      WeddingPlan(
        weddingDate: DateTime(2027, 5, 1),
        culture: 'South Asian',
        role: 'Guest',
        attire: 'Sari',
        palette: 'Blue',
        budget: 1000,
        events: const [],
        milestones: [
          WeddingMilestone(
            title: 'Book venue',
            dueDate: DateTime(2027, 1, 1),
            priority: WeddingMilestonePriority.high,
            isCompleted: true,
          ),
          WeddingMilestone(
            title: 'Choose attire',
            dueDate: DateTime(2027, 2, 1),
            priority: WeddingMilestonePriority.medium,
          ),
        ],
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('attirra_culture_bookmarks', [
      'sari',
      'hanbok',
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardScreen(
            onPlanner: () {},
            onOutfitBuilder: () {},
            onLookbook: () {},
            onVisits: () {},
            onCulture: () {},
            onActivities: () {},
            onProfile: () {},
            onSettings: () {},
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Completion statistics'), findsOneWidget);
    expect(
      find.byKey(const Key('dashboard-stat-wedding-plan')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('dashboard-stat-culture-bookmarks')),
      findsOneWidget,
    );
    expect(find.text('1 / 2 done'), findsOneWidget);
    expect(find.text('2 saved'), findsOneWidget);
  });
}
