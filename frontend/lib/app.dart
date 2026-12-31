import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'models/demo_grievance_store.dart';
import 'screens/about_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/grievance_demo_screens.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/password_recovery_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/user_dashboard_screen.dart';
import 'services/auth_controller.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

enum _AppSection { home, dashboard, about, categories, login, register }

enum _AuthPage { login, forgotPassword, resetPassword }

const _sectionLabels = [
  'Home',
  'Dashboard',
  'About',
  'Categories',
  'Login',
  'Register',
];
const _sectionIcons = [
  Icons.home_outlined,
  Icons.dashboard_outlined,
  Icons.info_outline,
  Icons.category_outlined,
  Icons.login,
  Icons.person_add_alt_1,
];

class ResolveaApp extends StatefulWidget {
  const ResolveaApp({super.key});

  @override
  State<ResolveaApp> createState() => _ResolveaAppState();
}

class _ResolveaAppState extends State<ResolveaApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final AuthController _authController = AuthController();
  _AppSection _selectedSection = _AppSection.home;
  _AuthPage _authPage = _AuthPage.login;
  _AppSection? _pendingSection;
  Widget? _pendingFeature;
  DemoGrievanceStore? _demoGrievanceStore;
  String? _resetToken;
  String? _loginNotice;

  @override
  void initState() {
    super.initState();
    _authController.addListener(_handleAuthChanged);

    final resetToken = _readResetToken(Uri.base.fragment);
    if (resetToken != null) {
      _resetToken = resetToken;
      _authPage = _AuthPage.resetPassword;
      _selectedSection = _AppSection.login;
    }
  }

  @override
  void dispose() {
    _authController
      ..removeListener(_handleAuthChanged)
      ..dispose();
    super.dispose();
  }

  void _handleAuthChanged() {
    if (!mounted) {
      return;
    }
    if (_authController.isAuthenticated) {
      _demoGrievanceStore ??= DemoGrievanceStore();
    } else {
      _demoGrievanceStore = null;
      if (_selectedSection == _AppSection.categories ||
          _selectedSection == _AppSection.dashboard) {
        _pendingSection = null;
        _pendingFeature = null;
        _authPage = _AuthPage.login;
        _selectedSection = _AppSection.login;
      }
    }
    setState(() {});
  }

  String? _readResetToken(String fragment) {
    try {
      final token = Uri.parse(fragment).queryParameters['reset_token'];
      return token == null || token.isEmpty ? null : token;
    } on FormatException {
      return null;
    }
  }

  void _selectSection(BuildContext context, _AppSection section) {
    if (section == _AppSection.login && _authController.isAuthenticated) {
      unawaited(_logout(context));
      return;
    }
    if ((section == _AppSection.dashboard ||
            section == _AppSection.categories) &&
        !_authController.isAuthenticated) {
      _pendingSection = section;
      _pendingFeature = null;
      _authPage = _AuthPage.login;
      setState(() => _selectedSection = _AppSection.login);
      return;
    }
    _pendingSection = null;
    _pendingFeature = null;
    if (section == _AppSection.login) {
      _authPage = _AuthPage.login;
    }
    setState(() => _selectedSection = section);
  }

  void _openFeature(BuildContext context, Widget page) {
    setState(() => _selectedSection = _AppSection.categories);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ProtectedFeaturePage(
          controller: _authController,
          child: page,
        ),
      ),
    );
  }

  void _openProtectedFeature(BuildContext context, Widget page) {
    if (!_authController.isAuthenticated) {
      _pendingSection = _AppSection.categories;
      _pendingFeature = page;
      _authPage = _AuthPage.login;
      setState(() => _selectedSection = _AppSection.login);
      return;
    }
    _openFeature(context, page);
  }

  void _openDashboardPage(BuildContext context, Widget page) {
    if (!_authController.isAuthenticated) {
      _pendingSection = _AppSection.dashboard;
      _pendingFeature = page;
      _authPage = _AuthPage.login;
      setState(() => _selectedSection = _AppSection.login);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ProtectedFeaturePage(
          controller: _authController,
          child: page,
        ),
      ),
    );
  }

  void _completeLogin(BuildContext context) {
    final pendingFeature = _pendingFeature;
    final section = _pendingSection ?? _AppSection.dashboard;
    _pendingFeature = null;
    _pendingSection = null;
    setState(() {
      _selectedSection = section;
      _loginNotice = null;
    });
    if (pendingFeature != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _ProtectedFeaturePage(
            controller: _authController,
            child: pendingFeature,
          ),
        ),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await _authController.logout();
    } on AuthServiceException {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              'You are signed out here, but the server could not revoke the '
              'session. It will expire automatically.',
            ),
          ),
        );
      }
    }
    if (mounted) {
      setState(() => _selectedSection = _AppSection.home);
    }
  }

  Widget _buildLoginPage(BuildContext context) {
    return switch (_authPage) {
      _AuthPage.login => LoginScreen(
          controller: _authController,
          notice: _loginNotice,
          onLoggedIn: () => _completeLogin(context),
          onForgotPassword: () {
            setState(() => _authPage = _AuthPage.forgotPassword);
          },
        ),
      _AuthPage.forgotPassword => ForgotPasswordScreen(
          controller: _authController,
          onBack: () {
            setState(() => _authPage = _AuthPage.login);
          },
        ),
      _AuthPage.resetPassword => ResetPasswordScreen(
          controller: _authController,
          token: _resetToken ?? '',
          onComplete: () {
            setState(() {
              _resetToken = null;
              _authPage = _AuthPage.login;
              _loginNotice =
                  'Your password has been updated. '
                  'Sign in with the new password.';
            });
          },
        ),
    };
  }

  Widget _buildPage(BuildContext context) {
    return switch (_selectedSection) {
      _AppSection.home => DashboardScreen(
          onCalculate: () =>
              _openProtectedFeature(context, const CalculatorScreen()),
          onHistory: () =>
              _openProtectedFeature(context, const HistoryScreen()),
          onGuide: () => _openProtectedFeature(context, const GuideScreen()),
          onAbout: () => _selectSection(context, _AppSection.about),
          onCategories: () => _selectSection(context, _AppSection.categories),
        ),
      _AppSection.dashboard => _buildUserDashboard(context),
      _AppSection.about => const AboutScreen(),
      _AppSection.categories => _CategoriesPage(
          onCalculator: () =>
              _openProtectedFeature(context, const CalculatorScreen()),
          onHistory: () =>
              _openProtectedFeature(context, const HistoryScreen()),
          onGuide: () => _openProtectedFeature(context, const GuideScreen()),
        ),
      _AppSection.login => _buildLoginPage(context),
      _AppSection.register => const RegistrationScreen(),
    };
  }

  Widget _buildUserDashboard(BuildContext context) {
    final user = _authController.user;
    final store = _demoGrievanceStore;
    if (user == null || store == null) {
      return _buildLoginPage(context);
    }

    return UserDashboardScreen(
      userName: user.name,
      store: store,
      onSubmitGrievance: () => _openDashboardPage(
        context,
        SubmitDemoGrievanceScreen(store: store),
      ),
      onMyGrievances: () => _openDashboardPage(
        context,
        MyDemoGrievancesScreen(
          store: store,
          onTrack: (reference) => _openDashboardPage(
            context,
            TrackDemoGrievanceScreen(
              store: store,
              initialReference: reference,
            ),
          ),
        ),
      ),
      onTrackGrievance: () => _openDashboardPage(
        context,
        TrackDemoGrievanceScreen(store: store),
      ),
      onHelp: () => _openDashboardPage(
        context,
        const GrievanceHelpScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RESOLVEA',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final selectedIndex = _selectedSection.index;
          final sectionLabels = [..._sectionLabels];
          if (_authController.isAuthenticated) {
            sectionLabels[_AppSection.login.index] = 'Logout';
          }

          return Scaffold(
            appBar: isWide
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(72),
                    child: _DesktopNavigationBar(
                      selectedIndex: selectedIndex,
                      sectionLabels: sectionLabels,
                      onSelected: (index) => _selectSection(
                        context,
                        _AppSection.values[index],
                      ),
                    ),
                  )
                : AppBar(
                    title: const Text('RESOLVEA'),
                    leading: Builder(
                      builder: (context) => IconButton(
                        tooltip: 'Open navigation menu',
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                  ),
            drawer: isWide
                ? null
                : NavigationDrawer(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (index) {
                      Navigator.of(context).pop();
                      _selectSection(
                        context,
                        _AppSection.values[index],
                      );
                    },
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 20, 16, 12),
                        child: Text(
                          'RESOLVEA',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      for (var index = 0;
                          index < sectionLabels.length;
                          index++)
                        NavigationDrawerDestination(
                          icon: Icon(
                            index == _AppSection.login.index &&
                                    _authController.isAuthenticated
                                ? Icons.logout
                                : _sectionIcons[index],
                          ),
                          label: Text(sectionLabels[index]),
                        ),
                    ],
                  ),
            body: SafeArea(child: _buildPage(context)),
          );
        },
      ),
    );
  }
}

