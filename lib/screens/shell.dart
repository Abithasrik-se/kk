import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../store.dart';
import '../theme.dart';
import 'home.dart';
import 'settings.dart';
import 'thoughts.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> with WidgetsBindingObserver {
  int _i = 0;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) { final a = ref.read(appProvider); a.reload(); a.native('apply'); }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(appProvider).t;
    final wide = MediaQuery.of(context).size.width >= 840;
    final items = [
      (LucideIcons.sunrise, t('Home', 'முகப்பு')),
      (LucideIcons.bookOpen, t('Thoughts', 'எண்ணங்கள்')),
      (LucideIcons.settings, t('Settings', 'அமைப்புகள்')),
    ];
    final body = AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
        child: KeyedSubtree(key: ValueKey(_i), child: [const HomeScreen(), const ThoughtsScreen(), const SettingsScreen()][_i]));
    if (wide) {
      return Scaffold(body: Row(children: [
        NavigationRail(
            selectedIndex: _i, onDestinationSelected: (i) => setState(() => _i = i), labelType: NavigationRailLabelType.all,
            leading: const Padding(padding: EdgeInsets.only(top: 16, bottom: 8), child: Icon(LucideIcons.sunrise, color: KK.coral, size: 30)),
            destinations: [for (final e in items) NavigationRailDestination(icon: Icon(e.$1), label: Text(e.$2))]),
        VerticalDivider(width: 1, color: context.line),
        Expanded(child: body),
      ]));
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
          selectedIndex: _i, onDestinationSelected: (i) => setState(() => _i = i),
          destinations: [for (final e in items) NavigationDestination(icon: Icon(e.$1, size: 22), label: e.$2)]),
    );
  }
}
