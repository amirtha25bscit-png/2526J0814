import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_progress_service.dart';
import 'local_auth_service.dart';
import 'outfit_builder_service.dart';
import 'visit_service.dart';

class ProfileFavorite {
  const ProfileFavorite({required this.category, required this.title});

  final String category;
  final String title;
}

enum ProfileAchievementIcon { checklist, plan, style, culture, visit, champion }

class ProfileAchievement {
  const ProfileAchievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
  });

  final String title;
  final String description;
  final ProfileAchievementIcon icon;
  final bool isUnlocked;
}

class ProfileSnapshot {
  const ProfileSnapshot({
    required this.profile,
    required this.statistics,
    required this.favorites,
    required this.achievements,
  });

  final LocalUserProfile? profile;
  final DashboardProgressSnapshot statistics;
  final List<ProfileFavorite> favorites;
  final List<ProfileAchievement> achievements;
}

class ProfileService {
  static const _cultureBookmarksKey = 'attirra_culture_bookmarks';

  Future<ProfileSnapshot> load(String? email) async {
    final profile = email == null
        ? null
        : await LocalAuthService().loadProfile(email);
    final statistics = await DashboardProgressService().load();
    final visits = await VisitService().load();
    final favoritePalettes = await OutfitBuilderService()
        .loadFavoritePaletteIds();
    final preferences = await SharedPreferences.getInstance();
    final cultureBookmarks =
        (preferences.getStringList(_cultureBookmarksKey) ?? const []).toSet();

    final favorites = <ProfileFavorite>[
      for (final visit in visits.where((visit) => visit.isFavorite))
        ProfileFavorite(category: 'Favorite visit', title: visit.place),
      for (final palette in favoritePalettes)
        ProfileFavorite(
          category: 'Favorite palette',
          title: _readableId(palette),
        ),
      for (final bookmark in cultureBookmarks)
        ProfileFavorite(
          category: 'Culture bookmark',
          title: _readableId(bookmark),
        ),
    ];
    favorites.sort((left, right) {
      final categoryOrder = left.category.compareTo(right.category);
      return categoryOrder == 0
          ? left.title.compareTo(right.title)
          : categoryOrder;
    });
    final achievements = [
      ProfileAchievement(
        title: 'First steps',
        description: 'Complete a planning checklist task.',
        icon: ProfileAchievementIcon.checklist,
        isUnlocked: statistics.completedDashboardTasks > 0,
      ),
      ProfileAchievement(
        title: 'Plan in motion',
        description: 'Save your wedding plan.',
        icon: ProfileAchievementIcon.plan,
        isUnlocked: statistics.hasWeddingPlan,
      ),
      ProfileAchievement(
        title: 'Style curator',
        description: 'Save a complete outfit look.',
        icon: ProfileAchievementIcon.style,
        isUnlocked: statistics.hasSavedOutfit,
      ),
      ProfileAchievement(
        title: 'Culture collector',
        description: 'Bookmark three cultural traditions.',
        icon: ProfileAchievementIcon.culture,
        isUnlocked: statistics.bookmarkedTraditions >= 3,
      ),
      ProfileAchievement(
        title: 'Appointment explorer',
        description: 'Complete a wedding visit.',
        icon: ProfileAchievementIcon.visit,
        isUnlocked: statistics.completedVisits > 0,
      ),
      ProfileAchievement(
        title: 'Planning champion',
        description: 'Complete all four dashboard checklist tasks.',
        icon: ProfileAchievementIcon.champion,
        isUnlocked: statistics.completedDashboardTasks == 4,
      ),
    ];

    return ProfileSnapshot(
      profile: profile,
      statistics: statistics,
      favorites: favorites,
      achievements: achievements,
    );
  }

  String _readableId(String id) => id
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}
