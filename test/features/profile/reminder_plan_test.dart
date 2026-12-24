import 'package:farmabook/features/loan/models/lent_loan_dto.dart';
import 'package:farmabook/features/profile/models/reminder_plan.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 25, 10);

  LentLoanDTO loan(String? matures, {bool lent = true, bool closed = false}) =>
      LentLoanDTO(
          source: 'Ravi',
          isGiven: lent,
          isClosed: closed,
          nextMaturityDate: matures);

  TractorJob job(DateTime? when, {JobStatus status = JobStatus.pending}) =>
      TractorJob(
          id: 1,
          type: 'Ploughing',
          client: 'Ramesh',
          status: status,
          acres: 1,
          expectedCost: 1,
          when: when);

  test('a loan is announced a week before and on the day, at nine', () {
    final plan = planReminders(loans: [loan('2027-01-05')], now: now);
    expect(plan.map((r) => r.at),
        [DateTime(2026, 12, 29, 9), DateTime(2027, 1, 5, 9)]);
    expect(plan.first.body,
        'The loan you gave Ravi matures on 5 Jan 2027');
    expect(
        planReminders(loans: [loan('2027-01-05', lent: false)], now: now)
            .last
            .body,
        'Your loan from Ravi matures today');
  });

  test('past moments, closed loans and loans without a date are left out', () {
    expect(
        planReminders(loans: [
          loan('2026-12-25'), // nine o'clock has passed
          loan('2027-01-05', closed: true),
          loan(null),
        ], now: now),
        isEmpty);
    expect(planReminders(loans: [loan('2026-12-28')], now: now),
        hasLength(1)); // the week before has passed
  });

  test('only planned jobs are announced, one hour before', () {
    final when = DateTime(2026, 12, 25, 15);
    final plan = planReminders(jobs: [
      job(when),
      job(when, status: JobStatus.cancelled),
      job(when, status: JobStatus.running),
      job(null),
      job(DateTime(2026, 12, 25, 10, 30)), // starts in half an hour
    ], now: now);
    expect(plan.single.at, DateTime(2026, 12, 25, 14));
    expect(plan.single.body, startsWith('Ploughing for Ramesh at 3:00'));
  });

  test('keeps the nearest when there are very many', () {
    final plan = planReminders(jobs: [
      for (var day = 100; day > 0; day--) job(now.add(Duration(days: day))),
    ], now: now);
    expect(plan, hasLength(50));
    expect(plan.first.at, now.add(const Duration(hours: 23)));
  });
}
