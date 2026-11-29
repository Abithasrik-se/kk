# Honest status

## Implemented (written, not yet compiled)
Splash, onboarding (welcome, language, name, preference, mode, permissions), Home, Thoughts (browse, search, category
filter, favourites, history, copy, share), Settings (all listed options), About, light/dark/system theme, Tamil/English UI,
original logo painter, balanced message selection (Dart + Kotlin mirrors), Android engine (first-unlock via foreground
service + dynamic receiver, scheduled alarms, boot/timezone/update re-arming, once-per-day dedupe, history write-back),
iOS 14-day scheduled notifications, unit tests, docs.

## NOT verified
- Nothing has been built with Flutter/Gradle or run on a device. Expect small compile fixes (plugin API versions).
- First-unlock delivery has not been tested on any Android version/OEM. Do not promise delivery until Phase-1 device
  testing (see TESTING.md matrix) is done.

## Known limitations / gaps vs. the brief
- Message library: 32 English + 28 Tamil (all spec samples + extras). Needs ~120 more each, plus native-speaker Tamil review.
  (Spec Tamil #10 was made gender-neutral.)
- State storage is SharedPreferences (not Drift) so the native engine can read it directly. Localisation is inline
  EN/TA strings, not ARB files. Riverpod is used for state.
- Fonts are not bundled (system fonts; Android has Noto Sans Tamil). Bundle Manrope/Noto Sans Tamil for production.
- No final launcher icon/notification small icon; the launcher icon is used (replace with a monochrome glyph).
- Unlock mode: first unlock after a reboot is not counted; force-stopped apps get no broadcasts until reopened;
  aggressive OEMs (Xiaomi, Oppo, Vivo, Huawei, Samsung "sleeping apps") may kill the service.
- The always-on foreground service uses `specialUse`; Google Play may require a policy declaration and review.
  Prepare scheduled mode as the guaranteed fallback.
- iOS: scheduled only; delivered messages are not added to History.
