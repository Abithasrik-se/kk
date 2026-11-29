class Settings {
  String name, lang, pref, mode, fallback, theme;
  bool onboarded, enabled, sound, vibrate;
  int hour, minute, inactivityHours, windowStart, windowEnd;

  Settings({
    this.name = '',
    this.lang = 'en',
    this.pref = 'mix',
    this.mode = 'unlock', // 'unlock' | 'scheduled'
    this.fallback = 'skip', // outside window: 'skip' | 'deliver'
    this.theme = 'system',
    this.onboarded = false,
    this.enabled = true,
    this.sound = true,
    this.vibrate = true,
    this.hour = 7,
    this.minute = 0,
    this.inactivityHours = 6,
    this.windowStart = 4,
    this.windowEnd = 11,
  });

  Map<String, dynamic> toJson() => {
        'name': name, 'lang': lang, 'pref': pref, 'mode': mode,
        'fallback': fallback, 'theme': theme, 'onboarded': onboarded,
        'enabled': enabled, 'sound': sound, 'vibrate': vibrate,
        'hour': hour, 'minute': minute, 'inactivityHours': inactivityHours,
        'windowStart': windowStart, 'windowEnd': windowEnd,
      };

  factory Settings.fromJson(Map<String, dynamic> j) {
    final d = Settings();
    int i(String k, int def) => (j[k] as num?)?.toInt() ?? def;
    return Settings(
      name: j['name'] ?? d.name, lang: j['lang'] ?? d.lang,
      pref: j['pref'] ?? d.pref, mode: j['mode'] ?? d.mode,
      fallback: j['fallback'] ?? d.fallback, theme: j['theme'] ?? d.theme,
      onboarded: j['onboarded'] ?? d.onboarded, enabled: j['enabled'] ?? d.enabled,
      sound: j['sound'] ?? d.sound, vibrate: j['vibrate'] ?? d.vibrate,
      hour: i('hour', d.hour), minute: i('minute', d.minute),
      inactivityHours: i('inactivityHours', d.inactivityHours),
      windowStart: i('windowStart', d.windowStart), windowEnd: i('windowEnd', d.windowEnd),
    );
  }
}

class Message {
  final int id, cat;
  final String lang, tone, text;
  const Message(this.id, this.lang, this.cat, this.tone, this.text);
  factory Message.fromJson(Map<String, dynamic> j) =>
      Message(j['id'], j['lang'], j['cat'], j['tone'], j['text']);
}

class HistoryItem {
  final int id, ts;
  final String title, text, src;
  const HistoryItem(this.id, this.ts, this.title, this.text, this.src);
  factory HistoryItem.fromJson(Map<String, dynamic> j) => HistoryItem(
      (j['id'] as num).toInt(), (j['ts'] as num).toInt(),
      j['title'] ?? '', j['text'] ?? '', j['src'] ?? '');
  DateTime get time => DateTime.fromMillisecondsSinceEpoch(ts);
}

const categoryNames = <int, List<String>>{
  1: ['A New Beginning', 'புதிய தொடக்கம்'],
  2: ['Believe in Yourself', 'உன்னை நம்பு'],
  3: ['Dreams and Ambition', 'கனவுகளும் லட்சியமும்'],
  4: ['Be Kind to Yourself', 'உனக்கு அன்பாக இரு'],
  5: ['Little Things in Life', 'சின்னச் சின்ன சந்தோஷங்கள்'],
  6: ['Life and Wisdom', 'வாழ்க்கையும் ஞானமும்'],
  7: ['Peaceful Mind', 'அமைதியான மனம்'],
  8: ['Heartwarming Words', 'அன்பான வார்த்தைகள்'],
  9: ['Never Give Up', 'விடாமுயற்சி'],
  10: ['Beautiful Blessings', 'அழகான வாழ்த்துகள்'],
  11: ['Quiet Strength', 'அமைதியான வலிமை'],
  12: ['Celebrate Yourself', 'உன்னைக் கொண்டாடு'],
};
