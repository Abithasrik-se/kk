import 'dart:math';
import 'models.dart';

/// Balanced, history-aware message selection. Mirrors Engine.pick() in Kotlin.
Message? pickMessage(List<Message> all, Settings s, List<HistoryItem> history,
    {Random? rnd, List<int> extraExclude = const []}) {
  final r = rnd ?? Random();
  var pool = all.where((m) => m.lang == s.lang).toList();
  if (pool.isEmpty) return null;
  if (s.pref != 'mix') {
    final t = pool.where((m) => m.tone == s.pref).toList();
    if (t.length >= 5) pool = t;
  }
  final catOf = {for (final m in all) m.id: m.cat};
  final recent = history.reversed.take(30).map((h) => h.id).toList()..addAll(extraExclude);
  var cand = pool.where((m) => !recent.contains(m.id)).toList();
  if (cand.isEmpty) cand = pool;
  final recentCats = history.reversed.take(3).map((h) => catOf[h.id]).toList();
  double w(Message m) {
    if (recentCats.isNotEmpty && recentCats.first == m.cat) return 0.05;
    return recentCats.contains(m.cat) ? 0.3 : 1.0;
  }
  final total = cand.fold<double>(0, (a, m) => a + w(m));
  var x = r.nextDouble() * total;
  for (final m in cand) {
    x -= w(m);
    if (x <= 0) return m;
  }
  return cand.last;
}

String greetingTitle(Settings s, {Random? rnd}) {
  final r = rnd ?? Random();
  final named = s.name.trim().isNotEmpty && r.nextDouble() < 0.3;
  final n = s.name.trim();
  if (s.lang == 'ta') {
    if (named) return 'இனிய காலை வணக்கம், $n! ☀️';
    return r.nextBool() ? 'இனிய காலை வணக்கம் ☀️' : 'உனக்காக ஒரு சின்ன நினைவூட்டல் ❤️';
  }
  if (named) return 'Good morning, $n! ☀️';
  return r.nextBool() ? 'Good morning ☀️' : 'A little thought for you ❤️';
}
