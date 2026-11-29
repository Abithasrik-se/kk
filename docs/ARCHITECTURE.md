# Architecture
`lib/store.dart` (Riverpod ChangeNotifier) owns settings/favourites/history in SharedPreferences. `selector.dart` is pure logic
(unit-tested). `screens/` is UI only. `native_overlay/android` is the UI-independent engine reading the same prefs and the bundled
`messages.json`. Flutter <-> native channel `kk/engine`: apply, status, preview, openExactAlarmSettings, openBatterySettings.
