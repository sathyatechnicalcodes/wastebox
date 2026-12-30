import 'package:material_ui/material_ui.dart';

import 'models/waste_bin.dart';
import 'screens/bins_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/login_screen.dart';
import 'screens/report_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'services/wastebox_service.dart';
import 'theme/app_theme.dart';

enum _AppStage { splash, login, signUp, home }

class WasteBoxApp extends StatefulWidget {
  const WasteBoxApp({super.key});

  @override
  State<WasteBoxApp> createState() => _WasteBoxAppState();
}

class _WasteBoxAppState extends State<WasteBoxApp> {
  final _service = WasteBoxService();

  _AppStage _stage = _AppStage.splash;
  int _selectedIndex = 0;
  String? _userName;
  String? _userEmail;
  List<WasteBin> _bins = WasteBoxService.seedBins();
  List<PickupRequest> _pickups = WasteBoxService.seedPickups();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final results = await Future.wait([
      _service.loadBins(),
      _service.loadPickups(),
    ]);
    if (!mounted) return;
    setState(() {
      _bins = results[0] as List<WasteBin>;
      _pickups = results[1] as List<PickupRequest>;
    });
  }

  Future<void> _markBinEmpty(String id) async {
    setState(() {
      _bins = _bins
          .map(
            (bin) => bin.id == id
                ? bin.copyWith(fillLevel: 0, lastUpdated: DateTime.now())
                : bin,
          )
          .toList();
    });
    await _service.saveBins(_bins);
  }

  Future<void> _addReport(WasteBin bin, PickupRequest? pickup) async {
    setState(() {
      _bins = [bin, ..._bins];
      if (pickup != null) {
        _pickups = [pickup, ..._pickups];
      }
      _selectedIndex = 1;
    });
    await _service.saveBins(_bins);
    if (pickup != null) {
      await _service.savePickups(_pickups);
    }
  }

  Widget _buildMainShell() {
    final destinations = <Widget>[
      DashboardScreen(
        bins: _bins,
        pickups: _pickups,
        userName: _userName,
        userEmail: _userEmail,
        onReportTap: () => setState(() => _selectedIndex = 2),
        onViewBinsTap: () => setState(() => _selectedIndex = 1),
      ),
      BinsScreen(bins: _bins, onMarkEmpty: _markBinEmpty),
      ReportScreen(onSubmit: _addReport),
      const GuideScreen(),
    ];

    return Scaffold(
      key: const ValueKey('main-shell'),
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.delete_outline),
            selectedIcon: Icon(Icons.delete),
            label: 'Bins',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Guide',
          ),
        ],
      ),
    );
  }

  Widget _buildStage() {
    switch (_stage) {
      case _AppStage.splash:
        return SplashScreen(
          key: const ValueKey('splash-screen'),
          onGetStarted: () => setState(() => _stage = _AppStage.login),
        );
      case _AppStage.login:
        return LoginScreen(
          key: const ValueKey('login-screen'),
          onAuthenticated: (email) => setState(() {
            _userEmail = email;
            _stage = _AppStage.home;
          }),
          onSignUpTap: () => setState(() => _stage = _AppStage.signUp),
        );
      case _AppStage.signUp:
        return SignUpScreen(
          key: const ValueKey('signup-screen'),
          onSignedUp: (name, email) => setState(() {
            _userName = name;
            _userEmail = email;
            _stage = _AppStage.home;
          }),
          onBackToLogin: () => setState(() => _stage = _AppStage.login),
        );
      case _AppStage.home:
        return _buildMainShell();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WasteBox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _buildStage(),
      ),
    );
  }
}
