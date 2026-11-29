# Build and deploy
```bash
flutter pub get && flutter test
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
flutter build ipa            # macOS only
```
Signing: create a keystore (`keytool -genkey -v -keystore ~/kk.jks -keyalg RSA -keysize 2048 -validity 10000 -alias kk`),
put credentials in `android/key.properties` (git-ignored) and reference it from `android/app/build.gradle`. Never commit it.
Play Store: upload the AAB, complete Data safety (no data collected), and the foreground-service `specialUse` declaration.
iOS: archive in Xcode, upload to App Store Connect, distribute via TestFlight.
