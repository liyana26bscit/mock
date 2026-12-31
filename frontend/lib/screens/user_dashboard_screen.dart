import 'package:material_ui/material_ui.dart';

import '../models/demo_grievance_store.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({
    required this.userName,
    required this.store,
    required this.onSubmitGrievance,
    required this.onMyGrievances,
    required this.onTrackGrievance,
    required this.onHelp,
    super.key,
  });

  final String userName;
  final DemoGrievanceStore store;
  final VoidCallback onSubmitGrievance;
  final VoidCallback onMyGrievances;
  final VoidCallback onTrackGrievance;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = userName.trim().split(RegExp(r'\s+')).first;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            children: [
              Text(
                'Your dashboard',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome back, $name',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Review your grievance activity and choose what to do next.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              const _DemoNotice(
                message: 'DEMO DATA: These sample records are for '
                    'demonstration only. Submissions stay on this device '
                    'during this session and are not sent to an agency.',
              ),
              const SizedBox(height: 28),
              Text(
                'Grievance overview',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 680
                      ? 4
                      : constraints.maxWidth >= 340
                          ? 2
                          : 1;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: switch (crossAxisCount) {
                      4 => 1.65,
                      2 => 1.15,
                      _ => 2.4,
                    },
                    children: [
                      _StatisticCard(
                        icon: Icons.folder_open_outlined,
                        title: 'Total',
                        value: store.totalCount,
                        color: colors.primary,
                      ),
                      _StatisticCard(
                        icon: Icons.outbox_outlined,
                        title: 'Submitted',
                        value: store.countFor(DemoGrievanceStatus.submitted),
                        color: colors.primary,
                      ),
                      _StatisticCard(
                        icon: Icons.hourglass_top_outlined,
                        title: 'In review',
                        value: store.countFor(DemoGrievanceStatus.inReview),
                        color: colors.tertiary,
                      ),
                      _StatisticCard(
                        icon: Icons.check_circle_outline,
                        title: 'Resolved',
                        value: store.countFor(DemoGrievanceStatus.resolved),
                        color: colors.secondary,
                      ),
                      _StatisticCard(
                        icon: Icons.info_outline,
                        title: 'Needs information',
                        value: store.countFor(
                          DemoGrievanceStatus.needsInformation,
                        ),
                        color: colors.error,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                'Quick actions',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth >= 680
                      ? (constraints.maxWidth - 16) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _ActionCard(
                          icon: Icons.add_circle_outline,
                          title: 'Submit a grievance',
                          description:
                              'Try the local-only sample submission form.',
                          onTap: onSubmitGrievance,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ActionCard(
                          icon: Icons.list_alt_outlined,
                          title: 'My grievances',
                          description:
                              'Browse sample records in this demo session.',
                          onTap: onMyGrievances,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ActionCard(
                          icon: Icons.track_changes_outlined,
                          title: 'Track a grievance',
                          description:
                              'Look up a sample reference and its status.',
                          onTap: onTrackGrievance,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ActionCard(
                          icon: Icons.help_outline,
                          title: 'Help and guidance',
                          description:
                              'Learn what this prototype can and cannot do.',
                          onTap: onHelp,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                'Recent activity',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: store.recentActivities.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No activity in this demo session yet.'),
                      )
                    : Column(
                        children: [
                          for (var index = 0;
                              index < store.recentActivities.length;
                              index++) ...[
                            _ActivityTile(
                              activity: store.recentActivities[index],
                            ),
                            if (index != store.recentActivities.length - 1)
                              const Divider(height: 1, indent: 72),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              '$value',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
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
              const SizedBox(width: 14),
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
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final DemoGrievanceActivity activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        child: Icon(
          Icons.receipt_long_outlined,
          color: colors.onPrimaryContainer,
        ),
      ),
      title: Text(activity.title),
      subtitle: Text('${activity.description} | ${activity.reference}'),
      trailing: Text(
        _relativeTime(activity.occurredAt),
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }

  String _relativeTime(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inMinutes < 1) {
      return 'Just now';
    }
    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    }
    if (difference.inDays == 1) {
      return 'Yesterday';
    }
    return '${difference.inDays}d ago';
  }
}