class _DesktopNavigationBar extends StatelessWidget {
  const _DesktopNavigationBar({
    required this.selectedIndex,
    required this.sectionLabels,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<String> sectionLabels;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            children: [
              Text(
                'RESOLVEA',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              for (var index = 0; index < sectionLabels.length; index++)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Semantics(
                    button: true,
                    selected: selectedIndex == index,
                    child: index == _AppSection.register.index
                        ? FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: selectedIndex == index
                                  ? colors.primary
                                  : colors.primaryContainer,
                              foregroundColor: selectedIndex == index
                                  ? colors.onPrimary
                                  : colors.onPrimaryContainer,
                            ),
                            onPressed: () => onSelected(index),
                            child: Text(sectionLabels[index]),
                          )
                        : TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: selectedIndex == index
                                  ? colors.secondaryContainer
                                  : Colors.transparent,
                              foregroundColor: selectedIndex == index
                                  ? colors.onSecondaryContainer
                                  : colors.onSurface,
                            ),
                            onPressed: () => onSelected(index),
                            child: Text(sectionLabels[index]),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesPage extends StatelessWidget {
  const _CategoriesPage({
    required this.onCalculator,
    required this.onHistory,
    required this.onGuide,
  });

  final VoidCallback onCalculator;
  final VoidCallback onHistory;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Categories', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Choose a tool or resource.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        _CategoryTile(
          icon: Icons.calculate_outlined,
          title: 'Calculator',
          description: 'Estimate your rainwater potential.',
          onTap: onCalculator,
        ),
        _CategoryTile(
          icon: Icons.history_outlined,
          title: 'History',
          description: 'Review saved calculations.',
          onTap: onHistory,
        ),
        _CategoryTile(
          icon: Icons.menu_book_outlined,
          title: 'Guide',
          description: 'Learn how to plan a collection system.',
          onTap: onGuide,
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _ProtectedFeaturePage extends StatelessWidget {
  const _ProtectedFeaturePage({
    required this.controller,
    required this.child,
  });

  final AuthController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.isAuthenticated) {
          return child;
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Session expired')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Your session has expired. Sign in again to continue.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Return to sign in'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
