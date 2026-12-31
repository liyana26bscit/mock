import 'package:material_ui/material_ui.dart';

class GrievancePreparationGuide extends StatelessWidget {
  const GrievancePreparationGuide({
    required this.categoryName,
    required this.requiredItemsComplete,
    required this.requiredItemsTotal,
    required this.submittedExternally,
    required this.referenceSaved,
    required this.onSubmittedExternallyChanged,
    required this.onReferenceSavedChanged,
    super.key,
  });

  final String categoryName;
  final int requiredItemsComplete;
  final int requiredItemsTotal;
  final bool submittedExternally;
  final bool referenceSaved;
  final ValueChanged<bool> onSubmittedExternallyChanged;
  final ValueChanged<bool> onReferenceSavedChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final documentProgress = requiredItemsTotal == 0
        ? 1.0
        : requiredItemsComplete / requiredItemsTotal;
    final progress =
        (1 + documentProgress + (submittedExternally ? 1 : 0) +
                (referenceSaved ? 1 : 0)) /
            4;
    final documentsReady = requiredItemsComplete == requiredItemsTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Grievance preparation guide',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Follow these stages in order. Progress is a temporary checklist '
          'on this screen; this app does not file or track a real grievance.',
        ),
        const SizedBox(height: 12),
        Text(
          'Overall journey progress: ${(progress * 100).round()}%',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 16),
        _PreparationStageCard(
          number: 1,
          title: 'Understand your concern',
          status: _StageStatus.complete,
          description:
              'Use your answers to summarize what happened, when it happened, '
              'and what outcome you are seeking.',
        ),
        _PreparationStageCard(
          number: 2,
          title: 'Prepare $categoryName information',
          status: documentsReady
              ? _StageStatus.complete
              : _StageStatus.inProgress,
          description:
              '$requiredItemsComplete of $requiredItemsTotal required '
              'preparation items are checked above. Add optional records only '
              'if they are relevant.',
          progress: documentProgress,
        ),
        _PreparationStageCard(
          number: 3,
          title: 'Use the responsible provider\'s official channel',
          status: submittedExternally
              ? _StageStatus.complete
              : documentsReady
                  ? _StageStatus.inProgress
                  : _StageStatus.upcoming,
          description:
              'Confirm the correct provider, its current complaint route, '
              'eligibility rules, and any deadlines. Submit outside RESOLVEA.',
          action: CheckboxListTile(
            key: const ValueKey('guide-stage-3-complete'),
            value: submittedExternally,
            title: const Text('I submitted through the official channel'),
            subtitle: Text(
              documentsReady
                  ? 'Only mark this after submitting directly to the provider.'
                  : 'Complete the required preparation checklist above first.',
            ),
            contentPadding: EdgeInsets.zero,
            onChanged: documentsReady
                ? (value) {
                    if (value != null) {
                      onSubmittedExternallyChanged(value);
                    }
                  }
                : null,
          ),
        ),
        _PreparationStageCard(
          number: 4,
          title: 'Save the reference and follow up',
          status: referenceSaved
              ? _StageStatus.complete
              : submittedExternally
                  ? _StageStatus.inProgress
                  : _StageStatus.upcoming,
          description:
              'Keep the acknowledgement or reference, note the date, and '
              'check the provider\'s published response or review process.',
          action: CheckboxListTile(
            key: const ValueKey('guide-stage-4-complete'),
            value: referenceSaved,
            title: const Text('I saved the acknowledgement or reference'),
            subtitle: Text(
              submittedExternally
                  ? 'Keep it somewhere safe for follow-up.'
                  : 'Available after you mark the previous stage complete.',
            ),
            contentPadding: EdgeInsets.zero,
            onChanged: submittedExternally
                ? (value) {
                    if (value != null) {
                      onReferenceSavedChanged(value);
                    }
                  }
                : null,
          ),
        ),
      ],
    );
  }
}

enum _StageStatus { complete, inProgress, upcoming }

class _PreparationStageCard extends StatelessWidget {
  const _PreparationStageCard({
    required this.number,
    required this.title,
    required this.status,
    required this.description,
    this.progress,
    this.action,
  });

  final int number;
  final String title;
  final _StageStatus status;
  final String description;
  final double? progress;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isComplete = status == _StageStatus.complete;
    final isUpcoming = status == _StageStatus.upcoming;
    final markerColor =
        isComplete ? colors.primary : colors.surfaceContainerHighest;
    final markerForeground =
        isComplete ? colors.onPrimary : colors.onSurfaceVariant;
    final statusLabel = switch (status) {
      _StageStatus.complete => 'Complete',
      _StageStatus.inProgress => 'In progress',
      _StageStatus.upcoming => 'Upcoming',
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: markerColor,
              foregroundColor: markerForeground,
              child: isComplete ? const Icon(Icons.check) : Text('$number'),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isUpcoming
                          ? colors.onSurfaceVariant
                          : colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isComplete
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(description),
                  if (progress != null) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: progress),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: 8),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
