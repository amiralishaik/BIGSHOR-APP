import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-device storage, set in main(). Null in tests, where nothing is remembered.
final prefsProvider = Provider<SharedPreferences?>((_) => null);

/// Light, dark, or whatever the phone uses.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() => ThemeMode.values.asNameMap()[ref.watch(prefsProvider)?.getString(_key)] ?? ThemeMode.system;

  void set(ThemeMode mode) {
    state = mode;
    ref.read(prefsProvider)?.setString(_key, mode.name);
  }
}

/// The last few searches, newest first.
final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

class RecentSearches extends Notifier<List<String>> {
  static const _key = 'recent_searches';
  static const _max = 6;

  @override
  List<String> build() => ref.watch(prefsProvider)?.getStringList(_key) ?? const [];

  void add(String query) {
    final q = query.trim();
    if (q.length < 2) return;
    _save([q, ...state.where((s) => s.toLowerCase() != q.toLowerCase())].take(_max).toList());
  }

  void clear() => _save(const []);

  void _save(List<String> list) {
    state = list;
    ref.read(prefsProvider)?.setStringList(_key, list);
  }
}

/// Tickets and their QR codes, kept on the phone so they open at a venue with no signal.
/// Wiped on sign-out. Android backups are off, so they never leave the device.
class TicketCache {
  TicketCache(this._prefs, this._userId);
  final SharedPreferences? _prefs;
  final String _userId;

  static const _prefix = 'tickets.';
  String get _listKey => '$_prefix$_userId';
  String _qrKey(String ticketId) => '$_prefix$_userId.qr.$ticketId';

  Future<void> saveList(List<Map<String, dynamic>> rows) async {
    await _prefs?.setString(_listKey, jsonEncode(rows));
  }

  List<Map<String, dynamic>>? readList() {
    final raw = _prefs?.getString(_listKey);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } on FormatException {
      return null;
    }
  }

  Future<void> saveQr(String ticketId, String qr) async {
    await _prefs?.setString(_qrKey(ticketId), qr);
  }

  String? readQr(String ticketId) => _prefs?.getString(_qrKey(ticketId));

  static Future<void> clear(SharedPreferences? prefs) async {
    if (prefs == null) return;
    for (final k in prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await prefs.remove(k);
    }
  }
}
