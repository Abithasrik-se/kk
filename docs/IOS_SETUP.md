# iOS setup
Xcode 15+, `flutter create` generated `ios/`. Open `ios/Runner.xcworkspace`, set Team and bundle id. Notification permission is
requested by `permission_handler` (add `PERMISSION_NOTIFICATIONS=1` macro in Podfile `GCC_PREPROCESSOR_DEFINITIONS`).
iOS can only schedule local notifications at a chosen time; first-unlock detection is impossible with public APIs.
