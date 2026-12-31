import 'package:material_ui/material_ui.dart';

import 'screens/activities_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/outfit_builder_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/visit_list_screen.dart';
import 'screens/wedding_planner_screen.dart';
import 'services/auth_session_service.dart';
import 'services/local_auth_service.dart';
import 'services/theme_settings_service.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_logo.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  bool _showSplash = true;
  bool _isSignedIn = false;
  String? _signedInEmail;
  ThemeMode _themeMode = ThemeMode.system;
  final _authService = LocalAuthService();
  final _sessionService = AuthSessionService();
  final _themeSettingsService = ThemeSettingsService();

  @override
  void initState() {
    super.initState();
    _finishSplash();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final themeMode = await _themeSettingsService.load();
    if (mounted) setState(() => _themeMode = themeMode);
  }

  Future<void> _saveThemeMode(ThemeMode themeMode) async {
    await _themeSettingsService.save(themeMode);
    if (mounted) setState(() => _themeMode = themeMode);
  }

  Future<void> _finishSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    final rememberedEmail = await _sessionService.restoreRememberedEmail(
      _authService,
    );
    if (mounted) {
      setState(() {
        _isSignedIn = rememberedEmail != null;
        _signedInEmail = rememberedEmail;
        _showSplash = false;
      });
    }
  }

  Future<void> _signIn(bool rememberMe, String email) async {
    await _sessionService.save(email, rememberMe: rememberMe);
    if (mounted) {
      setState(() {
        _signedInEmail = email;
        _isSignedIn = true;
      });
    }
  }

  Future<void> _signOut() async {
    await _sessionService.clear();
    if (mounted) {
      setState(() {
        _signedInEmail = null;
        _isSignedIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attirra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 700),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showSplash
            ? const AttirraSplash(key: ValueKey('splash'))
            : _isSignedIn
            ? AttirraAppShell(
                key: const ValueKey('app'),
                email: _signedInEmail,
                themeMode: _themeMode,
                onThemeChanged: _saveThemeMode,
                onLogout: _signOut,
              )
            : LoginScreen(key: const ValueKey('login'), onSignedIn: _signIn),
      ),
    );
  }
}

class AttirraSplash extends StatefulWidget {
  const AttirraSplash({super.key});

  @override
  State<AttirraSplash> createState() => _AttirraSplashState();
}

class _AttirraSplashState extends State<AttirraSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.82,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    Color(0xFF0B0E20),
                    Color(0xFF171238),
                    Color(0xFF0B1A32),
                  ]
                : const [
                    Color(0xFFF8FAFF),
                    Color(0xFFEFF2FF),
                    Color(0xFFEAF7FF),
                  ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x665B5FEF), Colors.transparent],
                  ),
                ),
              ),
            ),
            FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: const AttirraLogo(size: 92),
              ),
            ),
            Positioned(
              bottom: 32,
              child: SizedBox(
                width: 34,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AttirraAppShell extends StatefulWidget {
  const AttirraAppShell({
    super.key,
    required this.onLogout,
    this.email,
    this.themeMode = ThemeMode.system,
    this.onThemeChanged,
  });

  final Future<void> Function() onLogout;
  final String? email;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode)? onThemeChanged;

  @override
  State<AttirraAppShell> createState() => _AttirraAppShellState();
}

class _AttirraAppShellState extends State<AttirraAppShell> {
  final GlobalKey<DashboardScreenState> _dashboardKey =
      GlobalKey<DashboardScreenState>();
  final GlobalKey<HistoryScreenState> _lookbookKey =
      GlobalKey<HistoryScreenState>();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        key: _dashboardKey,
        onPlanner: () => setState(() => _selectedIndex = 3),
        onOutfitBuilder: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const OutfitBuilderScreen(),
            ),
          );
          await _dashboardKey.currentState?.refresh();
        },
        onLookbook: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HistoryScreen(key: _lookbookKey),
            ),
          );
          await _dashboardKey.currentState?.refresh();
        },
        onVisits: () => setState(() => _selectedIndex = 2),
        onCulture: () => setState(() => _selectedIndex = 1),
        onActivities: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ActivitiesScreen()),
          );
        },
        onProfile: () => setState(() => _selectedIndex = 4),
        onSettings: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SettingsScreen(
                email: widget.email,
                themeMode: widget.themeMode,
                onThemeChanged: widget.onThemeChanged,
                onLogout: widget.onLogout,
              ),
            ),
          );
        },
        onLogout: widget.onLogout,
      ),
      const GuideScreen(),
      const VisitListScreen(),
      const WeddingPlannerScreen(),
      ProfileScreen(
        email: widget.email,
        onBack: () => setState(() => _selectedIndex = 0),
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface
                .withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4F46E5).withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBar(
              key: const Key('main-navigation'),
              height: 70,
              elevation: 0,
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xFF5B5FEF).withValues(alpha: 0.16),
              selectedIndex: _selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
                if (index == 0) {
                  _dashboardKey.currentState?.refresh();
                }
              },
              destinations: const [
                NavigationDestination(
                  key: ValueKey('navigation-home'),
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  key: ValueKey('navigation-explore'),
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  key: ValueKey('navigation-visit'),
                  icon: Icon(Icons.event_note_outlined),
                  selectedIcon: Icon(Icons.event_note_rounded),
                  label: 'Visit',
                ),
                NavigationDestination(
                  key: ValueKey('navigation-planner'),
                  icon: Icon(Icons.checkroom_outlined),
                  selectedIcon: Icon(Icons.checkroom_rounded),
                  label: 'Planner',
                ),
                NavigationDestination(
                  key: ValueKey('navigation-profile'),
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
