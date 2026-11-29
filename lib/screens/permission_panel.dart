import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import '../app_platform.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

/// Honest delivery checklist; never claims "active" when a requirement is missing.
class PermissionPanel extends ConsumerStatefulWidget {
  const PermissionPanel({super.key});
  @override
  ConsumerState<PermissionPanel> createState() => _PPState();
}

class _PPState extends ConsumerState<PermissionPanel>
    with WidgetsBindingObserver {
  Map<String, dynamic> st = {};
  PermissionStatus notif = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final a = ref.read(appProvider);
    final n = isWebPlatform
        ? PermissionStatus.denied
        : await Permission.notification.status;
    final s = await a.status();
    if (mounted)
      setState(() {
        notif = n;
        st = s;
      });
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final t = a.t;
    final granted = notif.isGranted;
    final android = isAndroidPlatform;
    final unlock = a.s.mode == 'unlock' && android;

    Widget row(bool ok, IconData icon, String title, String sub,
            {String? action, VoidCallback? onTap}) =>
        SettingRow(
            icon: icon,
            title: title,
            subtitle: sub,
            color: ok ? KK.teal : KK.coralDeep,
            trailing: ok
                ? const Icon(LucideIcons.checkCircle, color: KK.teal, size: 22)
                : (action == null
                    ? const Icon(LucideIcons.alertTriangle,
                        color: KK.coralDeep, size: 20)
                    : FilledButton(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14)),
                        onPressed: onTap,
                        child: Text(action))));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Group([
        if (!isWebPlatform)
          row(
              granted,
              LucideIcons.bell,
              t('Notifications', 'அறிவிப்புகள்'),
              granted
                  ? t('Allowed', 'அனுமதிக்கப்பட்டது')
                  : t('Needed to show your morning message.',
                      'காலை செய்தியைக் காட்ட தேவை.'),
              action: notif.isPermanentlyDenied
                  ? t('Settings', 'அமைப்பு')
                  : t('Allow', 'அனுமதி'), onTap: () async {
            if (notif.isPermanentlyDenied) {
              await openAppSettings();
            } else {
              await Permission.notification.request();
            }
            _refresh();
          }),
        if (android && !unlock)
          row(
              st['exact'] == true,
              LucideIcons.alarmClock,
              t('Exact timing', 'துல்லிய நேரம்'),
              t('Optional. Without it the message may arrive a few minutes late.',
                  'விருப்பம். இல்லாவிட்டால் சில நிமிடம் தாமதமாகலாம்.'),
              action: t('Allow', 'அனுமதி'),
              onTap: () => a.native('openExactAlarmSettings')),
        if (android)
          row(
              st['batteryIgnored'] == true,
              LucideIcons.batteryCharging,
              t('Battery', 'பேட்டரி'),
              t('Set to "Unrestricted" so your phone doesn\'t stop the app.',
                  '"Unrestricted" என அமைத்தால் போன் செயலியை நிறுத்தாது.'),
              action: t('Open', 'திற'),
              onTap: () => a.native('openBatterySettings')),
        if (unlock)
          row(
              st['serviceRunning'] == true && granted,
              LucideIcons.unlock,
              t('Wake listener', 'எழுச்சி கண்காணிப்பு'),
              st['serviceRunning'] == true
                  ? t('Running', 'இயங்குகிறது')
                  : t('Not running yet. Finish setup or use a scheduled time.',
                      'இன்னும் இயங்கவில்லை. அமைப்பை முடிக்கவும் அல்லது நேரத்தைத் தேர்ந்தெடுக்கவும்.')),
        if (isWebPlatform)
          SettingRow(
              icon: LucideIcons.info,
              title: t('Browser preview', 'உலாவி முன்னோட்டம்'),
              color: KK.teal,
              subtitle: t(
                  'Notifications are available in the Android and iOS apps.',
                  'Android மற்றும் iOS செயலிகளில் அறிவிப்புகள் கிடைக்கும்.')),
        if (!android && !isWebPlatform)
          SettingRow(
              icon: LucideIcons.info,
              title: t('iPhone', 'ஐபோன்'),
              color: KK.teal,
              subtitle: t(
                  'iPhone cannot detect your first unlock, so your message arrives at the time you choose.',
                  'ஐபோனில் முதல் அன்லாக்கை அறிய முடியாது; நீங்கள் தேர்ந்த நேரத்தில் வரும்.')),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(
            onPressed: _refresh,
            icon: const Icon(LucideIcons.rotateCcw, size: 16),
            label: Text(t('Check again', 'மீண்டும் சரிபார்'))),
        if (granted && !isWebPlatform)
          OutlinedButton.icon(
              onPressed: a.preview,
              icon: const Icon(LucideIcons.send, size: 16),
              label: Text(t('Send a preview', 'முன்னோட்டம்'))),
        if (!granted && unlock)
          OutlinedButton(
              onPressed: () => a.update((s) => s.mode = 'scheduled'),
              child: Text(t('Use a set time instead', 'நேரத்தைத் தேர்ந்தெடு'))),
      ]),
    ]);
  }
}
