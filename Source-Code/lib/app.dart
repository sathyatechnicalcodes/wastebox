import 'package:material_ui/material_ui.dart';

import 'data/waste_items.dart';
import 'models/quiz_result.dart';
import 'models/waste_bin.dart';
import 'screens/bins_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/daily_tips_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/report_screen.dart';
import 'screens/search_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'services/wastebox_api_client.dart';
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
  final _api = WasteBoxApiClient();

  _AppStage _stage = _AppStage.splash;
  int _selectedIndex = 0;
  String? _userId;
  String? _userName;
  String? _userEmail;
  String _databaseLabel = 'Offline cache';
  List<WasteBin> _bins = WasteBoxService.seedBins();
  List<PickupRequest> _pickups = WasteBoxService.seedPickups();
  List<WasteItemInfo> _wasteItems = kWasteItemsCatalog;
  List<QuizResult> _quizResults = [];
  Set<String> _completedTipIds = {};
  Set<String> _exploredCategories = {};
  bool _guideViewed = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final results = await Future.wait([
      _service.loadBins(),
      _service.loadPickups(),
      _service.loadQuizResults(),
      _service.loadCompletedTipIds(),
      _service.loadExploredCategories(),
      _service.loadGuideViewed(),
      _service.loadUserSession(),
    ]);
    if (!mounted) return;

    final session = results[6] as Map<String, String>?;
    setState(() {
      _bins = results[0] as List<WasteBin>;
      _pickups = results[1] as List<PickupRequest>;
      _quizResults = results[2] as List<QuizResult>;
      _completedTipIds = results[3] as Set<String>;
      _exploredCategories = results[4] as Set<String>;
      _guideViewed = results[5] as bool;
      if (session != null) {
        _userId = session['userId'];
        _userName =
            session['name']!.isEmpty ? _userName : session['name'];
        _userEmail = session['email'];
        final token = session['token'] ?? '';
        if (token.isNotEmpty) _api.setAuthToken(token);
      }
    });

    await _syncFromBackend();
  }

  Future<void> _syncFromBackend() async {
    final dbType = await _api.checkHealth();
    if (dbType == null) {
      if (mounted) {
        setState(() => _databaseLabel = 'Offline cache');
      }
      return;
    }

    final remote = await Future.wait([
      _api.fetchBins(),
      _api.fetchPickups(),
      _api.fetchWasteItems(),
      _api.fetchQuizResults(userId: _userId),
    ]);
    if (!mounted) return;

    final remoteBins = remote[0] as List<WasteBin>?;
    final remotePickups = remote[1] as List<PickupRequest>?;
    final remoteItems = remote[2] as List<WasteItemInfo>?;
    final remoteQuizResults = remote[3] as List<QuizResult>?;

    setState(() {
      _databaseLabel = 'Live DB • ${dbType.toUpperCase()}';
      if (remoteBins != null) _bins = remoteBins;
      if (remotePickups != null) _pickups = remotePickups;
      if (remoteItems != null && remoteItems.isNotEmpty) {
        _wasteItems = remoteItems;
      }
      if (remoteQuizResults != null && remoteQuizResults.isNotEmpty) {
        _quizResults = remoteQuizResults;
      }
    });

    if (remoteBins != null) await _service.saveBins(remoteBins);
    if (remotePickups != null) await _service.savePickups(remotePickups);
    if (remoteQuizResults != null && remoteQuizResults.isNotEmpty) {
      await _service.saveQuizResults(remoteQuizResults);
    }
  }

  Future<String?> _handleLogin(String email, String password) async {
    try {
      final auth = await _api.login(email: email, password: password);
      if (auth == null) {
        return 'Unable to sign in. Please try again.';
      }
      await _service.saveUserSession(
        userId: auth.userId,
        name: auth.name,
        email: auth.email,
        token: auth.token,
      );
      if (!mounted) return null;
      setState(() {
        _userId = auth.userId;
        _userName = auth.name.isEmpty ? null : auth.name;
        _userEmail = auth.email;
        _stage = _AppStage.home;
      });
      await _syncFromBackend();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      // Backend unreachable or unsupported on Web without `http` package: demo login fallback
      await _service.saveUserSession(userId: '', name: '', email: email);
      if (!mounted) return null;
      setState(() {
        _userEmail = email;
        _stage = _AppStage.home;
      });
      return null;
    }
  }

  Future<String?> _handleRegister(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      final auth = await _api.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (auth == null) {
        return 'Unable to create account. Please try again.';
      }
      await _service.saveUserSession(
        userId: auth.userId,
        name: auth.name,
        email: auth.email,
        token: auth.token,
      );
      if (!mounted) return null;
      setState(() {
        _userId = auth.userId;
        _userName = auth.name;
        _userEmail = auth.email;
        _stage = _AppStage.home;
      });
      await _syncFromBackend();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      // Offline / browser fallback
      await _service.saveUserSession(userId: '', name: name, email: email);
      if (!mounted) return null;
      setState(() {
        _userName = name;
        _userEmail = email;
        _stage = _AppStage.home;
      });
      return null;
    }
  }

  Future<void> _recordQuizResult(int score, int total) async {
    final entry = QuizResult(
      score: score,
      total: total,
      completedAt: DateTime.now(),
    );
    setState(() {
      _quizResults = [entry, ..._quizResults];
    });
    await _service.saveQuizResults(_quizResults);
  }

  Future<void> _submitQuizAnswers(List<Map<String, String>> answers) async {
    await _api.submitQuizAnswers(answers: answers, userId: _userId);
  }

  Future<void> _toggleTip(String tipId) async {
    setState(() {
      final next = Set<String>.from(_completedTipIds);
      if (next.contains(tipId)) {
        next.remove(tipId);
      } else {
        next.add(tipId);
      }
      _completedTipIds = next;
    });
    await _service.saveCompletedTipIds(_completedTipIds);
  }

  Future<void> _resetTips() async {
    setState(() => _completedTipIds = <String>{});
    await _service.saveCompletedTipIds(_completedTipIds);
  }

  Future<void> _markCategoryExplored(String categoryName) async {
    if (_exploredCategories.contains(categoryName)) return;
    setState(() {
      _exploredCategories = {..._exploredCategories, categoryName};
    });
    await _service.saveExploredCategories(_exploredCategories);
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
    await _api.markBinEmpty(id);
  }

  Future<void> _addReport(WasteBin bin, PickupRequest? pickup) async {
    setState(() {
      _bins = [bin, ..._bins];
      if (pickup != null) {
        _pickups = [pickup, ..._pickups];
      }
    });
    await _service.saveBins(_bins);
    await _api.createBin(bin);
    if (pickup != null) {
      await _service.savePickups(_pickups);
      await _api.createPickup(pickup);
    }
  }

  void _openBinsPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (routeContext, setRouteState) => BinsScreen(
            bins: _bins,
            onMarkEmpty: (id) async {
              await _markBinEmpty(id);
              if (routeContext.mounted) {
                setRouteState(() {});
              }
            },
          ),
        ),
      ),
    );
  }

  void _openReportPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ReportScreen(
          onSubmit: (bin, pickup) {
            _addReport(bin, pickup);
            Navigator.of(routeContext).pop();
          },
        ),
      ),
    );
  }

  void _openGuidePage(BuildContext context) {
    if (!_guideViewed) {
      setState(() => _guideViewed = true);
      _service.saveGuideViewed(true);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  void _openTipsPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DailyTipsScreen(
          completedTipIds: _completedTipIds,
          onToggleTip: _toggleTip,
          onResetTips: _resetTips,
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await _api.logout();
    await _service.clearUserSession();
    if (!mounted) return;
    setState(() {
      _userId = null;
      _userName = null;
      _userEmail = null;
      _selectedIndex = 0;
      _stage = _AppStage.login;
    });
  }

  Widget _buildMainShell() {
    return Builder(
      key: const ValueKey('main-shell'),
      builder: (shellContext) {
        final destinations = <Widget>[
          DashboardScreen(
            bins: _bins,
            pickups: _pickups,
            items: _wasteItems,
            databaseLabel: _databaseLabel,
            onRefreshData: _syncFromBackend,
            userName: _userName,
            userEmail: _userEmail,
            onReportTap: () => _openReportPage(shellContext),
            onViewBinsTap: () => _openBinsPage(shellContext),
            onQuizTap: () => setState(() => _selectedIndex = 3),
            onOpenTips: () => _openTipsPage(shellContext),
            onCategoryExplored: _markCategoryExplored,
          ),
          SearchScreen(
            bins: _bins,
            items: _wasteItems,
            onOpenBins: () => _openBinsPage(shellContext),
            onOpenCategories: () => setState(() => _selectedIndex = 2),
          ),
          CategoriesScreen(
            items: _wasteItems,
            onOpenGuide: () => _openGuidePage(shellContext),
            onOpenBins: () => _openBinsPage(shellContext),
            onCategoryExplored: _markCategoryExplored,
          ),
          QuizScreen(
            onQuizCompleted: _recordQuizResult,
            onQuizAnswersSubmitted: _submitQuizAnswers,
          ),
          ProfileScreen(
            totalBins: _bins.length,
            totalPickups: _pickups.length,
            quizResults: _quizResults,
            completedTipsCount: _completedTipIds.length,
            exploredCategoriesCount: _exploredCategories.length,
            guideViewed: _guideViewed,
            userName: _userName,
            userEmail: _userEmail,
            onOpenQuiz: () => setState(() => _selectedIndex = 3),
            onOpenGuide: () => _openGuidePage(shellContext),
            onOpenTips: () => _openTipsPage(shellContext),
            onOpenReport: () => _openReportPage(shellContext),
            onLogout: _logout,
          ),
        ];

        return Scaffold(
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
                icon: Icon(Icons.search_outlined),
                selectedIcon: Icon(Icons.search),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: 'Categories',
              ),
              NavigationDestination(
                icon: Icon(Icons.quiz_outlined),
                selectedIcon: Icon(Icons.quiz),
                label: 'Quiz',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStage() {
    switch (_stage) {
      case _AppStage.splash:
        return SplashScreen(
          key: const ValueKey('splash-screen'),
          onGetStarted: () => setState(
            () => _stage = _userEmail != null ? _AppStage.home : _AppStage.login,
          ),
        );
      case _AppStage.login:
        return LoginScreen(
          key: const ValueKey('login-screen'),
          onAuthenticated: (email) => setState(() {
            _userEmail = email;
            _stage = _AppStage.home;
          }),
          onLoginRequest: _handleLogin,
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
          onRegisterRequest: _handleRegister,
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
