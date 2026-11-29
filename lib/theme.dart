import 'package:flutter/material.dart';

/// "Dawn" palette: warm sunrise coral on soft cream (light) and plum-night (dark).
class KK {
  static const coral = Color(0xFFFF7A59);
  static const coralDeep = Color(0xFFE5532F);
  static const peach = Color(0xFFFFB38A);
  static const sand = Color(0xFFFFE8D2);
  static const cream = Color(0xFFFFF8F1);
  static const ink = Color(0xFF1F2430);
  static const inkDark = Color(0xFFF6EFE8);
  static const plum = Color(0xFF3A2A4D);
  static const night = Color(0xFF14121C);
  static const nightCard = Color(0xFF1E1B29);
  static const teal = Color(0xFF2A9D8F);
}

extension KKX on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => dark ? KK.night : KK.cream;
  Color get card => dark ? KK.nightCard : Colors.white;
  Color get ink => dark ? KK.inkDark : KK.ink;
  Color get muted => dark ? const Color(0xFFA7A0B3) : const Color(0xFF7A7484);
  Color get line => dark ? const Color(0xFF2C2839) : const Color(0xFFF0E4D8);
  Color get onHero => dark ? Colors.white : KK.ink;
  LinearGradient get hero => dark
      ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [KK.plum, Color(0xFF8A3F5C), Color(0xFFE5704F)])
      : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF9A76), Color(0xFFFFC38F), Color(0xFFFFE3C2)]);
}

// Fonts: system fallback (Android ships Noto Sans Tamil). Bundle Manrope /
// Noto Sans Tamil under assets/fonts and set fontFamily here for production.
ThemeData buildTheme(Brightness b) {
  final d = b == Brightness.dark;
  final bg = d ? KK.night : KK.cream;
  final ink = d ? KK.inkDark : KK.ink;
  final scheme = ColorScheme.fromSeed(seedColor: KK.coral, brightness: b).copyWith(
      primary: d ? KK.coral : KK.coralDeep, onPrimary: d ? KK.night : Colors.white,
      surface: d ? KK.nightCard : Colors.white, onSurface: ink);
  final base = d ? Typography.material2021().white : Typography.material2021().black;
  return ThemeData(
    useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: bg,
    textTheme: base.apply(bodyColor: ink, displayColor: ink),
    appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: ink, elevation: 0, scrolledUnderElevation: 0),
    navigationBarTheme: NavigationBarThemeData(
        backgroundColor: d ? KK.nightCard : Colors.white, indicatorColor: KK.coral.withOpacity(.2), surfaceTintColor: Colors.transparent),
    navigationRailTheme: NavigationRailThemeData(
        backgroundColor: d ? KK.nightCard : Colors.white, indicatorColor: KK.coral.withOpacity(.2)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 50), shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w700))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), shape: const StadiumBorder(), side: BorderSide(color: d ? const Color(0xFF3A3548) : const Color(0xFFE8D6C4)))),
    inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: d ? KK.night : KK.sand.withOpacity(.45),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
    dividerColor: d ? const Color(0xFF2C2839) : const Color(0xFFF0E4D8),
  );
}
