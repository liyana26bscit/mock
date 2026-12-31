import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

enum _AppSection { home, about, categories, login, register }

const _sectionLabels = ['Home', 'About', 'Categories', 'Login', 'Register'];
const _sectionIcons = [
  Icons.home_outlined,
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
  _AppSection _selectedSection = _AppSection.home;

  void _selectSection(_AppSection section) {
    setState(() => _selectedSection = section);
  }

  void _openFeature(BuildContext context, Widget page) {
    _selectSection(_AppSection.categories);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _buildPage(BuildContext context) {
    return switch (_selectedSection) {
      _AppSection.home => DashboardScreen(
          onCalculate: () => _openFeature(context, const CalculatorScreen()),
          onHistory: () => _openFeature(context, const HistoryScreen()),
          onGuide: () => _openFeature(context, const GuideScreen()),
          onAbout: () => _selectSection(_AppSection.about),
          onCategories: () => _selectSection(_AppSection.categories),
        ),
      _AppSection.about => const _InformationPage(
          title: 'About RESOLVEA',
          description:
              'RESOLVEA brings its tools and guidance together in one place. '
              'Explore the categories to get started.',
          icon: Icons.info_outline,
        ),
      _AppSection.categories => _CategoriesPage(
          onCalculator: () => _openFeature(context, const CalculatorScreen()),
          onHistory: () => _openFeature(context, const HistoryScreen()),
          onGuide: () => _openFeature(context, const GuideScreen()),
        ),
      _AppSection.login => const _AccountPage(
          title: 'Login',
          description: 'Login will be available when an '
              'authentication service is connected.',
          icon: Icons.login,
        ),
      _AppSection.register => const _AccountPage(
          title: 'Register',
          description: 'Account registration will be available when an '
              'authentication service is connected.',
          icon: Icons.person_add_alt_1,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RESOLVEA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final selectedIndex = _selectedSection.index;

          return Scaffold(
            appBar: isWide
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(72),
                    child: _DesktopNavigationBar(
                      selectedIndex: selectedIndex,
                      onSelected: (index) =>
                          _selectSection(_AppSection.values[index]),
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
                      _selectSection(_AppSection.values[index]);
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
                          index < _sectionLabels.length;
                          index++)
                        NavigationDrawerDestination(
                          icon: Icon(_sectionIcons[index]),
                          label: Text(_sectionLabels[index]),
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
    required this.onSelected,
  });

  final int selectedIndex;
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
              for (var index = 0; index < _sectionLabels.length; index++)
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
                            child: Text(_sectionLabels[index]),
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
                            child: Text(_sectionLabels[index]),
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

class _InformationPage extends StatelessWidget {
  const _InformationPage({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(description, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _InformationPage(
      title: title,
      description: description,
      icon: icon,
    );
  }
}
