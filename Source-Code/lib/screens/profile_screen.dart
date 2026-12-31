import 'package:material_ui/material_ui.dart';

import '../services/profile_service.dart';
import '../widgets/glass_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.email, this.onBack});

  final String? email;
  final VoidCallback? onBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileSnapshot? _snapshot;
  Object? _loadError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final snapshot = await ProfileService().load(widget.email);
      if (mounted) setState(() => _snapshot = snapshot);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? _errorView()
              : ListView(
                  padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 112),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          key: const Key('profile-back'),
                          tooltip: 'Back',
                          onPressed:
                              widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Text(
                          'Profile',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _identityCard(),
                    const SizedBox(height: 18),
                    _sectionHeading('Your stats'),
                    const SizedBox(height: 10),
                    _statisticsGrid(),
                    const SizedBox(height: 18),
                    _sectionHeading('Achievements'),
                    const SizedBox(height: 10),
                    _achievementsGrid(),
                    const SizedBox(height: 18),
                    _sectionHeading(
                      'Favourites',
                      trailing: '${_snapshot!.favorites.length} saved',
                    ),
                    const SizedBox(height: 10),
                    _favoritesList(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 40),
            const SizedBox(height: 12),
            const Text(
              'Could not load your profile data.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('profile-retry'),
              onPressed: _loadProfile,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _identityCard() {
    final profile = _snapshot!.profile;
    final name = profile?.name ?? 'Attirra member';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final colors = Theme.of(context).colorScheme;
    final profileImage = profile?.profileImageBytes;

    return GlassContainer(
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: colors.primary.withValues(alpha: 0.12),
            backgroundImage: profileImage == null
                ? null
                : MemoryImage(profileImage),
            child: profileImage == null
                ? Text(
                    initials.isEmpty ? 'A' : initials,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  key: const Key('profile-name'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.email ?? 'Local profile details are unavailable.',
                  key: const Key('profile-email'),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your plans, saved inspiration, and milestones.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    );
  }

  Widget _statisticsGrid() {
    final statistics = _snapshot!.statistics;
    final values = <(IconData, String, String)>[
      (
        Icons.checklist_rounded,
        'Planning tasks',
        '${statistics.completedDashboardTasks} / 4',
      ),
      (
        Icons.flag_outlined,
        'Plan milestones',
        '${statistics.completedWeddingMilestones} / ${statistics.weddingMilestones}',
      ),
      (
        Icons.event_note_outlined,
        'Visits completed',
        '${statistics.completedVisits} / ${statistics.totalVisits}',
      ),
      (
        Icons.favorite_outline_rounded,
        'Favourites',
        '${_snapshot!.favorites.length}',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 660 ? 4 : 2;
        return GridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: columns == 4 ? 1.5 : 1.7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (icon, label, value) in values)
              _ProfileStat(
                key: Key(
                  'profile-stat-${label.toLowerCase().replaceAll(' ', '-')}',
                ),
                icon: icon,
                label: label,
                value: value,
              ),
          ],
        );
      },
    );
  }

  Widget _achievementsGrid() {
    final achievements = _snapshot!.achievements;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 660 ? 3 : 2;
        return GridView.builder(
          itemCount: achievements.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: columns == 3 ? 1.35 : 1.12,
          ),
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return _AchievementCard(
              key: Key(
                'profile-achievement-${achievement.title.toLowerCase().replaceAll(' ', '-')}',
              ),
              achievement: achievement,
            );
          },
        );
      },
    );
  }

  Widget _favoritesList() {
    final favorites = _snapshot!.favorites;
    if (favorites.isEmpty) {
      return const GlassContainer(
        child: Text(
          'Save a palette, visit, or culture bookmark to see it here.',
        ),
      );
    }

    return Column(
      children: [
        for (final category in [
          'Favorite visit',
          'Favorite palette',
          'Culture bookmark',
        ])
          if (favorites.any((favorite) => favorite.category == category)) ...[
            GlassContainer(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  for (final favorite in favorites.where(
                    (favorite) => favorite.category == category,
                  ))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(
                            _favoriteIcon(category),
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(favorite.title)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  IconData _favoriteIcon(String category) => switch (category) {
    'Favorite visit' => Icons.event_available_outlined,
    'Favorite palette' => Icons.palette_outlined,
    _ => Icons.bookmark_border_rounded,
  };
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassContainer(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const Spacer(),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({super.key, required this.achievement});

  final ProfileAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = achievement.isUnlocked
        ? colors.primary
        : colors.onSurfaceVariant;
    return GlassContainer(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_achievementIcon(achievement.icon), color: color, size: 22),
              const Spacer(),
              Icon(
                achievement.isUnlocked
                    ? Icons.check_circle_rounded
                    : Icons.lock_outline_rounded,
                color: color,
                size: 18,
              ),
            ],
          ),
          const Spacer(),
          Text(
            achievement.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            achievement.isUnlocked ? 'Unlocked' : achievement.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  IconData _achievementIcon(ProfileAchievementIcon icon) => switch (icon) {
    ProfileAchievementIcon.checklist => Icons.checklist_rounded,
    ProfileAchievementIcon.plan => Icons.event_available_outlined,
    ProfileAchievementIcon.style => Icons.auto_awesome_outlined,
    ProfileAchievementIcon.culture => Icons.explore_outlined,
    ProfileAchievementIcon.visit => Icons.event_note_outlined,
    _ => Icons.emoji_events_outlined,
  };
}
