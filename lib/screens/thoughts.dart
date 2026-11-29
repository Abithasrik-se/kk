import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'message_widgets.dart';

class ThoughtsScreen extends ConsumerStatefulWidget {
  const ThoughtsScreen({super.key});
  @override
  ConsumerState<ThoughtsScreen> createState() => _TState();
}

class _TState extends ConsumerState<ThoughtsScreen> {
  int tab = 0; // 0 all, 1 favourites, 2 history
  int? cat;
  String q = '';

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final t = a.t;
    final lang = a.s.lang;
    var list = a.all.where((m) => m.lang == lang);
    if (tab == 1) list = list.where((m) => a.isFav(m.id));
    if (tab == 0 && cat != null) list = list.where((m) => m.cat == cat);
    if (q.isNotEmpty) list = list.where((m) => m.text.toLowerCase().contains(q.toLowerCase()));
    final items = list.toList();

    Widget card(Message m, int i, {String? sub}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: KCard(onTap: () => showMessageSheet(context, m), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (sub != null) Pill(LucideIcons.clock, sub, color: KK.teal)
            else if (categoryNames[m.cat] != null) Pill(LucideIcons.sparkles, categoryNames[m.cat]![lang == 'ta' ? 1 : 0]),
            const Spacer(),
            if (a.isFav(m.id)) const Icon(LucideIcons.heart, size: 18, color: KK.coral),
          ]),
          const SizedBox(height: 12),
          Text(m.text, style: const TextStyle(fontSize: 17, height: 1.55)),
        ])).fx(context, delay: i < 6 ? i * 50 : 0));

    Widget empty(IconData i, String s) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
          IconBadge(i, size: 64), const SizedBox(height: 16),
          Text(s, textAlign: TextAlign.center, style: TextStyle(color: context.muted, fontSize: 16, height: 1.5))])));

    Widget body;
    if (tab == 2) {
      final fmt = DateFormat.yMMMd(lang);
      final hist = a.history.reversed.toList();
      body = hist.isEmpty
          ? empty(LucideIcons.history, t('Messages you receive will appear here.', 'நீங்கள் பெற்ற செய்திகள் இங்கே தோன்றும்.'))
          : ListView.builder(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), itemCount: hist.length, itemBuilder: (_, i) {
              final h = hist[i];
              return card(a.byId(h.id) ?? Message(h.id, lang, 0, '', h.text), i, sub: fmt.format(h.time));
            });
    } else {
      body = items.isEmpty
          ? empty(tab == 1 ? LucideIcons.heart : LucideIcons.search, tab == 1 ? t('Tap the heart on a thought to keep it here.', 'பிடித்த எண்ணத்தில் இதயத்தைத் தொடவும்.') : t('Nothing found.', 'எதுவும் கிடைக்கவில்லை.'))
          : ListView.builder(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), itemCount: items.length, itemBuilder: (_, i) => card(items[i], i));
    }
    final tabs = [(LucideIcons.bookOpen, t('All', 'அனைத்தும்')), (LucideIcons.heart, t('Favourites', 'பிடித்தவை')), (LucideIcons.history, t('History', 'வரலாறு'))];
    return SafeArea(child: Constrained(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(26, 14, 20, 4), child: Align(alignment: Alignment.centerLeft,
          child: Text(t('Thoughts', 'எண்ணங்கள்'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)))),
      Padding(padding: const EdgeInsets.fromLTRB(20, 10, 20, 0), child: Row(children: [
        for (var i = 0; i < 3; i++) Expanded(child: Padding(padding: EdgeInsets.only(right: i < 2 ? 8 : 0), child: GestureDetector(
            onTap: () => setState(() => tab = i),
            child: AnimatedContainer(duration: const Duration(milliseconds: 250), padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(color: tab == i ? KK.coral : context.card, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: tab == i ? KK.coral : context.line)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(tabs[i].$1, size: 16, color: tab == i ? Colors.white : context.muted), const SizedBox(width: 6),
                  Flexible(child: Text(tabs[i].$2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: tab == i ? Colors.white : context.ink))),
                ]))))),
      ])),
      if (tab != 2) Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(prefixIcon: const Icon(LucideIcons.search, size: 18), hintText: t('Search thoughts', 'தேடு')))),
      if (tab == 0) SizedBox(height: 56, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 14), children: [
        for (final e in categoryNames.entries) Padding(padding: const EdgeInsets.all(6), child: ChoiceChip(
            label: Text(e.value[lang == 'ta' ? 1 : 0]), selected: cat == e.key, showCheckmark: false,
            selectedColor: KK.coral.withOpacity(.22), onSelected: (v) => setState(() => cat = v ? e.key : null))),
      ])),
      Expanded(child: body),
    ])));
  }
}
