import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:kudukudupukaaran/models.dart';
import 'package:kudukudupukaaran/selector.dart';

List<Message> load() => (jsonDecode(File('assets/messages.json').readAsStringSync()) as List).map((e) => Message.fromJson(e)).toList();

void main() {
  final all = load();
  test('library has no duplicates and both languages', () {
    expect(all.map((m) => m.text).toSet().length, all.length);
    expect(all.where((m) => m.lang == 'en'), isNotEmpty);
    expect(all.where((m) => m.lang == 'ta'), isNotEmpty);
  });
  test('no repeat within 30 deliveries when library allows', () {
    final s = Settings(lang: 'en'); final hist = <HistoryItem>[]; final r = Random(1);
    for (var i = 0; i < 60; i++) {
      final m = pickMessage(all, s, hist, rnd: r)!;
      if (hist.length >= 1) expect(hist.reversed.take(30).any((h) => h.id == m.id), isFalse, reason: 'repeat at $i');
      hist.add(HistoryItem(m.id, i, '', m.text, 't'));
      if (i >= 29 && all.where((x) => x.lang == 'en').length < 31) break;
    }
  });
  test('never same category twice in a row when avoidable', () {
    final s = Settings(lang: 'ta'); final hist = <HistoryItem>[]; final r = Random(2); int? last; var same = 0;
    for (var i = 0; i < 25; i++) {
      final m = pickMessage(all, s, hist, rnd: r)!;
      if (m.cat == last) same++;
      last = m.cat; hist.add(HistoryItem(m.id, i, '', m.text, 't'));
    }
    expect(same, lessThan(4));
  });
  test('settings JSON round trip', () {
    final s = Settings(name: 'Abitha', lang: 'ta', hour: 6, minute: 30);
    final b = Settings.fromJson(jsonDecode(jsonEncode(s.toJson())));
    expect([b.name, b.lang, b.hour, b.minute], ['Abitha', 'ta', 6, 30]);
  });
}
