import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'selector.dart';
import 'store.dart';
import 'app_platform.dart';

/// iOS has no public API for "first unlock", so iOS always uses scheduled local
/// notifications. We pre-schedule the next 14 mornings with distinct messages
/// and refill whenever the app is opened. Delivered messages are not written to
/// History on iOS (the OS delivers them without running our code).
class IosScheduler {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _init = false;

  static Future<void> _ensure() async {
    if (_init) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(
        tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    await _p.initialize(const InitializationSettings(
        iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false)));
    _init = true;
  }

  static const _details = NotificationDetails(iOS: DarwinNotificationDetails());

  static Future<void> reschedule(AppState a) async {
    if (!isIOSPlatform) return;
    await _ensure();
    await _p.cancelAll();
    if (!a.s.enabled || !a.s.onboarded) return;
    final now = tz.TZDateTime.now(tz.local);
    final used = <int>[];
    for (var i = 0; i < 14; i++) {
      final d = now.add(Duration(days: i));
      final when =
          tz.TZDateTime(tz.local, d.year, d.month, d.day, a.s.hour, a.s.minute);
      if (when.isBefore(now)) continue;
      final m = pickMessage(a.all, a.s, a.history, extraExclude: used);
      if (m == null) return;
      used.add(m.id);
      await _p.zonedSchedule(i, greetingTitle(a.s), m.text, when, _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime);
    }
  }

  static Future<void> preview(AppState a) async {
    await _ensure();
    final m = pickMessage(a.all, a.s, a.history);
    if (m != null) await _p.show(9999, greetingTitle(a.s), m.text, _details);
  }
}
