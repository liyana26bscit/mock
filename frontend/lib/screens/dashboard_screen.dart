import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    required this.onHistory,
    required this.onGuide,
    required this.onAbout,
    required this.onCategories,
  });

  final VoidCallback onCalculate;
  final VoidCallback onHistory;
  final VoidCallback onGuide;
  final VoidCallback onAbout;
  final VoidCallback onCategories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          children: [
            _HeroSection(
              onGetStarted: onCalculate,
              onExplore: onCategories,
            ),
            const SizedBox(height: 36),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.account_balance_outlined,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About the project',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'RESOLVEA is a planning prototype that brings '
                            'calculation tools, a history area, and '
                            'practical guidance into one straightforward '
                            'experience.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            Text(
              'Tools and resources',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a service to continue.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _FeatureCard(
                    icon: Icons.calculate_outlined,
                    title: 'Rainwater calculator',
                    description:
                        'Estimate the collection potential for your site.',
                    actionLabel: 'Open calculator',
                    onTap: onCalculate,
                  ),
                  _FeatureCard(
                    icon: Icons.menu_book_outlined,
                    title: 'Planning guide',
                    description:
                        'Open the guide area for rainwater planning tips.',
                    actionLabel: 'Read the guide',
                    onTap: onGuide,
                  ),
                  _FeatureCard(
                    icon: Icons.history_outlined,
                    title: 'Calculation history',
                    description:
                        'Open the history area for calculation records.',
                    actionLabel: 'View history',
                    onTap: onHistory,
                  ),
                ];

                if (constraints.maxWidth >= 760) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < cards.length; index++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == cards.length - 1 ? 0 : 16,
                            ),
                            child: cards[index],
                          ),
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    for (var index = 0; index < cards.length; index++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: index == cards.length - 1 ? 0 : 16,
                        ),
                        child: cards[index],
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 36),
            _LandingFooter(
              onAbout: onAbout,
              onCategories: onCategories,
              onGuide: onGuide,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.onGetStarted,
    required this.onExplore,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final illustration = Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Icon(
        Icons.water_drop_outlined,
        size: 56,
        color: colors.onPrimaryContainer,
      ),
    );
    final introduction = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RAINWATER PLANNING MADE CLEAR',
          style: theme.textTheme.labelLarge?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Make every drop count.',
          style: theme.textTheme.headlineLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Estimate rainwater potential, explore practical guidance, '
          'and keep your planning tools close at hand.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: onGetStarted,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: colors.primary,
              ),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Get started'),
            ),
            TextButton(
              onPressed: onExplore,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              child: const Text('Explore tools'),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 620) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: illustration,
                ),
                const SizedBox(height: 16),
                introduction,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: introduction),
              const SizedBox(width: 28),
              illustration,
            ],
          );
        },
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingFooter extends StatelessWidget {
  const _LandingFooter({
    required this.onAbout,
    required this.onCategories,
    required this.onGuide,
  });

  final VoidCallback onAbout;
  final VoidCallback onCategories;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final footerLinkStyle = TextButton.styleFrom(
      foregroundColor: Colors.white,
    );

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESOLVEA',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rainwater collection planning tools and guidance.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: onAbout,
                style: footerLinkStyle,
                child: const Text('Project information'),
              ),
              TextButton(
                onPressed: onCategories,
                style: footerLinkStyle,
                child: const Text('Explore tools'),
              ),
              TextButton(
                onPressed: onGuide,
                style: footerLinkStyle,
                child: const Text('Read the guide'),
              ),
            ],
          ),
          const Divider(color: Colors.white30),
          Text(
            'RESOLVEA is an independent planning prototype, not an official '
            'government service.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
