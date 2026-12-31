import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
            const _AboutHero(),
            const SizedBox(height: 36),
            const _SectionHeading(
              eyebrow: 'OUR PURPOSE',
              title: 'Mission and vision',
            ),
            const SizedBox(height: 16),
            const _ResponsiveCardGrid(
              columns: 2,
              children: [
                _AboutCard(
                  icon: Icons.flag_outlined,
                  title: 'Our mission',
                  description:
                      'Help people explore rainwater collection planning '
                      'through clear, approachable tools and information.',
                ),
                _AboutCard(
                  icon: Icons.visibility_outlined,
                  title: 'Our vision',
                  description:
                      'Make practical rainwater planning easier to understand '
                      'and accessible to more communities.',
                ),
              ],
            ),
            const SizedBox(height: 36),
            const _SectionHeading(
              eyebrow: 'WHAT WE AIM TO DO',
              title: 'Objectives',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: const [
                    _ObjectiveRow(
                      number: '01',
                      icon: Icons.calculate_outlined,
                      title: 'Make estimation approachable',
                      description:
                          'Offer a clear starting point for exploring '
                          'rainwater collection potential.',
                    ),
                    Divider(height: 28),
                    _ObjectiveRow(
                      number: '02',
                      icon: Icons.menu_book_outlined,
                      title: 'Bring guidance closer',
                      description:
                          'Keep planning references easy to find alongside '
                          'the tools they support.',
                    ),
                    Divider(height: 28),
                    _ObjectiveRow(
                      number: '03',
                      icon: Icons.accessibility_new_outlined,
                      title: 'Keep the experience accessible',
                      description:
                          'Use a straightforward interface that works across '
                          'desktop and mobile screens.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            const _SectionHeading(
              eyebrow: 'WHY RESOLVEA',
              title: 'Benefits',
            ),
            const SizedBox(height: 16),
            const _ResponsiveCardGrid(
              columns: 3,
              children: [
                _AboutCard(
                  icon: Icons.dashboard_customize_outlined,
                  title: 'A clear starting point',
                  description:
                      'Find key planning tools and information in one '
                      'organized place.',
                ),
                _AboutCard(
                  icon: Icons.insights_outlined,
                  title: 'Easier to explore',
                  description:
                      'Approach rainwater planning with simple, focused '
                      'steps.',
                ),
                _AboutCard(
                  icon: Icons.devices_outlined,
                  title: 'Designed for your screen',
                  description:
                      'Use the same responsive experience on a phone, tablet, '
                      'or desktop.',
                ),
              ],
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: colors.onPrimaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'RESOLVEA is an independent planning prototype, not an '
                      'official government service. Always check local rules '
                      'and technical guidance before making decisions.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutHero extends StatelessWidget {
  const _AboutHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final introduction = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ABOUT RESOLVEA',
          style: theme.textTheme.labelLarge?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Planning a more water-conscious future.',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'RESOLVEA brings rainwater planning tools and practical '
          'information together in one approachable experience.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.white70,
          ),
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
                introduction,
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerRight,
                  child: _RainwaterIllustration(),
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: introduction),
              const SizedBox(width: 32),
              const _RainwaterIllustration(),
            ],
          );
        },
      ),
    );
  }
}

class _RainwaterIllustration extends StatelessWidget {
  const _RainwaterIllustration();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 24,
            left: 28,
            child: Icon(
              Icons.cloud_outlined,
              size: 44,
              color: colors.onPrimaryContainer,
            ),
          ),
          Positioned(
            bottom: 24,
            left: 26,
            child: Icon(
              Icons.water_drop,
              size: 34,
              color: colors.primary,
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: Icon(
              Icons.home_work_outlined,
              size: 52,
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
  });

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.secondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({
    required this.columns,
    required this.children,
  });

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = constraints.maxWidth < 640
            ? 1
            : columns == 3 && constraints.maxWidth < 900
                ? 2
                : columns;
        const spacing = 16.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columnCount - 1)) / columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: cardWidth, child: child),
          ],
        );
      },
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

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
              width: 48,
              height: 48,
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
          ],
        ),
      ),
    );
  }
}

class _ObjectiveRow extends StatelessWidget {
  const _ObjectiveRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            number,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Icon(icon, color: colors.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
