import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class FeaturedThought extends ConsumerWidget {
  final Message m;
  const FeaturedThought({super.key, required this.m});
  @override
  Widget build(BuildContext context, WidgetRef ref) => KCard(
        padding: const EdgeInsets.fromLTRB(24, 22, 16, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(LucideIcons.quote, color: KK.coral, size: 28),
          const SizedBox(height: 10),
          AnimatedSwitcher(duration: const Duration(milliseconds: 400),
              child: Text(m.text, key: ValueKey(m.id), style: const TextStyle(fontSize: 21, height: 1.6, fontWeight: FontWeight.w500))),
          const SizedBox(height: 8),
          MessageActions(m: m),
        ]));
}

class MessageActions extends ConsumerWidget {
  final Message m;
  const MessageActions({super.key, required this.m});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    final fav = a.isFav(m.id);
    Widget btn(IconData i, String tip, VoidCallback f, {Color? c}) =>
        IconButton(tooltip: tip, icon: Icon(i, size: 20, color: c ?? context.muted), onPressed: f);
    return Row(children: [
      IconButton(
          tooltip: a.t('Favourite', 'பிடித்தவை'),
          icon: AnimatedSwitcher(duration: const Duration(milliseconds: 300),
              transitionBuilder: (c, an) => ScaleTransition(scale: CurvedAnimation(parent: an, curve: Curves.elasticOut), child: c),
              child: Icon(LucideIcons.heart, key: ValueKey(fav), size: 21, color: fav ? KK.coral : context.muted)),
          onPressed: () { HapticFeedback.lightImpact(); a.toggleFav(m.id); }),
      btn(LucideIcons.copy, a.t('Copy', 'நகல்'), () async {
        await Clipboard.setData(ClipboardData(text: m.text));
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, content: Text(a.t('Copied', 'நகலெடுக்கப்பட்டது'))));
      }),
      btn(LucideIcons.share2, a.t('Share', 'பகிர்'), () => Share.share('${m.text}\n\n— Kudukudupukaaran')),
    ]);
  }
}

void showMessageSheet(BuildContext context, Message m) {
  showModalBottomSheet(context: context, isScrollControlled: true, showDragHandle: true, backgroundColor: context.card,
      builder: (_) => SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 4, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (categoryNames[m.cat] != null) Pill(LucideIcons.sparkles, categoryNames[m.cat]![0]),
            const SizedBox(height: 14),
            Text(m.text, style: const TextStyle(fontSize: 24, height: 1.6, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10), MessageActions(m: m),
          ]))));
}
