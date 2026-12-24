import 'package:farmabook/core/notifications/reminder_service.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/loan/models/lent_loan_dto.dart';
import 'package:farmabook/features/loan/providers/loan_providers.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reminder_plan.dart';

/// Sets the reminders again whenever loans, jobs or the switches change. Kept
/// alive by the main screen. Does nothing while both switches are off.
final reminderSyncProvider = FutureProvider.autoDispose<void>((ref) async {
  final (forLoans, forJobs) = ref.watch(appSettingsProvider
      .select((settings) => (settings.loanReminders, settings.jobReminders)));
  if (!forLoans && !forJobs) return;
  // The texts are fixed when a reminder is set
  ref.watch(appSettingsProvider.select((settings) => settings.language));
  final loans = forLoans ? ref.watch(loansProvider.future) : null;
  final jobs = forJobs ? ref.watch(tractorJobsProvider.future) : null;
  // If either cannot load, the reminders set earlier stay as they are
  final loaded = await Future.wait<List<Object>>([
    if (loans != null) loans,
    if (jobs != null) jobs,
  ]);
  await ref.watch(reminderServiceProvider).replaceAll(planReminders(
        loans: loaded.expand((list) => list).whereType<LentLoanDTO>(),
        jobs: loaded.expand((list) => list).whereType<TractorJob>(),
        now: DateTime.now(),
      ));
});
