import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

typedef Reminder = ({DateTime at, String title, String body});

/// Reminders this phone shows by itself, also while the app is closed.
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Future<void> _last = Future.value();

  Future<void> _prepare() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Asked for when the user turns reminders on
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// False when the user does not allow notifications.
  Future<bool> requestPermission() async {
    await _prepare();
    final allowed = defaultTargetPlatform == TargetPlatform.iOS
        ? await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, sound: true)
        : await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
    return allowed ?? false;
  }

  /// Drops all earlier reminders and sets [reminders]. Calls run one after
  /// another, so two quick changes cannot mix.
  Future<void> replaceAll(List<Reminder> reminders) =>
      _last = _last.catchError((_) {}).then((_) => _replaceAll(reminders));

  Future<void> _replaceAll(List<Reminder> reminders) async {
    await _prepare();
    await _plugin.cancelAllPendingNotifications();
    for (final (index, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: index,
        title: reminder.title,
        body: reminder.body,
        // A fixed moment, so the time zone database is not needed
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            appTexts.reminders,
            channelDescription: appTexts.remindersChannelHint,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        // Exact alarms need a permission the user would have to look up
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

final reminderServiceProvider = Provider((_) => ReminderService());
