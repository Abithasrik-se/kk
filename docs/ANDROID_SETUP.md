# Android setup
1. Install Flutter 3.22+, Android Studio, Android SDK 34+, JDK 17.
2. `./tools/setup.sh` (creates `android/`, copies Kotlin + manifest from `native_overlay`).
3. Permissions used: POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, FOREGROUND_SERVICE(+_SPECIAL_USE), SCHEDULE_EXACT_ALARM.
   None for location, contacts, camera, microphone.
4. Device testing: enable USB debugging; use a real phone. Check battery: Settings > Apps > Kudukudupukaaran > Battery > Unrestricted.
5. Verify unlock detection: set threshold 3 h (temporarily lower in code for a quick test), lock phone, wait, unlock;
   `adb logcat -s KK`. Record device, Android version, permission and battery state in TESTING.md.
