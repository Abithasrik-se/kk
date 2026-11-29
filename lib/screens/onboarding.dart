import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logo.dart';
import '../app_platform.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'permission_panel.dart';
import 'shell.dart';

class Onboarding extends ConsumerStatefulWidget {
  const Onboarding({super.key});
  @override
  ConsumerState<Onboarding> createState() => _OnbState();
}

class _OnbState extends ConsumerState<Onboarding> {
  final _pc = PageController();
  final _name = TextEditingController();
  int _i = 0;
  static const _n = 6;

  void _go(int d) {
    final to = _i + d;
    if (to < 0) return;
    if (to >= _n) {
      ref.read(appProvider).update((s) {
        s.onboarded = true;
        s.name = _name.text.trim();
      }).then((_) {
        if (mounted)
          Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const Shell()));
      });
    } else {
      _pc.animateToPage(to,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic);
    }
  }

  Widget _page(String title, String? sub, Widget body, {Widget? top}) =>
      Constrained(
          max: 560,
          child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              children: [
                if (top != null) Center(child: top),
                Text(title,
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.25))
                    .fx(context),
                if (sub != null)
                  Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(sub,
                              style: TextStyle(
                                  fontSize: 16,
                                  height: 1.55,
                                  color: context.muted)))
                      .fx(context, delay: 80),
                const SizedBox(height: 24),
                body.fx(context, delay: 160),
              ]));

  Widget _choice(bool sel, IconData icon, String title, String sub,
          VoidCallback onTap) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: KCard(
              onTap: onTap,
              borderColor: sel ? KK.coral : null,
              child: Row(children: [
                IconBadge(icon, color: sel ? KK.coral : context.muted),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      if (sub.isNotEmpty)
                        Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(sub,
                                style: TextStyle(
                                    color: context.muted, height: 1.4))),
                    ])),
                AnimatedOpacity(
                    opacity: sel ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child:
                        const Icon(LucideIcons.checkCircle, color: KK.coral)),
              ])));

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final t = a.t;
    final two = (int n) => n.toString().padLeft(2, '0');
    final prefs = [
      ('poetic', LucideIcons.feather, t('A little poetry', 'கொஞ்சம் கவிதை')),
      (
        'motivational',
        LucideIcons.flame,
        t('A little motivation', 'கொஞ்சம் ஊக்கம்')
      ),
      ('wisdom', LucideIcons.lightbulb, t('A little wisdom', 'கொஞ்சம் ஞானம்')),
      ('warm', LucideIcons.heart, t('A little warmth', 'கொஞ்சம் அன்பு')),
      ('calm', LucideIcons.leaf, t('A little calm', 'கொஞ்சம் அமைதி')),
      (
        'mix',
        LucideIcons.sparkles,
        t('Surprise me with everything', 'எல்லாமும் கலந்து தாருங்கள்')
      ),
    ];
    final pages = <Widget>[
      _page(
          t('Some mornings need more than an alarm.',
              'சில காலைகளுக்கு அலாரத்தை விட அதிகம் தேவை...'),
          t('They need a little hope, a little courage, and a reminder that beautiful things are still possible.',
              'கொஞ்சம் நம்பிக்கை, கொஞ்சம் அன்பு, ஒரு அழகான வார்த்தை.'),
          const SizedBox.shrink(),
          top: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 28),
              width: double.infinity,
              height: 230,
              decoration: BoxDecoration(
                  gradient: context.hero,
                  borderRadius: BorderRadius.circular(36)),
              child: Center(child: KKLogo(size: 170, drum: context.onHero)))),
      _page(
          t('Choose your language', 'மொழியைத் தேர்ந்தெடுக்கவும்'),
          null,
          Column(children: [
            _choice(
                a.s.lang == 'en',
                LucideIcons.languages,
                'English',
                'Good morning. May today be gentle with your heart.',
                () => a.update((s) => s.lang = 'en')),
            _choice(
                a.s.lang == 'ta',
                LucideIcons.languages,
                'தமிழ்',
                'இனிய காலை வணக்கம். இன்றைய நாள் உன் மனதிற்கு நிம்மதி தரட்டும்.',
                () => a.update((s) => s.lang = 'ta')),
          ])),
      _page(
          t("Let's make this feel a little more like yours.",
              'இதை உங்களுக்கே உரியதாக்குவோம்.'),
          t('What should we call you? (optional)',
              'உங்களை எப்படி அழைக்கலாம்? (விருப்பம்)'),
          TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                  hintText: t('Your name', 'உங்கள் பெயர்'),
                  prefixIcon: const Icon(LucideIcons.user, size: 20)))),
      _page(
          t('What kind of mornings do you love?',
              'எப்படிப்பட்ட காலைகளை விரும்புகிறீர்கள்?'),
          t('Optional. You can change this anytime.',
              'விருப்பம். எப்போதும் மாற்றலாம்.'),
          Column(children: [
            for (final e in prefs)
              _choice(a.s.pref == e.$1, e.$2, e.$3, '',
                  () => a.update((s) => s.pref = e.$1))
          ])),
      _page(
          t('When should your little morning message arrive?',
              'காலை செய்தி எப்போது வர வேண்டும்?'),
          null,
          Column(children: [
            if (isAndroidPlatform)
              _choice(
                  a.s.mode == 'unlock',
                  LucideIcons.unlock,
                  t('The first time I wake my phone',
                      'நான் போனை முதலில் எழுப்பும்போது'),
                  t('Arrives when you unlock after your night\'s rest. Recommended. Some phone brands may limit it.',
                      'இரவு ஓய்வுக்குப் பின் அன்லாக் செய்யும்போது வரும். பரிந்துரைக்கப்படுகிறது; சில போன்களில் வரம்பு இருக்கலாம்.'),
                  () => a.update((s) => s.mode = 'unlock')),
            _choice(
                a.s.mode == 'scheduled' || !isAndroidPlatform,
                LucideIcons.alarmClock,
                t('At a time I choose', 'நான் தேர்ந்த நேரத்தில்'),
                t('Most reliable. Arrives at ${two(a.s.hour)}:${two(a.s.minute)}.',
                    'மிகவும் நம்பகமானது. ${two(a.s.hour)}:${two(a.s.minute)} மணிக்கு வரும்.'),
                () async {
              await a.update((s) => s.mode = 'scheduled');
              if (!mounted) return;
              final p = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: a.s.hour, minute: a.s.minute));
              if (p != null)
                a.update((s) {
                  s.hour = p.hour;
                  s.minute = p.minute;
                });
            }),
          ])),
      _page(
          t('One last step', 'கடைசி படி'),
          t('We only ask for what is needed to deliver your message.',
              'செய்தியை அனுப்ப தேவையானதை மட்டுமே கேட்கிறோம்.'),
          const PermissionPanel()),
    ];
    return Scaffold(
      body: SafeArea(
          child: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
            child: Row(children: [
              for (var k = 0; k < _n; k++)
                Expanded(
                    child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 5,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                            color: k <= _i ? KK.coral : context.line,
                            borderRadius: BorderRadius.circular(3)))),
            ])),
        Expanded(
            child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _i = i),
                children: pages)),
        Constrained(
            max: 560,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Row(children: [
                  if (_i > 0)
                    IconButton.outlined(
                        onPressed: () => _go(-1),
                        icon: const Icon(LucideIcons.arrowLeft, size: 20)),
                  if (_i > 0) const SizedBox(width: 12),
                  Expanded(
                      child: FilledButton(
                          onPressed: () => _go(1),
                          child: Text(_i == 0
                              ? t("Let's Begin", 'தொடங்குவோம்')
                              : _i == _n - 1
                                  ? t('Finish', 'முடி')
                                  : t('Continue', 'தொடர்')))),
                ]))),
      ])),
    );
  }
}
