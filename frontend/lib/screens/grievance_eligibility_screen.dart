import 'package:material_ui/material_ui.dart';

import '../models/grievance_category.dart';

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

  List<String> get _categoryDocuments {
    return switch (widget.category.name) {
      'Education' => [
          'Enrollment, student, school, or service reference, if applicable.',
          'Relevant fee notices, school communications, or other records.',
        ],
      'Banking' => [
          'A masked account or transaction reference; never share passwords, '
              'PINs, or full card details.',
          'Relevant statement or receipt and any earlier bank complaint '
              'reference or response.',
        ],
      'Electricity' => [
          'Service connection or customer reference and a relevant bill or '
              'notice.',
          'Relevant dates, outage or meter details, and earlier complaint '
              'reference, if available.',
        ],
      'Transport' => [
          'Ticket, pass, booking, route, or vehicle reference and the date and '
              'time involved.',
          'Relevant operator response, complaint reference, or incident '
              'evidence.',
        ],
      'Consumer grievance' => [
          'Receipt, invoice, or order reference and relevant product or '
              'service details.',
          'Warranty, seller/provider correspondence, or photos, if relevant.',
        ],
      _ => [
          'A reference that identifies the relevant service or transaction.',
          'Records or correspondence that help explain the concern.',
        ],
    };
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
        Text(
          'Documents to consider',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Only gather items relevant to your issue. Do not share passwords, '
          'PINs, or unnecessary sensitive information.',
        ),
        const SizedBox(height: 8),
        for (final document in _categoryDocuments)
          _GuidanceListItem(text: document),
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
