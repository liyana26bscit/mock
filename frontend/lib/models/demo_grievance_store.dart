import 'package:flutter/foundation.dart';

enum DemoGrievanceStatus {
  submitted,
  inReview,
  resolved,
  needsInformation,
}

extension DemoGrievanceStatusLabel on DemoGrievanceStatus {
  String get label => switch (this) {
        DemoGrievanceStatus.submitted => 'Submitted',
        DemoGrievanceStatus.inReview => 'In review',
        DemoGrievanceStatus.resolved => 'Resolved',
        DemoGrievanceStatus.needsInformation => 'Needs information',
      };
}

class DemoGrievance {
  const DemoGrievance({
    required this.reference,
    required this.title,
    required this.category,
    required this.description,
    required this.status,
    required this.submittedAt,
    required this.updatedAt,
  });

  final String reference;
  final String title;
  final String category;
  final String description;
  final DemoGrievanceStatus status;
  final DateTime submittedAt;
  final DateTime updatedAt;
}

class DemoGrievanceActivity {
  const DemoGrievanceActivity({
    required this.reference,
    required this.title,
    required this.description,
    required this.occurredAt,
  });

  final String reference;
  final String title;
  final String description;
  final DateTime occurredAt;
}

class DemoGrievanceStore extends ChangeNotifier {
  DemoGrievanceStore() {
    final now = DateTime.now();
    _grievances = [
      _sample(
        reference: 'DEMO-1048',
        title: 'Streetlight repair',
        category: 'Public infrastructure',
        description: 'A streetlight is not working near the park.',
        status: DemoGrievanceStatus.inReview,
        submittedAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      _sample(
        reference: 'DEMO-1047',
        title: 'Water supply interruption',
        category: 'Water services',
        description: 'Water service was interrupted in the neighborhood.',
        status: DemoGrievanceStatus.resolved,
        submittedAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      _sample(
        reference: 'DEMO-1046',
        title: 'Waste collection delay',
        category: 'Sanitation',
        description: 'Scheduled waste collection was missed.',
        status: DemoGrievanceStatus.needsInformation,
        submittedAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      _sample(
        reference: 'DEMO-1045',
        title: 'Road surface issue',
        category: 'Roads and transport',
        description: 'A damaged road surface needs inspection.',
        status: DemoGrievanceStatus.submitted,
        submittedAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    ];
    _activities = [
      for (final grievance in _grievances)
        DemoGrievanceActivity(
          reference: grievance.reference,
          title: grievance.title,
          description: grievance.status == DemoGrievanceStatus.submitted
              ? 'Grievance submitted'
              : 'Status changed to ${grievance.status.label}',
          occurredAt: grievance.updatedAt,
        ),
    ];
  }

  late final List<DemoGrievance> _grievances;
  late final List<DemoGrievanceActivity> _activities;
  int _nextReference = 1049;

  List<DemoGrievance> get grievances {
    final sorted = [..._grievances]
      ..sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
    return List.unmodifiable(sorted);
  }

  List<DemoGrievanceActivity> get recentActivities {
    final sorted = [..._activities]
      ..sort((left, right) => right.occurredAt.compareTo(left.occurredAt));
    return List.unmodifiable(sorted.take(5));
  }

  int get totalCount => _grievances.length;

  int countFor(DemoGrievanceStatus status) {
    return _grievances.where((grievance) => grievance.status == status).length;
  }

  DemoGrievance? findByReference(String reference) {
    final normalized = reference.trim().toUpperCase();
    for (final grievance in _grievances) {
      if (grievance.reference == normalized) {
        return grievance;
      }
    }
    return null;
  }

  DemoGrievance submit({
    required String title,
    required String category,
    required String description,
  }) {
    final now = DateTime.now();
    final grievance = DemoGrievance(
      reference: 'DEMO-${_nextReference++}',
      title: title.trim(),
      category: category,
      description: description.trim(),
      status: DemoGrievanceStatus.submitted,
      submittedAt: now,
      updatedAt: now,
    );
    _grievances.add(grievance);
    _activities.add(
      DemoGrievanceActivity(
        reference: grievance.reference,
        title: grievance.title,
        description: 'Grievance submitted in this demo',
        occurredAt: now,
      ),
    );
    notifyListeners();
    return grievance;
  }

  DemoGrievance _sample({
    required String reference,
    required String title,
    required String category,
    required String description,
    required DemoGrievanceStatus status,
    required DateTime submittedAt,
    required DateTime updatedAt,
  }) {
    return DemoGrievance(
      reference: reference,
      title: title,
      category: category,
      description: description,
      status: status,
      submittedAt: submittedAt,
      updatedAt: updatedAt,
    );
  }
}
