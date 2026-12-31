import 'package:material_ui/material_ui.dart';

import '../models/complaint_attachment.dart';
import '../models/demo_grievance_store.dart';
import '../models/grievance_category.dart';
import '../widgets/complaint_attachment_picker.dart';
import '../widgets/form_message.dart';

class SubmitDemoGrievanceScreen extends StatefulWidget {
  const SubmitDemoGrievanceScreen({
    required this.store,
    this.initialCategory,
    super.key,
  });

  final DemoGrievanceStore store;
  final String? initialCategory;

  @override
  State<SubmitDemoGrievanceScreen> createState() =>
      _SubmitDemoGrievanceScreenState();
}

class _SubmitDemoGrievanceScreenState extends State<SubmitDemoGrievanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _departmentController = TextEditingController();
  List<ComplaintAttachment> _attachments = [];
  String? _category;
  String? _createdReference;

  @override
  void initState() {
    super.initState();
    final initialCategory = widget.initialCategory;
    if (initialCategory != null &&
        grievanceCategories.any(
          (category) => category.name == initialCategory,
        )) {
      _category = initialCategory;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final category = _category;
    if (category == null) {
      form.validate();
      return;
    }

    final attachmentNames = _attachments
        .map((attachment) => attachment.name)
        .toList(growable: false);
    final grievance = widget.store.submit(
      title: _titleController.text,
      category: category,
      description: _descriptionController.text,
      department: _departmentController.text,
      attachmentNames: attachmentNames,
    );
    setState(() {
      _createdReference = grievance.reference;
      _attachments = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return _DemoPageFrame(
      title: 'Submit a grievance',
      description: 'Try the submission flow using local sample data.',
      child: _createdReference == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _LocalDemoNotice(
                  message: 'DEMO ONLY: This form is not connected to an '
                      'agency. Do not enter sensitive or real case details. '
                      'Your sample stays in memory for this sign-in session.',
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _category,
                        hint: const Text('Select a category'),
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        validator: (value) {
                          if (value == null ||
                              !grievanceCategories.any(
                                (category) => category.name == value,
                              )) {
                            return 'Select a grievance category.';
                          }
                          return null;
                        },
                        items: [
                          for (final category in grievanceCategories)
                            DropdownMenuItem(
                              value: category.name,
                              child: Text(category.name),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          prefixIcon: Icon(Icons.title),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 100,
                        validator: (value) {
                          final subject = value?.trim() ?? '';
                          if (subject.length < 3) {
                            return 'Enter a subject with at least 3 characters.';
                          }
                          if (subject.length > 100) {
                            return 'Subject must be 100 characters or fewer.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          helperText: 'Describe the issue and relevant dates.',
                          alignLabelWithHint: true,
                        ),
                        minLines: 4,
                        maxLines: 6,
                        maxLength: 1000,
                        validator: (value) {
                          final description = value?.trim() ?? '';
                          if (description.length < 10) {
                            return 'Enter a description with at least 10 characters.';
                          }
                          if (description.length > 1000) {
                            return 'Description must be 1000 characters or fewer.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _departmentController,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          helperText:
                              'Name the responsible department or service office.',
                          prefixIcon: Icon(Icons.account_balance_outlined),
                        ),
                        textCapitalization: TextCapitalization.words,
                        maxLength: 100,
                        validator: (value) {
                          final department = value?.trim() ?? '';
                          if (department.isEmpty) {
                            return 'Enter a department name.';
                          }
                          if (department.length < 2) {
                            return 'Department name must have at least 2 characters.';
                          }
                          if (department.length > 100) {
                            return 'Department name must be 100 characters or fewer.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ComplaintAttachmentPicker(
                        attachments: _attachments,
                        onChanged: (attachments) {
                          setState(() => _attachments = attachments);
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.send_outlined),
                          label: const Text('Create demo record'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormMessage(
                  message: 'Demo record $_createdReference was added to this '
                      'session only. Nothing was filed or sent.',
                  isError: false,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Return to dashboard'),
                ),
              ],
            ),
    );
  }
}

class MyDemoGrievancesScreen extends StatelessWidget {
  const MyDemoGrievancesScreen({
    required this.store,
    required this.onTrack,
    super.key,
  });

  final DemoGrievanceStore store;
  final ValueChanged<String> onTrack;

  @override
  Widget build(BuildContext context) {
    return _DemoPageFrame(
      title: 'My grievances',
      description: 'Sample records for this demo session.',
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final grievances = store.grievances;
          if (grievances.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Text('There are no demo records in this session.'),
            );
          }
          return Column(
            children: [
              for (final grievance in grievances)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => onTrack(grievance.reference),
                    leading: const CircleAvatar(
                      child: Icon(Icons.receipt_long_outlined),
                    ),
                    title: Text(grievance.title),
                    subtitle: Text(
                      '${grievance.reference} | ${grievance.category}',
                    ),
                    trailing: _StatusLabel(status: grievance.status),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class TrackDemoGrievanceScreen extends StatefulWidget {
  const TrackDemoGrievanceScreen({
    required this.store,
    this.initialReference,
    super.key,
  });

  final DemoGrievanceStore store;
  final String? initialReference;

  @override
  State<TrackDemoGrievanceScreen> createState() =>
      _TrackDemoGrievanceScreenState();
}

class _TrackDemoGrievanceScreenState extends State<TrackDemoGrievanceScreen> {
  final _referenceController = TextEditingController();
  DemoGrievance? _result;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _referenceController.text = widget.initialReference ?? '';
    if (_referenceController.text.isNotEmpty) {
      _result = widget.store.findByReference(_referenceController.text);
      _searched = true;
    }
  }

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  void _lookup() {
    setState(() {
      _searched = true;
      _result = widget.store.findByReference(_referenceController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _DemoPageFrame(
      title: 'Track a grievance',
      description: 'Look up a sample reference stored in this session.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _LocalDemoNotice(
            message: 'DEMO ONLY: Reference numbers and statuses are sample '
                'data, not connected to an agency tracking system.',
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _referenceController,
            decoration: const InputDecoration(
              labelText: 'Reference number',
              hintText: 'For example, DEMO-1048',
              prefixIcon: Icon(Icons.confirmation_number_outlined),
            ),
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _lookup(),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _lookup,
            icon: const Icon(Icons.search),
            label: const Text('Check demo status'),
          ),
          if (_searched) ...[
            const SizedBox(height: 20),
            if (_result == null)
              const FormMessage(
                message: 'No matching sample reference was found.',
                isError: true,
              )
            else
              _TrackedGrievance(
                grievance: _result!,
                progressUpdates:
                    widget.store.activitiesForReference(_result!.reference),
              ),
          ],
        ],
      ),
    );
  }
}

class GrievanceHelpScreen extends StatelessWidget {
  const GrievanceHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DemoPageFrame(
      title: 'Help and guidance',
      description: 'What to expect from this RESOLVEA prototype.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _LocalDemoNotice(
            message: 'RESOLVEA is an independent prototype, not an official '
                'government service. No grievance is submitted to or tracked '
                'by a real agency.',
          ),
          SizedBox(height: 20),
          _HelpItem(
            title: 'Sample dashboard',
            description: 'Statistics and recent activity are illustrative '
                'demo data.',
          ),
          _HelpItem(
            title: 'Demo submissions',
            description: 'New records remain in memory and are cleared when '
                'you sign out or close the app.',
          ),
          _HelpItem(
            title: 'Real services',
            description: 'For assistance with a real issue, contact the '
                'responsible local authority through its official website or '
                'service center.',
          ),
        ],
      ),
    );
  }
}

class _DemoPageFrame extends StatelessWidget {
  const _DemoPageFrame({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalDemoNotice extends StatelessWidget {
  const _LocalDemoNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.onTertiaryContainer),
          const SizedBox(width: 10),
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

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final DemoGrievanceStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      DemoGrievanceStatus.submitted => colors.primary,
      DemoGrievanceStatus.inReview => colors.tertiary,
      DemoGrievanceStatus.resolved => colors.secondary,
      DemoGrievanceStatus.needsInformation => colors.error,
    };
    return Text(
      status.label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _TrackedGrievance extends StatelessWidget {
  const _TrackedGrievance({
    required this.grievance,
    required this.progressUpdates,
  });

  final DemoGrievance grievance;
  final List<DemoGrievanceActivity> progressUpdates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    return Card(
      color: colors.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              grievance.reference,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Text(
              grievance.title,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Current status',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            _StatusLabel(status: grievance.status),
            const SizedBox(height: 12),
            Text(
              'Submitted on '
              '${localizations.formatMediumDate(grievance.submittedAt)}',
            ),
            Text(
              'Last updated '
              '${localizations.formatMediumDate(grievance.updatedAt)} at '
              '${localizations.formatTimeOfDay(
                TimeOfDay.fromDateTime(grievance.updatedAt),
              )}',
            ),
            const SizedBox(height: 16),
            if (grievance.department != null) ...[
              Text('Department: ${grievance.department}'),
              const SizedBox(height: 12),
            ],
            if (grievance.attachmentNames.isNotEmpty) ...[
              const Text('Attached documents'),
              for (final name in grievance.attachmentNames) Text(name),
              const SizedBox(height: 12),
            ],
            Text('Progress updates', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (progressUpdates.isEmpty)
              const Text('No progress updates are available yet.')
            else
              for (var index = 0; index < progressUpdates.length; index++)
                _ProgressUpdateTile(
                  activity: progressUpdates[index],
                  isLatest: index == progressUpdates.length - 1,
                ),
            const SizedBox(height: 12),
            Text(grievance.description),
          ],
        ),
      ),
    );
  }
}

class _ProgressUpdateTile extends StatelessWidget {
  const _ProgressUpdateTile({
    required this.activity,
    required this.isLatest,
  });

  final DemoGrievanceActivity activity;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final occurredAt =
        '${localizations.formatMediumDate(activity.occurredAt)} · '
        '${localizations.formatTimeOfDay(
          TimeOfDay.fromDateTime(activity.occurredAt),
        )}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isLatest ? Icons.radio_button_checked : Icons.check_circle_outline,
            size: 20,
            color: isLatest ? colors.primary : colors.secondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  occurredAt,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
