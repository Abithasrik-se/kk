# Testing
Automated: `flutter test` (library duplicates, rotation, category balance, settings round-trip). Add widget tests for Tamil/English,
font scale 2.0, dark theme, small screens.
Physical-device matrix (fill in; "implemented" != "verified"):
| Device | Android | Notif perm | Battery | Process state | Unlock mode | Scheduled | Notes |
|---|---|---|---|---|---|---|---|
Cases: first unlock, scheduled, duplicate same day, permission denied/restored, reboot, app update, swipe-away, force-stop,
timezone change, date rollover, airplane mode, language change, 30-day rotation.
