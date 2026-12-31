import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'services/local_auth_service.dart';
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
  final _authService = LocalAuthService();

  @override
  void initState() {
    super.initState();
    _finishSplash();
  }

  Future<void> _finishSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    final preferences = await SharedPreferences.getInstance();
    final rememberedEmail = preferences.getString('attirra_remembered_email');
    final remembered =
        (preferences.getBool('attirra_remember_me') ?? false) &&
        rememberedEmail != null &&
        await _authService.hasAccount(rememberedEmail);
    if (mounted) {
      setState(() {
        _isSignedIn = remembered;
        _showSplash = false;
      });
      if (!remembered) {
        await preferences.setBool('attirra_remember_me', false);
      }
    }
  }

  Future<void> _signIn(bool rememberMe, String email) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('attirra_remember_me', rememberMe);
    if (rememberMe) {
      await preferences.setString('attirra_remembered_email', email);
    } else {
      await preferences.remove('attirra_remembered_email');
    }
    if (mounted) setState(() => _isSignedIn = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attirra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 700),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showSplash
            ? const AttirraSplash(key: ValueKey('splash'))
            : _isSignedIn
            ? const AttirraAppShell(key: ValueKey('app'))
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
  const AttirraAppShell({super.key});

  @override
  State<AttirraAppShell> createState() => _AttirraAppShellState();
}

class _AttirraAppShellState extends State<AttirraAppShell> {
  final GlobalKey<HistoryScreenState> _lookbookKey =
      GlobalKey<HistoryScreenState>();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onPlan: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      HistoryScreen(key: _lookbookKey),
      const GuideScreen(),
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
              height: 70,
              elevation: 0,
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xFF5B5FEF).withValues(alpha: 0.16),
              selectedIndex: _selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
                if (index == 2) {
                  _lookbookKey.currentState?.refresh();
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checkroom_outlined),
                  selectedIcon: Icon(Icons.checkroom_rounded),
                  label: 'Planner',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border_rounded),
                  selectedIcon: Icon(Icons.favorite_rounded),
                  label: 'Lookbook',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Culture',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
