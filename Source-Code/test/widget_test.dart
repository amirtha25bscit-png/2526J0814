import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/outfit_look.dart';
import 'package:rainwater_calculator/models/wedding_visit.dart';
import 'package:rainwater_calculator/models/wedding_plan.dart';
import 'package:rainwater_calculator/services/local_auth_service.dart';
import 'package:rainwater_calculator/services/outfit_builder_service.dart';
import 'package:rainwater_calculator/services/wedding_plan_service.dart';
import 'package:rainwater_calculator/services/visit_service.dart';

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
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Visit'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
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

    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('feature-planner')));
    await tester.tap(find.byKey(const Key('feature-planner')));
    await tester.pumpAndSettle();
    expect(find.text('Wedding planner'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('feature-lookbook')));
    await tester.tap(find.byKey(const Key('feature-lookbook')));
    await tester.pumpAndSettle();
    expect(find.text('Lookbook'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lookbook-back')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore culture'), findsOneWidget);

    await tester.tap(find.text('Visit'));
    await tester.pumpAndSettle();
    expect(find.text('Visit list'), findsOneWidget);

    await tester.tap(find.text('Planner'));
    await tester.pumpAndSettle();
    expect(find.text('Wedding planner'), findsOneWidget);

    await tester.tap(find.byKey(const Key('navigation-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Your stats'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feature-planner')), findsOneWidget);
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
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('culture-search')), 'uchikake');
    await tester.pumpAndSettle();
    expect(find.text('Uchikake'), findsOneWidget);
    expect(find.text('Hanbok'), findsNothing);

    await tester.enterText(find.byKey(const Key('culture-search')), '');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('culture-search')), 'brocade');
    await tester.pumpAndSettle();
    expect(find.text('Lehenga choli'), findsOneWidget);
    expect(find.text('Uchikake'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('culture-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('culture-filter-east-asia')));
    await tester.pumpAndSettle();
    expect(find.text('Uchikake'), findsOneWidget);
    expect(find.text('Hanbok'), findsOneWidget);
    expect(find.text('Kente cloth'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const Key('culture-entry-japan-uchikake')),
    );
    await tester.tap(find.byKey(const Key('culture-entry-japan-uchikake')));
    await tester.pumpAndSettle();
    expect(find.text('Textiles & craft'), findsOneWidget);
    expect(find.text('Colour direction'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(find.text('Etiquette'), findsOneWidget);
    expect(
      find.textContaining('Silk and richly woven brocade'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('close-culture-details')));
    await tester.pumpAndSettle();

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

  test('Visit service persists and updates visit details', () async {
    final service = VisitService();
    final visit = WeddingVisit(
      id: 'visit-1',
      place: 'Heritage Atelier',
      date: DateTime(2027, 3, 12),
      notes: 'Ask about custom fitting',
      isFavorite: true,
      status: VisitStatus.planned,
      location: 'Old Town, Studio 4',
      importance: VisitImportance.high,
      checklist: const [
        VisitChecklistItem(
          id: 'bring-reference',
          label: 'Bring reference photos',
          isDone: false,
        ),
      ],
    );

    await service.save(visit);
    final loaded = await service.load();
    expect(loaded, hasLength(1));
    expect(loaded.single.place, 'Heritage Atelier');
    expect(loaded.single.date, DateTime(2027, 3, 12));
    expect(loaded.single.notes, 'Ask about custom fitting');
    expect(loaded.single.isFavorite, isTrue);
    expect(loaded.single.status, VisitStatus.planned);
    expect(loaded.single.location, 'Old Town, Studio 4');
    expect(loaded.single.importance, VisitImportance.high);
    expect(loaded.single.checklist.single.label, 'Bring reference photos');

    await service.save(visit.copyWith(status: VisitStatus.visited));
    expect((await service.load()).single.status, VisitStatus.visited);
    await service.delete(visit.id);
    expect(await service.load(), isEmpty);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('attirra_wedding_visits', [
      jsonEncode({
        'id': 'legacy',
        'place': 'Old saved place',
        'date': DateTime(2027, 4, 1).toIso8601String(),
        'notes': '',
        'isFavorite': false,
        'status': 'planned',
      }),
    ]);
    final legacy = (await service.load()).single;
    expect(legacy.location, isEmpty);
    expect(legacy.importance, VisitImportance.normal);
    expect(legacy.checklist, isEmpty);
  });

  testWidgets('Visit list creates and updates a saved visit', (tester) async {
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
    await tester.tap(find.text('Visit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-visit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-visit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a place.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('visit-place')),
      'Heritage Atelier',
    );
    await tester.enterText(
      find.byKey(const Key('visit-notes')),
      'Ask about a custom fitting',
    );
    await tester.enterText(
      find.byKey(const Key('visit-location')),
      'Old Town, Studio 4',
    );
    await tester.enterText(
      find.byKey(const Key('visit-checklist-input')),
      'Bring reference photos\nAsk about fabric',
    );
    await tester.ensureVisible(
      find.byKey(const Key('visit-editor-importance')),
    );
    await tester.tap(find.byKey(const Key('visit-editor-importance')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-visit')));
    await tester.tap(find.byKey(const Key('save-visit')));
    await tester.pumpAndSettle();
    expect(find.text('Heritage Atelier'), findsOneWidget);
    expect(find.text('Ask about a custom fitting'), findsOneWidget);
    expect(find.text('Old Town, Studio 4'), findsOneWidget);
    expect(find.text('Bring reference photos'), findsOneWidget);

    final visits = await VisitService().load();
    expect(visits, hasLength(1));
    final visit = visits.single;
    expect(visit.importance, VisitImportance.high);
    expect(visit.checklist, hasLength(2));
    await tester.tap(find.byKey(Key('favorite-visit-${visit.id}')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(
        Key('visit-checklist-${visit.id}-${visit.checklist.first.id}'),
      ),
    );
    await tester.tap(
      find.byKey(
        Key('visit-checklist-${visit.id}-${visit.checklist.first.id}'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(Key('visit-status-${visit.id}')));
    await tester.tap(find.byKey(Key('visit-status-${visit.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visited').last);
    await tester.pumpAndSettle();

    final updated = (await VisitService().load()).single;
    expect(updated.isFavorite, isTrue);
    expect(updated.status, VisitStatus.visited);
    expect(updated.checklist.first.isDone, isTrue);
    expect(preferences.getStringList('attirra_wedding_visits'), isNotEmpty);
  });

  test(
    'Wedding plan service persists date, attire, colour, and budget',
    () async {
      final service = WeddingPlanService();
      final plan = WeddingPlan(
        weddingDate: DateTime(2027, 11, 6),
        culture: 'South Asian',
        role: 'Bride',
        attire: 'Sari',
        palette: 'Emerald & gold',
        budget: 125000,
        events: const ['Wedding ceremony', 'Reception'],
        milestones: [
          WeddingMilestone(
            title: 'Choose ceremony outfit',
            dueDate: DateTime(2027, 8, 1),
            priority: WeddingMilestonePriority.high,
            isCompleted: true,
          ),
        ],
      );

      await service.save(plan);
      final loaded = await service.load();
      expect(loaded?.weddingDate, DateTime(2027, 11, 6));
      expect(loaded?.attire, 'Sari');
      expect(loaded?.palette, 'Emerald & gold');
      expect(loaded?.budget, 125000);
      expect(loaded?.events, ['Wedding ceremony', 'Reception']);
      expect(loaded?.milestones.single.title, 'Choose ceremony outfit');
      expect(loaded?.milestones.single.priority, WeddingMilestonePriority.high);
      expect(loaded?.milestones.single.isCompleted, isTrue);
    },
  );

  test('Older wedding plans load without milestones', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'attirra_wedding_plan',
      jsonEncode({
        'weddingDate': DateTime(2027, 11, 6).toIso8601String(),
        'culture': 'South Asian',
        'role': 'Bride',
        'attire': 'Sari',
        'palette': 'Emerald & gold',
        'budget': 125000,
        'events': ['Wedding ceremony'],
      }),
    );

    final loaded = await WeddingPlanService().load();
    expect(loaded?.milestones, isEmpty);
  });

  test('Outfit builder service persists all outfit components', () async {
    final service = OutfitBuilderService();
    const look = OutfitLook(
      attire: 'Sari',
      jewellery: 'Pearl jewellery',
      footwear: 'Comfortable flats',
      accessories: 'Dupatta / stole',
      paletteId: 'sage-champagne',
    );

    await service.save(look);
    final loaded = await service.load();

    expect(loaded?.attire, 'Sari');
    expect(loaded?.jewellery, 'Pearl jewellery');
    expect(loaded?.footwear, 'Comfortable flats');
    expect(loaded?.accessories, 'Dupatta / stole');
    expect(loaded?.paletteId, 'sage-champagne');
    await service.saveFavoritePaletteIds({'ruby-gold', 'midnight-pearl'});
    expect(await service.loadFavoritePaletteIds(), {
      'ruby-gold',
      'midnight-pearl',
    });
  });

  testWidgets('Wedding planner validates and saves the planning details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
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
    await tester.tap(find.text('Planner'));
    await tester.pumpAndSettle();
    expect(find.text('Wedding planner'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('plan-budget')), '0');
    await tester.tap(find.byKey(const Key('save-wedding-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a budget greater than zero.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('plan-budget')), '125000');
    await tester.tap(find.byKey(const Key('save-wedding-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a wedding date.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('wedding-date')));
    await tester.tap(find.byKey(const Key('wedding-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('plan-attire')));
    await tester.tap(find.byKey(const Key('plan-attire')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sari').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('plan-colour')));
    await tester.tap(find.byKey(const Key('plan-colour')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emerald & gold').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-plan-milestone')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('milestone-title')),
      'Choose ceremony outfit',
    );
    await tester.tap(find.byKey(const Key('milestone-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-plan-milestone')));
    await tester.pumpAndSettle();
    expect(find.text('Choose ceremony outfit'), findsOneWidget);
    expect(find.text('0 of 1 tasks complete'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-plan-milestone-0')));
    await tester.pumpAndSettle();
    expect(find.text('Edit milestone'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('milestone-title')),
      'Confirm ceremony outfit',
    );
    await tester.tap(find.byKey(const Key('milestone-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-plan-milestone')));
    await tester.pumpAndSettle();
    expect(find.text('Confirm ceremony outfit'), findsOneWidget);
    expect(find.textContaining('Low priority'), findsOneWidget);

    await tester.tap(find.byKey(const Key('milestone-completion-0')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 tasks complete'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('save-wedding-plan')));
    await tester.pumpAndSettle();

    final saved = await WeddingPlanService().load();
    expect(saved, isNotNull);
    expect(saved!.attire, 'Sari');
    expect(saved.palette, 'Emerald & gold');
    expect(saved.budget, 125000);
    expect(saved.events, contains('Wedding ceremony'));
    expect(saved.milestones.single.title, 'Confirm ceremony outfit');
    expect(saved.milestones.single.priority, WeddingMilestonePriority.low);
    expect(saved.milestones.single.dueDate, saved.weddingDate);
    expect(saved.milestones.single.isCompleted, isTrue);
  });

  testWidgets('Outfit builder composes and saves a complete look', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await LocalAuthService().createAccount(
      name: 'Planner',
      email: 'outfit@example.com',
      password: 'Wedding2026',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('attirra_remember_me', true);
    await preferences.setString(
      'attirra_remembered_email',
      'outfit@example.com',
    );

    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('feature-outfit-builder')));
    await tester.tap(find.byKey(const Key('feature-outfit-builder')));
    await tester.pumpAndSettle();
    expect(find.text('Outfit builder'), findsOneWidget);

    await tester.tap(find.byKey(const Key('outfit-attire')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sari').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outfit-jewellery')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pearl jewellery').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outfit-footwear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comfortable flats').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outfit-accessories')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dupatta / stole').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('favorite-palette-ruby-gold')),
    );
    await tester.tap(find.byKey(const Key('favorite-palette-ruby-gold')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('palette-filter-favourites')),
    );
    await tester.tap(find.byKey(const Key('palette-filter-favourites')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recommendation-ruby-gold')), findsOneWidget);
    expect(
      find.byKey(const Key('recommendation-emerald-antique-gold')),
      findsNothing,
    );
    await tester.ensureVisible(find.byKey(const Key('palette-filter-modern')));
    await tester.tap(find.byKey(const Key('palette-filter-modern')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('palette-card-blue-violet-silver')),
    );
    await tester.tap(find.byKey(const Key('palette-card-blue-violet-silver')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-outfit')));
    await tester.tap(find.byKey(const Key('save-outfit')));
    await tester.pumpAndSettle();

    final saved = await OutfitBuilderService().load();
    expect(saved, isNotNull);
    expect(saved!.attire, 'Sari');
    expect(saved.jewellery, 'Pearl jewellery');
    expect(saved.footwear, 'Comfortable flats');
    expect(saved.accessories, 'Dupatta / stole');
    expect(saved.paletteId, 'blue-violet-silver');
    expect(
      await OutfitBuilderService().loadFavoritePaletteIds(),
      contains('ruby-gold'),
    );
  });
}
