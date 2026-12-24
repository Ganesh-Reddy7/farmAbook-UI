import 'package:farmabook/core/l10n/texts.dart';

import 'tractor_labels.dart';

enum JobStatus {
  pending('PENDING'),
  running('IN_PROGRESS'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const JobStatus(this.code);

  final String code;

  String label(AppTexts texts) => switch (this) {
        pending => texts.jobPending,
        running => texts.jobRunning,
        completed => texts.jobCompleted,
        cancelled => texts.jobCancelled,
      };
}

/// A planned piece of tractor work (the backend calls it a schedule).
class TractorJob {
  const TractorJob({
    required this.id,
    required this.type,
    required this.client,
    required this.status,
    required this.acres,
    required this.expectedCost,
    this.when,
    this.startedAt,
  });

  final int id;
  final String type;
  final String client;
  final JobStatus status;
  final double acres;
  final double expectedCost;
  final DateTime? when;

  /// Only known while the job is running.
  final DateTime? startedAt;

  factory TractorJob.fromJson(Map<String, dynamic> json) {
    final elapsed = json['elapsedSeconds'] as num?;
    return TractorJob(
      id: json['id'],
      type: json['jobType'] ?? appTexts.work,
      client: clientLabel(
          json['clientDisplayName'] ?? appTexts.unknownClient),
      status: JobStatus.values.firstWhere((s) => s.code == json['status'],
          orElse: () => JobStatus.pending),
      acres: (json['areaInAcres'] as num? ?? 0).toDouble(),
      expectedCost: (json['expectedJobCost'] as num? ?? 0).toDouble(),
      when: DateTime.tryParse(json['scheduleDateTime'] ?? ''),
      // Counted by the server, so a different clock or time zone does not matter
      startedAt: elapsed == null
          ? null
          : DateTime.now().subtract(Duration(seconds: elapsed.toInt())),
    );
  }
}
