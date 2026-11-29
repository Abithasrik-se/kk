import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logo.dart';
import '../store.dart';
import '../theme.dart';
import 'onboarding.dart';
import 'shell.dart';

class SplashScreen extends ConsumerStatefulWidget {
  final bool ready;
  const SplashScreen({super.key, required this.ready});
  @override
  ConsumerState<SplashScreen> createState() => _SplashState();
}

class _SplashState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  bool _done = false, _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) _c.value = 1;
    _c.forward().whenComplete(() { _done = true; _go(); });
  }

  @override
  void didUpdateWidget(covariant SplashScreen old) { super.didUpdateWidget(old); _go(); }

  void _go() {
    if (!_done || !widget.ready || !mounted) return;
    final a = ref.read(appProvider);
    Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => a.s.onboarded ? const Shell() : const Onboarding(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child)));
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ta = widget.ready && ref.read(appProvider).s.lang == 'ta';
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: BoxDecoration(gradient: context.hero),
        child: SafeArea(child: Center(child: AnimatedBuilder(animation: _c, builder: (_, __) {
          final p = Curves.easeOutCubic.transform(_c.value);
          return Column(mainAxisSize: MainAxisSize.min, children: [
            KKLogo(size: 150, progress: p, drum: context.onHero),
            const SizedBox(height: 18),
            Opacity(opacity: p, child: Transform.translate(offset: Offset(0, 14 * (1 - p)), child: Column(children: [
              Text('Kudukudupukaaran', style: TextStyle(color: context.onHero, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: .5)),
              const SizedBox(height: 8),
              Text(ta ? 'ஒரு நல்ல வார்த்தை... ஒரு புதிய தொடக்கம்.' : 'A little hope for every new morning.',
                  style: TextStyle(color: context.onHero.withOpacity(.8), fontSize: 15)),
            ]))),
          ]);
        }))),
      ),
    );
  }
}
