import 'package:material_ui/material_ui.dart';

import '../services/dashboard_progress_service.dart';
import '../services/theme_settings_service.dart';
import '../widgets/glass_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.email,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onLogout,
  });

  final String? email;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode)? onThemeChanged;
  final Future<void> Function() onLogout;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode _themeMode = widget.themeMode;
  DashboardProgressSnapshot? _statistics;
  Object? _loadError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final statistics = await DashboardProgressService().load();
      if (mounted) setState(() => _statistics = statistics);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changeTheme(ThemeMode themeMode) async {
    try {
      final onThemeChanged = widget.onThemeChanged;
      if (onThemeChanged == null) {
        await ThemeSettingsService().save(themeMode);
      } else {
        await onThemeChanged(themeMode);
      }
      if (mounted) setState(() => _themeMode = themeMode);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save theme preference: $error')),
        );
      }
    }
  }

  Future<void> _confirmSignOut() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'This clears the remembered session on this device. Your profile and saved plans will remain on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('settings-confirm-logout'),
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
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 36),
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('settings-back'),
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _sectionTitle('Appearance'),
              const SizedBox(height: 8),
              GlassContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Choose how Attirra looks on this device.'),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        key: const Key('settings-theme-selector'),
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.settings_suggest_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {_themeMode},
                        onSelectionChanged: (selection) =>
                            _changeTheme(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle('Language'),
              const SizedBox(height: 8),
              GlassContainer(
                child: Row(
                  children: [
                    Icon(
                      Icons.translate_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'English',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          SizedBox(height: 4),
                          Text('Only language currently available.'),
                        ],
                      ),
                    ),
                    const Icon(Icons.check_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle('Privacy'),
              const SizedBox(height: 8),
              GlassContainer(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Your profile, plans, visits, favourites, and preferences are stored locally on this device. This demo does not send this information to a server.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle('Your data'),
              const SizedBox(height: 8),
              _dataSummary(),
              const SizedBox(height: 16),
              _sectionTitle('Account'),
              const SizedBox(height: 8),
              GlassContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.email ?? 'Local account'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('settings-sign-out'),
                        onPressed: _confirmSignOut,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Sign out'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800),
  );

  Widget _dataSummary() {
    if (_loading) {
      return const GlassContainer(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final statistics = _statistics;
    if (_loadError != null || statistics == null) {
      return GlassContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Could not load your saved-data summary.'),
            TextButton.icon(
              key: const Key('settings-retry-data'),
              onPressed: _loadStatistics,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return GlassContainer(
      child: Column(
        children: [
          _DataSummaryRow(
            label: 'Wedding plan',
            value: statistics.hasWeddingPlan ? 'Saved' : 'Not started',
          ),
          _DataSummaryRow(
            label: 'Outfit look',
            value: statistics.hasSavedOutfit ? 'Saved' : 'Not started',
          ),
          _DataSummaryRow(label: 'Visits', value: '${statistics.totalVisits}'),
          _DataSummaryRow(
            label: 'Favorite palettes',
            value: '${statistics.favoritePalettes}',
          ),
          _DataSummaryRow(
            label: 'Culture bookmarks',
            value: '${statistics.bookmarkedTraditions}',
          ),
          _DataSummaryRow(
            label: 'Completed planning tasks',
            value: '${statistics.completedDashboardTasks} / 4',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _DataSummaryRow extends StatelessWidget {
  const _DataSummaryRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 11),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
