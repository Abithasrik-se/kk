import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app_platform.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'about.dart';
import 'permission_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _hr(int h) {
    final x = h % 24;
    final p = x < 12 ? 'AM' : 'PM';
    final v = x % 12 == 0 ? 12 : x % 12;
    return h == 24 ? '12 AM' : '$v $p';
  }

  Future<void> _confirm(BuildContext c, AppState a, IconData icon, String title,
      String msg, String action, Future<void> Function() go,
      {bool danger = false}) async {
    final ok = await showModalBottomSheet<bool>(
        context: c,
        showDragHandle: true,
        backgroundColor: c.card,
        builder: (_) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  IconBadge(icon,
                      color: danger ? KK.coralDeep : KK.coral, size: 56),
                  const SizedBox(height: 14),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(msg,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.muted, height: 1.5)),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: Text(a.t('Cancel', 'ரத்து')))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: FilledButton(
                            style: danger
                                ? FilledButton.styleFrom(
                                    backgroundColor: KK.coralDeep,
                                    foregroundColor: Colors.white)
                                : null,
                            onPressed: () => Navigator.pop(c, true),
                            child: Text(action))),
                  ]),
                ]))));
    if (ok == true) await go();
  }

  Future<void> _editName(BuildContext context, AppState a) async {
    final c = TextEditingController(text: a.s.name);
    final r = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: context.card,
        builder: (_) => Padding(
            padding: EdgeInsets.fromLTRB(
                24, 4, 24, 20 + MediaQuery.of(context).viewInsets.bottom),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      a.t('What should we call you?',
                          'உங்களை எப்படி அழைக்கலாம்?'),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  TextField(
                      controller: c,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                          hintText: a.t('Your name', 'உங்கள் பெயர்'),
                          prefixIcon: const Icon(LucideIcons.user, size: 20))),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, ''),
                            child: Text(a.t('Remove', 'நீக்கு')))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: FilledButton(
                            onPressed: () =>
                                Navigator.pop(context, c.text.trim()),
                            child: Text(a.t('Save', 'சேமி')))),
                  ]),
                ])));
    if (r != null) a.update((x) => x.name = r);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    final s = a.s;
    final t = a.t;
    final android = isAndroidPlatform;
    final two = (int n) => n.toString().padLeft(2, '0');
    final prefs = [
      ('mix', LucideIcons.sparkles, t('Mix', 'கலவை')),
      ('poetic', LucideIcons.feather, t('Poetic', 'கவிதை')),
      ('warm', LucideIcons.heart, t('Warm', 'அன்பு')),
      ('motivational', LucideIcons.flame, t('Motivating', 'ஊக்கம்')),
      ('calm', LucideIcons.leaf, t('Peaceful', 'அமைதி')),
      ('wisdom', LucideIcons.lightbulb, t('Wisdom', 'ஞானம்')),
    ];
    Widget modeCard(String mode, IconData icon, String title, String sub) =>
        KCard(
            onTap: () => a.update((x) => x.mode = mode),
            borderColor: s.mode == mode ? KK.coral : null,
            child: Row(children: [
              IconBadge(icon, color: s.mode == mode ? KK.coral : context.muted),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 3),
                    Text(sub,
                        style: TextStyle(
                            color: context.muted, fontSize: 13.5, height: 1.4)),
                  ])),
              Icon(
                  s.mode == mode ? LucideIcons.checkCircle : LucideIcons.circle,
                  color: s.mode == mode ? KK.coral : context.line),
            ]));
    Widget themeCard(String v, IconData icon, String label) => Expanded(
        child: KCard(
            onTap: () => a.update((x) => x.theme = v),
            borderColor: s.theme == v ? KK.coral : null,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(children: [
              Icon(icon, color: s.theme == v ? KK.coral : context.muted),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: s.theme == v ? context.ink : context.muted))
            ])));

    return SafeArea(
        child: Constrained(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 0, 14),
              child: Text(t('Settings', 'அமைப்புகள்'),
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w800))),

          // Profile
          KCard(
              gradient: context.hero,
              radius: 28,
              onTap: () => _editName(context, a),
              child: Row(children: [
                CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withOpacity(.55),
                    child: s.name.isEmpty
                        ? Icon(LucideIcons.user, color: KK.ink)
                        : Text(s.name.characters.first.toUpperCase(),
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: KK.ink))),
                const SizedBox(width: 16),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                          s.name.isEmpty
                              ? t('Add your name', 'பெயரைச் சேர்க்கவும்')
                              : s.name,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: context.onHero)),
                      const SizedBox(height: 3),
                      Text(t('Tap to edit', 'மாற்ற தொடவும்'),
                          style: TextStyle(
                              color: context.onHero.withOpacity(.75))),
                    ])),
                Icon(LucideIcons.pencil, color: context.onHero, size: 20),
              ])).fx(context),

          // Language
          const SectionTitle('Language · மொழி'),
          Row(children: [
            for (final l in const [('en', 'English'), ('ta', 'தமிழ்')])
              Expanded(
                  child: Padding(
                      padding: EdgeInsets.only(right: l.$1 == 'en' ? 10 : 0),
                      child: KCard(
                          onTap: () => a.update((x) => x.lang = l.$1),
                          borderColor: s.lang == l.$1 ? KK.coral : null,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                              child: Text(l.$2,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: s.lang == l.$1
                                          ? context.ink
                                          : context.muted)))))),
          ]),

          // Morning message
          SectionTitle(t('Morning message', 'காலை செய்தி')),
          Group([
            SettingRow(
                icon: s.enabled ? LucideIcons.bell : LucideIcons.bellOff,
                title: t('Send me a message', 'எனக்குச் செய்தி அனுப்பு'),
                subtitle: s.enabled
                    ? t('One small message a day',
                        'ஒரு நாளுக்கு ஒரு சிறிய செய்தி')
                    : t('Paused', 'இடைநிறுத்தப்பட்டது'),
                trailing: Switch(
                    value: s.enabled,
                    onChanged: (v) => a.update((x) => x.enabled = v))),
          ]),
          const SizedBox(height: 12),
          if (android) ...[
            modeCard(
                'unlock',
                LucideIcons.unlock,
                t('First phone wake-up', 'போனை முதலில் எழுப்பும்போது'),
                t('Arrives the first time you unlock after your night\'s rest. No time to set.',
                    'இரவு ஓய்வுக்குப் பின் முதல் அன்லாக்கில் வரும். நேரம் அமைக்க தேவையில்லை.')),
            const SizedBox(height: 10),
          ],
          modeCard(
              'scheduled',
              LucideIcons.alarmClock,
              t('A time I choose', 'நான் தேர்ந்த நேரம்'),
              t('Most reliable. Same time every day.',
                  'மிகவும் நம்பகமானது. தினமும் ஒரே நேரம்.')),
          if (s.mode == 'scheduled' || !android) ...[
            const SizedBox(height: 10),
            KCard(
                onTap: () async {
                  final p = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: s.hour, minute: s.minute));
                  if (p != null)
                    a.update((x) {
                      x.hour = p.hour;
                      x.minute = p.minute;
                    });
                },
                child: Row(children: [
                  const IconBadge(LucideIcons.clock, color: KK.teal),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Text(t('Delivery time', 'அனுப்பும் நேரம்'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16))),
                  Text('${two(s.hour)}:${two(s.minute)}',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: KK.coralDeep)),
                ])),
          ],
          if (s.mode == 'unlock' && android) ...[
            const SizedBox(height: 10),
            KCard(
                padding: EdgeInsets.zero,
                child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: const IconBadge(LucideIcons.slidersHorizontal,
                          color: KK.teal),
                      title: Text(t('Fine-tune wake-up', 'நுணுக்கமாக மாற்று'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      subtitle: Text(
                          t('Rest ${s.inactivityHours}h · ${_hr(s.windowStart)}–${_hr(s.windowEnd)}',
                              'ஓய்வு ${s.inactivityHours} மணி · ${_hr(s.windowStart)}–${_hr(s.windowEnd)}'),
                          style: TextStyle(color: context.muted)),
                      childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            t('Counts as "rested" after ${s.inactivityHours} hours without use',
                                '${s.inactivityHours} மணி பயன்படுத்தாவிட்டால் "ஓய்வு" எனக் கணக்கிடப்படும்'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Slider(
                            min: 3,
                            max: 10,
                            divisions: 7,
                            value: s.inactivityHours.toDouble(),
                            label: '${s.inactivityHours}h',
                            onChanged: (v) =>
                                a.update((x) => x.inactivityHours = v.round())),
                        const SizedBox(height: 4),
                        Text(
                            t('Only deliver between ${_hr(s.windowStart)} and ${_hr(s.windowEnd)}',
                                '${_hr(s.windowStart)} – ${_hr(s.windowEnd)} இடையே மட்டும் அனுப்பு'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        RangeSlider(
                            min: 0,
                            max: 24,
                            divisions: 24,
                            values: RangeValues(s.windowStart.toDouble(),
                                s.windowEnd.toDouble()),
                            labels: RangeLabels(
                                _hr(s.windowStart), _hr(s.windowEnd)),
                            onChanged: (v) => a.update((x) {
                                  x.windowStart = v.start.round();
                                  x.windowEnd = v.end.round();
                                })),
                        const SizedBox(height: 4),
                        Text(
                            t('If I wake my phone outside this time',
                                'இந்த நேரத்துக்கு வெளியே எழுப்பினால்'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                  value: 'skip',
                                  label:
                                      Text(t('Skip today', 'இன்று வேண்டாம்'))),
                              ButtonSegment(
                                  value: 'deliver',
                                  label: Text(t('Send anyway', 'அனுப்பு')))
                            ],
                            selected: {s.fallback},
                            onSelectionChanged: (v) =>
                                a.update((x) => x.fallback = v.first)),
                      ],
                    ))),
          ],

          // Delivery
          SectionTitle(t('Sound & vibration', 'ஒலி & அதிர்வு')),
          Group([
            SettingRow(
                icon: LucideIcons.volume2,
                title: t('Sound', 'ஒலி'),
                trailing: Switch(
                    value: s.sound,
                    onChanged: (v) => a.update((x) => x.sound = v))),
            SettingRow(
                icon: LucideIcons.vibrate,
                title: t('Vibration', 'அதிர்வு'),
                trailing: Switch(
                    value: s.vibrate,
                    onChanged: (v) => a.update((x) => x.vibrate = v))),
          ]),
          SectionTitle(t('Is everything ready?', 'எல்லாம் தயாரா?')),
          const PermissionPanel(),

          // Content
          SectionTitle(t('Kind of messages', 'செய்தி வகை')),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final p in prefs)
              ChoiceChip(
                  avatar: Icon(p.$2,
                      size: 16,
                      color: s.pref == p.$1 ? KK.coralDeep : context.muted),
                  label: Text(p.$3),
                  selected: s.pref == p.$1,
                  showCheckmark: false,
                  selectedColor: KK.coral.withOpacity(.22),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  onSelected: (_) => a.update((x) => x.pref = p.$1)),
          ]),

          // Appearance
          SectionTitle(t('Appearance', 'தோற்றம்')),
          Row(children: [
            themeCard('system', LucideIcons.monitor, t('System', 'கணினி')),
            const SizedBox(width: 10),
            themeCard('light', LucideIcons.sun, t('Light', 'ஒளி')),
            const SizedBox(width: 10),
            themeCard('dark', LucideIcons.moon, t('Dark', 'இருள்')),
          ]),

          // Privacy
          SectionTitle(t('Privacy & data', 'தனியுரிமை & தரவு')),
          Group([
            SettingRow(
              icon: LucideIcons.shieldCheck,
              color: KK.teal,
              title: t('Privacy policy', 'தனியுரிமைக் கொள்கை'),
              subtitle: t(
                  'Everything stays on your phone', 'எல்லாம் உங்கள் போனிலேயே'),
              trailing: Icon(LucideIcons.chevronRight,
                  color: context.muted, size: 20),
              onTap: () => showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  backgroundColor: context.card,
                  builder: (_) => SafeArea(
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                          child: SingleChildScrollView(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(t('Privacy', 'தனியுரிமை'),
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 12),
                                Text(
                                    t('Everything stays on your device. No account, no ads, no analytics, no internet needed. We do not use your location, contacts, camera or microphone. Your name, settings, favourites and history are stored locally and can be deleted below. The Android service only notices the phone being unlocked or the screen turning off; it never reads what you do on your phone.',
                                        'எல்லாம் உங்கள் போனிலேயே இருக்கும். கணக்கு, விளம்பரம், பகுப்பாய்வு, இணையம் எதுவும் தேவையில்லை. இருப்பிடம், தொடர்புகள், கேமரா, மைக்ரோஃபோன் பயன்படுத்தப்படாது. பெயர், அமைப்புகள், பிடித்தவை, வரலாறு உள்ளூரிலேயே சேமிக்கப்படும்; கீழே நீக்கலாம். அன்லாக் அல்லது திரை அணைவதை மட்டுமே கவனிக்கும்; போனில் நீங்கள் செய்வதைப் படிக்காது.'),
                                    style: const TextStyle(
                                        fontSize: 16, height: 1.6)),
                              ]))))),
            ),
            SettingRow(
                icon: LucideIcons.eraser,
                title: t('Clear history', 'வரலாற்றை அழி'),
                onTap: () => _confirm(
                    context,
                    a,
                    LucideIcons.eraser,
                    t('Clear history?', 'வரலாற்றை அழிக்கவா?'),
                    t('Your received messages list will be emptied.',
                        'பெற்ற செய்திகளின் பட்டியல் அழிக்கப்படும்.'),
                    t('Clear', 'அழி'),
                    a.clearHistory)),
            SettingRow(
                icon: LucideIcons.rotateCcw,
                title: t('Reset settings', 'அமைப்புகளை மீட்டமை'),
                onTap: () => _confirm(
                    context,
                    a,
                    LucideIcons.rotateCcw,
                    t('Reset settings?', 'மீட்டமைக்கவா?'),
                    t('Settings go back to defaults. Favourites and history stay.',
                        'அமைப்புகள் இயல்புக்குத் திரும்பும். பிடித்தவையும் வரலாறும் இருக்கும்.'),
                    t('Reset', 'மீட்டமை'),
                    a.resetSettings)),
            SettingRow(
                icon: LucideIcons.trash2,
                color: KK.coralDeep,
                title: t('Delete all my data', 'என் தரவை நீக்கு'),
                subtitle: t('Name, settings, favourites, history',
                    'பெயர், அமைப்புகள், பிடித்தவை, வரலாறு'),
                onTap: () => _confirm(
                        context,
                        a,
                        LucideIcons.trash2,
                        t('Delete everything?', 'எல்லாவற்றையும் நீக்கவா?'),
                        t('This cannot be undone. Setup will start again.',
                            'இதைத் திரும்பப் பெற முடியாது. அமைப்பு மீண்டும் தொடங்கும்.'),
                        t('Delete', 'நீக்கு'), () async {
                      await a.deleteAll();
                      if (context.mounted)
                        Navigator.of(context).popUntil((r) => r.isFirst);
                    }, danger: true)),
          ]),

          // About
          SectionTitle(t('About', 'பற்றி')),
          Group([
            SettingRow(
                icon: LucideIcons.sunrise,
                title: t('About Kudukudupukaaran', 'குடுகுடுப்புக்காரன் பற்றி'),
                subtitle: 'v1.0.0',
                trailing: Icon(LucideIcons.chevronRight,
                    color: context.muted, size: 20),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()))),
          ]),
        ])));
  }
}
