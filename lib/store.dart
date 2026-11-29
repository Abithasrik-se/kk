import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ios_scheduler.dart';
import 'app_platform.dart';
import 'models.dart';
import 'selector.dart';

final appProvider = ChangeNotifierProvider<AppState>((ref) => AppState());

/// Single source of truth. Settings/history live in SharedPreferences so the
/// native Kotlin engine can read them without the UI process running.
class AppState extends ChangeNotifier {
  static const ch = MethodChannel('kk/engine');
  late SharedPreferences sp;
  Settings s = Settings();
  List<Message> all = [];
  Set<int> favs = {};
  List<HistoryItem> history = [];
  bool ready = false;
  Message? _fallback;

  String t(String en, String ta) => s.lang == 'ta' ? ta : en;

  Future<void> init() async {
    sp = await SharedPreferences.getInstance();
    final raw = await rootBundle.loadString('assets/messages.json');
    all = (jsonDecode(raw) as List).map((e) => Message.fromJson(e)).toList();
    _read();
    ready = true;
    await _applyEngine();
    notifyListeners();
  }

  void _read() {
    try {
      s = Settings.fromJson(jsonDecode(sp.getString('kk_settings') ?? '{}'));
    } catch (_) {
      s = Settings();
    }
    favs = (sp.getStringList('kk_favs') ?? []).map(int.parse).toSet();
    try {
      history = (jsonDecode(sp.getString('kk_history') ?? '[]') as List)
          .map((e) => HistoryItem.fromJson(e))
          .toList();
    } catch (_) {
      history = [];
    }
  }

  /// Call on app resume: the native engine may have written history meanwhile.
  Future<void> reload() async {
    await sp.reload();
    _read();
    notifyListeners();
  }

  Future<void> update(void Function(Settings) f) async {
    f(s);
    _fallback = null;
    await sp.setString('kk_settings', jsonEncode(s.toJson()));
    await _applyEngine();
    notifyListeners();
  }

  Future<void> _applyEngine() async {
    try {
      if (isAndroidPlatform) await ch.invokeMethod('apply');
      if (isIOSPlatform) await IosScheduler.reschedule(this);
    } catch (e) {
      debugPrint('engine apply failed: $e');
    }
  }

  Future<Map<String, dynamic>> status() async {
    try {
      if (isAndroidPlatform) {
        return Map<String, dynamic>.from(await ch.invokeMethod('status'));
      }
    } catch (_) {}
    return {};
  }

  Future<void> native(String method) async {
    try {
      if (isAndroidPlatform) await ch.invokeMethod(method);
    } catch (_) {}
  }

  Future<void> preview() async {
    if (isAndroidPlatform) {
      await native('preview');
      await reload();
    }
    if (isIOSPlatform) await IosScheduler.preview(this);
  }

  Message? byId(int id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }

  Message? todays() {
    final n = DateTime.now();
    for (final h in history.reversed) {
      final d = h.time;
      if (d.year == n.year && d.month == n.month && d.day == n.day) {
        final m = byId(h.id);
        if (m != null) return m;
      }
    }
    return _fallback ??= pickMessage(all, s, history);
  }

  bool isFav(int id) => favs.contains(id);
  Future<void> toggleFav(int id) async {
    favs.contains(id) ? favs.remove(id) : favs.add(id);
    await sp.setStringList('kk_favs', favs.map((e) => '$e').toList());
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await sp.remove('kk_history');
    await sp.remove('kk_last_date');
    history = [];
    notifyListeners();
  }

  Future<void> resetSettings() async {
    final keepOn = s.onboarded;
    s = Settings(onboarded: keepOn);
    await sp.setString('kk_settings', jsonEncode(s.toJson()));
    await _applyEngine();
    notifyListeners();
  }

  Future<void> deleteAll() async {
    for (final k in sp.getKeys().where((k) => k.startsWith('kk_')).toList()) {
      await sp.remove(k);
    }
    s = Settings();
    favs = {};
    history = [];
    await _applyEngine();
    notifyListeners();
  }

  ThemeMode get themeMode => switch (s.theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system
      };
}
