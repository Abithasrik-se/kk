# Notification engine

**Unlock mode (Android only).** `UnlockService` (foreground, low-importance ongoing notification) registers a receiver for
`ACTION_SCREEN_OFF` and `ACTION_USER_PRESENT` (cannot be manifest-declared on Android 8+). On screen-off we store a timestamp.
On unlock: eligible if (now - lastScreenOff) >= inactivity threshold (default 6 h), local hour is in the window
(default 04:00–11:00; outside it the configurable fallback is `skip` by default or `deliver`), and nothing was delivered today.
No polling, no accessibility service.

**Scheduled mode.** `AlarmManager` exact alarm if permitted (else inexact), re-armed daily by `AlarmReceiver`.

**Re-arming.** `BootReceiver`: boot, app update, time/timezone/date change -> `Engine.apply()`. App resume also calls apply.

**State.** Flutter writes `flutter.kk_settings`; the engine writes `flutter.kk_history` and `flutter.kk_last_date`
(yyyy-MM-dd, local) in the same SharedPreferences file. History is capped at 500.

**Limitations (do not promise otherwise).** Force-stop disables all receivers/alarms until the user opens the app;
OEM battery managers may kill the service; first unlock after reboot is ignored; Android 14+ FGS rules and Play policy
for `specialUse` apply; if the user's phone was never idle >= threshold, no message that day.
**iOS** has no public unlock API: scheduled local notifications only (next 14 days pre-scheduled, refilled on app open).
