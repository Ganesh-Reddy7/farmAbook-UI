import 'package:farmabook/core/notifications/reminder_service.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/loan/models/lent_loan_dto.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:intl/intl.dart';

/// iPhones keep at most 64 waiting notifications.
const _most = 50;

/// Loans: at 9 in the morning, a week before they mature and on the day.
/// Jobs: one hour before they start. The nearest come first.
List<Reminder> planReminders({
  Iterable<LentLoanDTO> loans = const [],
  Iterable<TractorJob> jobs = const [],
  required DateTime now,
}) {
  final reminders = <Reminder>[];
  for (final loan in loans) {
    final date = loan.maturesOn;
    if (loan.closed || date == null) continue;
    final whose = loan.lent
        ? 'The loan you gave ${loan.name}'
        : 'Your loan from ${loan.name}';
    reminders
      ..add((
        at: DateTime(date.year, date.month, date.day - 7, 9),
        title: 'Loan matures in a week',
        body: '$whose matures on ${formatDate(date)}',
      ))
      ..add((
        at: DateTime(date.year, date.month, date.day, 9),
        title: 'Loan matures today',
        body: '$whose matures today',
      ));
  }
  for (final job in jobs) {
    final when = job.when;
    if (job.status != JobStatus.pending || when == null) continue;
    reminders.add((
      at: when.subtract(const Duration(hours: 1)),
      title: 'Tractor job in an hour',
      body: '${job.type} for ${job.client} at ${DateFormat.jm().format(when)}',
    ));
  }
  return (reminders.where((r) => r.at.isAfter(now)).toList()
        ..sort((a, b) => a.at.compareTo(b.at)))
      .take(_most)
      .toList();
}
