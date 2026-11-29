import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import '../logo.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'message_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    final t = a.t;
    final h = DateTime.now().hour;
    final hello = h < 12 ? t('Good morning', 'இனிய காலை வணக்கம்') : h < 17 ? t('Good afternoon', 'இனிய மதிய வணக்கம்') : t('Good evening', 'இனிய மாலை வணக்கம்');
    final name = a.s.name.isEmpty ? '' : ', ${a.s.name}';
    final m = a.todays();
    final two = (int n) => n.toString().padLeft(2, '0');
    final modeText = a.s.mode == 'unlock'
        ? t('First time you wake your phone', 'போனை முதலில் எழுப்பும்போது')
        : t('Daily at ${two(a.s.hour)}:${two(a.s.minute)}', 'தினமும் ${two(a.s.hour)}:${two(a.s.minute)}');
    return SafeArea(child: Constrained(child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), children: [
      Row(children: [
        const KKLogo(size: 38), const SizedBox(width: 8),
        Expanded(child: Text('Kudukudupukaaran', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
      ]).fx(context),
      const SizedBox(height: 18),
      KCard(
        gradient: context.hero, radius: 32, padding: const EdgeInsets.fromLTRB(24, 26, 20, 26),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$hello$name.', style: TextStyle(color: context.onHero, fontSize: 27, fontWeight: FontWeight.w800, height: 1.2)),
            const SizedBox(height: 10),
            Text(t('Another day. Another chance to become a little more of who you dream of being.',
                'இன்னொரு நாள். நீ கனவு காணும் மனிதராக இன்னும் கொஞ்சம் மாற இன்னொரு வாய்ப்பு.'),
                style: TextStyle(color: context.onHero.withOpacity(.85), fontSize: 15, height: 1.5)),
          ])),
          const SizedBox(width: 8),
          KKLogo(size: 92, drum: context.onHero),
        ]),
      ).fx(context, delay: 80),
      const SizedBox(height: 26),
      Padding(padding: const EdgeInsets.only(left: 6, bottom: 10), child: Row(children: [
        const Icon(LucideIcons.sparkles, size: 16, color: KK.coral), const SizedBox(width: 8),
        Text(t("Today's thought", 'இன்றைய எண்ணம்'), style: TextStyle(color: context.muted, fontWeight: FontWeight.w700, letterSpacing: .4)),
      ])).fx(context, delay: 160),
      (m != null ? FeaturedThought(m: m) : Text(t('No messages available.', 'செய்திகள் இல்லை.'))).fx(context, delay: 220),
      const SizedBox(height: 18),
      FutureBuilder<PermissionStatus>(
        future: Permission.notification.status,
        builder: (_, snap) {
          final denied = snap.hasData && !snap.data!.isGranted;
          final active = a.s.enabled && !denied;
          return KCard(
            child: Row(children: [
              IconBadge(active ? LucideIcons.bell : LucideIcons.bellOff, color: active ? KK.teal : KK.coralDeep, size: 46),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Your morning companion', 'உங்கள் காலைத் துணை'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(denied ? t('Not active: notification permission is off. Open Settings to fix it.', 'செயலில் இல்லை: அறிவிப்பு அனுமதி இல்லை. அமைப்புகளில் சரி செய்யவும்.')
                    : !a.s.enabled ? t('Paused', 'இடைநிறுத்தப்பட்டது') : modeText,
                    style: TextStyle(color: context.muted, height: 1.4)),
                if (active) ...[const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 6, children: [
                  Pill(a.s.mode == 'unlock' ? LucideIcons.unlock : LucideIcons.alarmClock, a.s.mode == 'unlock' ? t('First awake', 'முதல் எழுச்சி') : t('Scheduled', 'நேரம்')),
                  Pill(LucideIcons.languages, a.s.lang == 'ta' ? 'தமிழ்' : 'English', color: KK.teal),
                ])],
              ])),
            ]),
          );
        }).fx(context, delay: 280),
    ])));
  }
}
