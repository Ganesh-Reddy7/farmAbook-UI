import 'package:farmabook/core/notifications/reminder_service.dart';
import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/loan/providers/interest_calculator_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Forgets the user on this phone. The next user gets neither the reminders
/// nor the app lock of this one; the theme stays.
Future<void> signOut(WidgetRef ref) async {
  final settings = ref.read(appSettingsProvider);
  final notifier = ref.read(appSettingsProvider.notifier);
  final reminders = ref.read(reminderServiceProvider);
  // Everything else is dropped with its screens
  ref.invalidate(interestCalculatorProvider);
  await SessionManager.clear();
  notifier
    ..setAppLock(false)
    ..setHideAmounts(false)
    ..setReminders(loans: false, jobs: false);
  if (!settings.loanReminders && !settings.jobReminders) return;
  try {
    await reminders.replaceAll(const []);
  } catch (_) {
    // Signing out must work even if the phone refuses this
  }
}
