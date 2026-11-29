import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logo.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appProvider).t;
    return Scaffold(
      appBar: AppBar(title: Text(t('About', 'பற்றி')), leading: IconButton(icon: const Icon(LucideIcons.arrowLeft), onPressed: () => Navigator.pop(context))),
      body: SafeArea(child: Constrained(max: 620, child: ListView(padding: const EdgeInsets.all(24), children: [
        Container(height: 190, decoration: BoxDecoration(gradient: context.hero, borderRadius: BorderRadius.circular(32)),
            child: Center(child: KKLogo(size: 140, drum: context.onHero))).fx(context),
        const SizedBox(height: 24),
        Text(t(
            'Somewhere between the first light of the morning and the beginning of another busy day, we believe there is room for one beautiful thought.\n\nKudukudupukaaran was created with a simple wish: to remind people that every day carries a little hope, every journey deserves patience, and every person deserves a kind word.\n\nWe may not change someone\'s entire day with a notification.\n\nBut perhaps we can make their first few moments a little brighter.',
            'காலையின் முதல் ஒளிக்கும், இன்னொரு பரபரப்பான நாளின் தொடக்கத்துக்கும் இடையில், ஒரு அழகான எண்ணத்துக்கு இடம் இருக்கிறது என்று நம்புகிறோம்.\n\nஒவ்வொரு நாளிலும் கொஞ்சம் நம்பிக்கை இருக்கிறது, ஒவ்வொரு பயணத்துக்கும் பொறுமை தேவை, ஒவ்வொருவருக்கும் ஒரு நல்ல வார்த்தை தகுதியானது என்பதை நினைவூட்டவே இது உருவானது.\n\nஒரு அறிவிப்பால் ஒருவரின் முழு நாளையும் மாற்ற முடியாது.\n\nஆனால் அவர்களின் முதல் சில நிமிடங்களை கொஞ்சம் பிரகாசமாக்கலாம்.'),
            style: const TextStyle(fontSize: 18, height: 1.7)).fx(context, delay: 120),
        const SizedBox(height: 24),
        Text(t('A little good thought knocking at the door of your morning.', 'உன் காலை கதவைத் தட்டும் ஒரு சின்ன நல்லெண்ணம்.'),
            style: const TextStyle(color: KK.coralDeep, fontSize: 17, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600)).fx(context, delay: 200),
        const SizedBox(height: 24),
        Group([
          SettingRow(icon: LucideIcons.info, title: t('Version', 'பதிப்பு'), subtitle: '1.0.0', color: KK.teal),
          SettingRow(icon: LucideIcons.fileText, title: t('Terms', 'விதிமுறைகள்'), subtitle: t('Provided as is.', 'உள்ளபடியே வழங்கப்படுகிறது.'), color: KK.teal),
          SettingRow(icon: LucideIcons.heart, title: t('Credits', 'நன்றி'), subtitle: t('Original writing and design for this project.', 'இந்த திட்டத்துக்கான சொந்த எழுத்தும் வடிவமைப்பும்.')),
        ]).fx(context, delay: 260),
      ]))),
    );
  }
}
