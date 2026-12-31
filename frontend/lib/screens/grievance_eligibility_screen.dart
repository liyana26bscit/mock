import 'package:material_ui/material_ui.dart';

import '../models/grievance_category.dart';
import '../models/grievance_document_checklist.dart';

enum _EligibilityAnswer { yes, no, notSure }

extension on _EligibilityAnswer {
  String get label => switch (this) {
        _EligibilityAnswer.yes => 'Yes',
        _EligibilityAnswer.no => 'No',
        _EligibilityAnswer.notSure => 'Not sure',
      };
}

class GrievanceEligibilityScreen extends StatefulWidget {
  const GrievanceEligibilityScreen({
    required this.category,
    required this.onContinueToDemo,
    super.key,
  });

  final GrievanceCategory category;
  final VoidCallback onContinueToDemo;

  @override
  State<GrievanceEligibilityScreen> createState() =>
      _GrievanceEligibilityScreenState();
}

class _GrievanceEligibilityScreenState
    extends State<GrievanceEligibilityScreen> {
  late final List<String> _questions = [
    'Are you the person directly affected, or authorized to act for them?',
    _categoryQuestion(widget.category.name),
    'Have you contacted the service provider or responsible office about '
        'this issue?',
    'Is the issue still unresolved?',
  ];

  final Map<int, _EligibilityAnswer> _answers = {};
  final Set<String> _checkedDocumentIds = {};
  int _currentQuestion = 0;
  bool _showResult = false;

  static String _categoryQuestion(String category) {
    return switch (category) {
      'Education' =>
        'Is your concern about an education service, such as school access, '
            'facilities, fees, or administration?',
      'Banking' =>
        'Is it about a bank account, transaction, charge, or banking service '
            'you used or are authorized to manage?',
      'Electricity' =>
        'Is it about electricity supply, a bill, connection, or service for '
            'which you are responsible?',
      'Transport' =>
        'Is it about a transport service, journey, ticket, route, or road '
            'service you used or were affected by?',
      'Consumer grievance' =>
        'Is it about a product or consumer service you purchased or are '
            'authorized to raise?',
      _ => 'Is your concern related to ${category.toLowerCase()}?',
    };
  }

  List<String> get _guidance {
    final notes = <String>[];
    if (_answers[0] == _EligibilityAnswer.no) {
      notes.add(
        'You indicated you may not be the affected person or an authorized '
        'representative. Confirm who is allowed to raise the issue with the '
        'responsible office.',
      );
    } else if (_answers[0] == _EligibilityAnswer.notSure) {
      notes.add(
        'Check whether the responsible office accepts reports from a '
        'representative and whether it requires authorization.',
      );
    }

    if (_answers[1] == _EligibilityAnswer.no) {
      notes.add(
        'Your concern may fit a different category or contact channel.',
      );
    } else if (_answers[1] == _EligibilityAnswer.notSure) {
      notes.add(
        'Compare your concern with the responsible office\'s published '
        'service categories.',
      );
    }

    if (_answers[2] == _EligibilityAnswer.no) {
      notes.add(
        'You have not contacted the provider or responsible office yet. '
        'Some complaint routes ask you to do this first; check its published '
        'process and keep any reference.',
      );
    } else if (_answers[2] == _EligibilityAnswer.notSure) {
      notes.add(
        'Check your records for earlier contact; a complaint reference may '
        'be requested.',
      );
    }

    if (_answers[3] == _EligibilityAnswer.no) {
      notes.add(
        'You marked the issue as resolved. If you still need help, check '
        'whether a follow-up or review route is available.',
      );
    } else if (_answers[3] == _EligibilityAnswer.notSure) {
      notes.add(
        'Confirm whether the issue is still open and what outcome you need.',
      );
    }

    if (notes.isEmpty) {
      notes.add(
        'Your answers describe an unresolved concern related to this '
        'category. Check the responsible agency\'s own eligibility rules and '
        'deadlines before proceeding.',
      );
    }
    return notes;
  }

  void _advance() {
    if (!_answers.containsKey(_currentQuestion)) {
      return;
    }
    setState(() {
      if (_currentQuestion == _questions.length - 1) {
        _showResult = true;
      } else {
        _currentQuestion++;
      }
    });
  }

  void _goBack() {
    setState(() {
      if (_showResult) {
        _showResult = false;
        return;
      }
      if (_currentQuestion > 0) {
        _currentQuestion--;
      }
    });
  }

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
              '${widget.category.name} eligibility self-check',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'A short preliminary questionnaire to help you prepare.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: colors.onTertiaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Preliminary guidance only, not an eligibility '
                      'decision. Rules vary by agency and location. Answers '
                      'stay in this screen and are not sent or saved.',
                      style: TextStyle(color: colors.onTertiaryContainer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_showResult)
              _buildResult(context)
            else
              _buildQuestion(context),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Question ${_currentQuestion + 1} of ${_questions.length}',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_currentQuestion + 1) / _questions.length,
        ),
        const SizedBox(height: 24),
        Text(
          _questions[_currentQuestion],
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final answer in _EligibilityAnswer.values)
          RadioListTile<_EligibilityAnswer>(
            key: ValueKey(
              'eligibility-answer-$_currentQuestion-${answer.name}',
            ),
            value: answer,
            groupValue: _answers[_currentQuestion],
            title: Text(answer.label),
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              if (value != null) {
                setState(() => _answers[_currentQuestion] = value);
              }
            },
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            OutlinedButton(
              onPressed: _currentQuestion == 0 ? null : _goBack,
              child: const Text('Back'),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _answers.containsKey(_currentQuestion)
                  ? _advance
                  : null,
              child: Text(
                _currentQuestion == _questions.length - 1
                    ? 'See my guidance'
                    : 'Continue',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your preliminary guidance',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final note in _guidance)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(note)),
              ],
            ),
          ),
        const SizedBox(height: 16),
        _buildDocumentChecklist(context),
        const SizedBox(height: 16),
        Text(
          'General next steps',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const _GuidanceListItem(
          text: 'Identify the provider or office responsible for the service.',
        ),
        const _GuidanceListItem(
          text: 'Check its official complaint channel, eligibility rules, and '
              'any deadlines.',
        ),
        const _GuidanceListItem(
          text: 'Keep copies of relevant records and the complaint reference.',
        ),
        const _GuidanceListItem(
          text: 'If unresolved, check the provider\'s published review or '
              'escalation process.',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: widget.onContinueToDemo,
          icon: const Icon(Icons.edit_note),
          label: const Text('Continue to demo form'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _goBack,
          child: const Text('Review answers'),
        ),
      ],
    );
  }

  Widget _buildDocumentChecklist(BuildContext context) {
    final theme = Theme.of(context);
    final checklist = grievanceDocumentChecklistFor(widget.category.name);
    final requiredComplete = checklist.requiredItems
        .where((item) => _checkedDocumentIds.contains(item.id))
        .length;
    final optionalComplete = checklist.optionalItems
        .where((item) => _checkedDocumentIds.contains(item.id))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Document and information checklist',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Required means required only for this local preparation checklist, '
          'not by an agency. Items include service details to prepare, not '
          'official filing rules. Requirements vary by provider and location. '
          'No documents are uploaded.',
        ),
        const SizedBox(height: 16),
        Text(
          'Required documents or information',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$requiredComplete of ${checklist.requiredItems.length} required '
          'preparation items checked',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: checklist.requiredItems.isEmpty
              ? 1
              : requiredComplete / checklist.requiredItems.length,
        ),
        const SizedBox(height: 8),
        for (final item in checklist.requiredItems)
          _ChecklistCheckbox(
            key: ValueKey('required-document-${item.id}'),
            item: item,
            checked: _checkedDocumentIds.contains(item.id),
            onChanged: (checked) => _setDocumentChecked(item.id, checked),
          ),
        const SizedBox(height: 12),
        Text(
          'Optional supporting documents ($optionalComplete checked)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in checklist.optionalItems)
          _ChecklistCheckbox(
            key: ValueKey('optional-document-${item.id}'),
            item: item,
            checked: _checkedDocumentIds.contains(item.id),
            onChanged: (checked) => _setDocumentChecked(item.id, checked),
          ),
      ],
    );
  }

  void _setDocumentChecked(String id, bool checked) {
    setState(() {
      if (checked) {
        _checkedDocumentIds.add(id);
      } else {
        _checkedDocumentIds.remove(id);
      }
    });
  }
}

class _ChecklistCheckbox extends StatelessWidget {
  const _ChecklistCheckbox({
    required this.item,
    required this.checked,
    required this.onChanged,
    super.key,
  });

  final GrievanceChecklistItem item;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: checked,
        title: Text(item.title),
        subtitle: Text(item.description),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (value) => onChanged(value ?? false),
      ),
    );
  }
}

class _GuidanceListItem extends StatelessWidget {
  const _GuidanceListItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.circle,
            size: 7,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
