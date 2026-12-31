import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/dashboard_progress_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/glass_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onPlanner,
    required this.onOutfitBuilder,
    required this.onLookbook,
    required this.onVisits,
    required this.onCulture,
    required this.onActivities,
    required this.onProfile,
    required this.onSettings,
    required this.onLogout,
  });

  final VoidCallback onPlanner;
  final VoidCallback onOutfitBuilder;
  final VoidCallback onLookbook;
  final VoidCallback onVisits;
  final VoidCallback onCulture;
  final VoidCallback onActivities;
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final Future<void> Function() onLogout;

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  static const _progressKey = 'attirra_dashboard_progress';
  static const _milestones = [
    'Choose your celebration direction',
    'Plan looks for your events',
    'Save inspiration to your lookbook',
    'Explore cultural traditions',
  ];

  Set<String> _completed = {};
  DashboardProgressSnapshot? _statistics;
  Object? _statisticsError;
  bool _statisticsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> refresh() => _loadProgress();

  Future<void> _loadProgress() async {
    setState(() {
      _statisticsLoading = true;
      _statisticsError = null;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getStringList(_progressKey) ?? [];
      final statistics = await DashboardProgressService().load();
      if (mounted) {
        setState(() {
          _completed = saved.toSet();
          _statistics = statistics;
          _statisticsLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _statisticsError = error;
          _statisticsLoading = false;
        });
      }
    }
  }

  Future<void> _toggleMilestone(int index, bool value) async {
    final key = index.toString();
    final previous = _completed;
    final updated = Set<String>.from(_completed);
    if (value) {
      updated.add(key);
    } else {
      updated.remove(key);
    }

    setState(() => _completed = updated);
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(
      _progressKey,
      updated.toList(),
    );
    if (!saved && mounted) {
      setState(() => _completed = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your progress.')),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'This clears the remembered session on this device. Your local profile and plans will remain saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-logout'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (shouldLogout == true) await widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    final completedCount = _completed.length.clamp(0, _milestones.length);
    final progress = completedCount / _milestones.length;

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attirra',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your wedding wardrobe',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  key: const Key('account-menu'),
                  tooltip: 'Account actions',
                  icon: const AttirraLogo(size: 44, compact: true),
                  onSelected: (action) {
                    if (action == 'logout') _confirmSignOut();
                    if (action == 'profile') widget.onProfile();
                    if (action == 'settings') widget.onSettings();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      key: Key('settings-menu-item'),
                      value: 'settings',
                      child: Row(
                        children: [
                          Icon(Icons.settings_outlined),
                          SizedBox(width: 10),
                          Text('Settings'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      key: Key('profile-menu-item'),
                      value: 'profile',
                      child: Row(
                        children: [
                          Icon(Icons.person_outline_rounded),
                          SizedBox(width: 10),
                          Text('Profile'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      key: Key('logout-menu-item'),
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout_rounded),
                          SizedBox(width: 10),
                          Text('Sign out'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            GlassContainer(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'YOUR CELEBRATION, CURATED',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Every ritual.\nA look that feels like you.',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800, height: 1.08),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bring your cultural traditions, event plans, and outfit ideas together.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.onPlanner,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: const Text('Continue planning'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassContainer(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your planning progress',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '$completedCount of ${_milestones.length}',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'A personal checklist, saved on this device.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      key: const Key('planning-progress'),
                      value: progress,
                      minHeight: 8,
                      backgroundColor: colors.primary.withValues(alpha: 0.10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).round()}% complete',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var index = 0; index < _milestones.length; index++)
                    CheckboxListTile(
                      key: Key('dashboard-progress-$index'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _completed.contains(index.toString()),
                      title: Text(_milestones[index]),
                      onChanged: (value) =>
                          _toggleMilestone(index, value ?? false),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _completionStatistics(),
            const SizedBox(height: 20),
            Text(
              'Your Attirra toolkit',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Jump back into any part of your plan.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 660
                    ? 3
                    : constraints.maxWidth >= 440
                    ? 2
                    : 1;
                final features = [
                  _FeatureShortcut(
                    key: const Key('feature-planner'),
                    icon: Icons.checkroom_outlined,
                    title: 'Wardrobe planner',
                    subtitle: 'Build looks by event',
                    onTap: widget.onPlanner,
                  ),
                  _FeatureShortcut(
                    key: const Key('feature-outfit-builder'),
                    icon: Icons.auto_awesome_outlined,
                    title: 'Outfit builder',
                    subtitle: 'Pair your full look',
                    onTap: widget.onOutfitBuilder,
                  ),
                  _FeatureShortcut(
                    key: const Key('feature-lookbook'),
                    icon: Icons.favorite_border_rounded,
                    title: 'Lookbook',
                    subtitle: 'Save outfit inspiration',
                    onTap: widget.onLookbook,
                  ),
                  _FeatureShortcut(
                    key: const Key('feature-culture'),
                    icon: Icons.explore_outlined,
                    title: 'Culture guide',
                    subtitle: 'Explore traditions',
                    onTap: widget.onCulture,
                  ),
                  _FeatureShortcut(
                    key: const Key('feature-visits'),
                    icon: Icons.event_note_outlined,
                    title: 'Visit list',
                    subtitle: 'Track appointments',
                    onTap: widget.onVisits,
                  ),
                  _FeatureShortcut(
                    key: const Key('feature-activities'),
                    icon: Icons.sports_esports_outlined,
                    title: 'Wedding activities',
                    subtitle: 'Play quick learning games',
                    onTap: widget.onActivities,
                  ),
                ];
                if (columns == 1) {
                  return Column(
                    children: [
                      for (var index = 0; index < features.length; index++) ...[
                        features[index],
                        if (index != features.length - 1)
                          const SizedBox(height: 10),
                      ],
                    ],
                  );
                }
                return GridView.count(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: columns == 3 ? 1.65 : 2.45,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: features,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _completionStatistics() {
    final statistics = _statistics;
    if (_statisticsLoading) {
      return const GlassContainer(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_statisticsError != null || statistics == null) {
      return GlassContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Could not load completion statistics.'),
            const SizedBox(height: 8),
            TextButton.icon(
              key: const Key('refresh-dashboard-statistics'),
              onPressed: refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final milestoneValue = statistics.weddingMilestones == 0
        ? 'No tasks'
        : '${statistics.completedWeddingMilestones} / ${statistics.weddingMilestones} done';
    final stats = <(IconData, String, String)>[
      (
        Icons.event_available_outlined,
        'Wedding plan',
        statistics.hasWeddingPlan ? 'Saved' : 'Not started',
      ),
      (Icons.flag_outlined, 'Plan milestones', milestoneValue),
      (
        Icons.auto_awesome_outlined,
        'Outfit look',
        statistics.hasSavedOutfit ? 'Saved' : 'Not started',
      ),
      (
        Icons.event_note_outlined,
        'Visits completed',
        '${statistics.completedVisits} / ${statistics.totalVisits}',
      ),
      (
        Icons.checklist_rounded,
        'Visit checklist',
        '${statistics.completedVisitChecklistItems} / ${statistics.totalVisitChecklistItems}',
      ),
      (
        Icons.palette_outlined,
        'Favorite palettes',
        '${statistics.favoritePalettes} saved',
      ),
      (
        Icons.bookmark_border_rounded,
        'Culture bookmarks',
        '${statistics.bookmarkedTraditions} saved',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Completion statistics',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 660 ? 3 : 2;
            return GridView.count(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: columns == 3 ? 1.55 : 1.45,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (icon, label, value) in stats)
                  _ProgressStatCard(
                    key: Key(
                      'dashboard-stat-${label.toLowerCase().replaceAll(' ', '-')}',
                    ),
                    icon: icon,
                    label: label,
                    value: value,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProgressStatCard extends StatelessWidget {
  const _ProgressStatCard({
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
    final primary = Theme.of(context).colorScheme.primary;
    return GlassContainer(
      radius: 18,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: primary),
          const Spacer(),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _FeatureShortcut extends StatelessWidget {
  const _FeatureShortcut({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: GlassContainer(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: primary, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: primary, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
