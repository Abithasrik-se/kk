import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/splash.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KKApp()));
}

class KKApp extends ConsumerStatefulWidget {
  const KKApp({super.key});
  @override
  ConsumerState<KKApp> createState() => _KKAppState();
}

class _KKAppState extends ConsumerState<KKApp> {
  late final Future<void> _init = ref.read(appProvider).init();
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    return MaterialApp(
      title: 'Kudukudupukaaran',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: a.ready ? a.themeMode : ThemeMode.system,
      locale: Locale(a.ready ? a.s.lang : 'en'),
      supportedLocales: const [Locale('en'), Locale('ta')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      home: FutureBuilder(future: _init, builder: (_, snap) => SplashScreen(ready: snap.connectionState == ConnectionState.done)),
    );
  }
}
