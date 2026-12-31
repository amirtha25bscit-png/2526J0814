import 'package:shared_preferences/shared_preferences.dart';

import '../models/wedding_visit.dart';
import 'outfit_builder_service.dart';
import 'visit_service.dart';
import 'wedding_plan_service.dart';

class DashboardProgressSnapshot {
  const DashboardProgressSnapshot({
    required this.completedDashboardTasks,
    required this.hasWeddingPlan,
    required this.completedWeddingMilestones,
    required this.weddingMilestones,
    required this.hasSavedOutfit,
    required this.completedVisits,
    required this.totalVisits,
    required this.completedVisitChecklistItems,
    required this.totalVisitChecklistItems,
    required this.favoritePalettes,
    required this.bookmarkedTraditions,
  });

  final int completedDashboardTasks;
  final bool hasWeddingPlan;
  final int completedWeddingMilestones;
  final int weddingMilestones;
  final bool hasSavedOutfit;
  final int completedVisits;
  final int totalVisits;
  final int completedVisitChecklistItems;
  final int totalVisitChecklistItems;
  final int favoritePalettes;
  final int bookmarkedTraditions;
}

class DashboardProgressService {
  static const _cultureBookmarksKey = 'attirra_culture_bookmarks';
  static const _dashboardProgressKey = 'attirra_dashboard_progress';
  static const _dashboardTaskCount = 4;

  Future<DashboardProgressSnapshot> load() async {
    final plan = await WeddingPlanService().load();
    final outfit = await OutfitBuilderService().load();
    final visits = await VisitService().load();
    final favoritePalettes = await OutfitBuilderService()
        .loadFavoritePaletteIds();
    final preferences = await SharedPreferences.getInstance();
    final visitChecklistItems = visits
        .expand((visit) => visit.checklist)
        .toList();
    final completedDashboardTasks =
        (preferences.getStringList(_dashboardProgressKey) ?? const [])
            .map(int.tryParse)
            .where(
              (index) =>
                  index != null && index >= 0 && index < _dashboardTaskCount,
            )
            .toSet()
            .length;

    return DashboardProgressSnapshot(
      completedDashboardTasks: completedDashboardTasks,
      hasWeddingPlan: plan != null,
      completedWeddingMilestones:
          plan?.milestones.where((milestone) => milestone.isCompleted).length ??
          0,
      weddingMilestones: plan?.milestones.length ?? 0,
      hasSavedOutfit: outfit != null,
      completedVisits: visits
          .where((visit) => visit.status == VisitStatus.visited)
          .length,
      totalVisits: visits.length,
      completedVisitChecklistItems: visitChecklistItems
          .where((item) => item.isDone)
          .length,
      totalVisitChecklistItems: visitChecklistItems.length,
      favoritePalettes: favoritePalettes.length,
      bookmarkedTraditions:
          (preferences.getStringList(_cultureBookmarksKey) ?? const [])
              .toSet()
              .length,
    );
  }
}
