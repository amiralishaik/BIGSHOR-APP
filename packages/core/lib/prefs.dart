import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bigshor_localization/words.dart';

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

  void remove(String query) => _save([...state.where((s) => s != query)]);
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

/// A switch kept on this phone.
class BoolPref extends Notifier<bool> {
  BoolPref(this.key, {this.fallback = false});
  final String key;
  final bool fallback;

  @override
  bool build() => ref.watch(prefsProvider)?.getBool(key) ?? fallback;

  void set(bool value) {
    state = value;
    ref.read(prefsProvider)?.setBool(key, value);
  }
}

/// A short list of text kept on this phone, newest first, without repeats.
class ListPref extends Notifier<List<String>> {
  ListPref(this.key, {this.max = 100});
  final String key;
  final int max;

  @override
  List<String> build() => ref.watch(prefsProvider)?.getStringList(key) ?? const [];

  void add(String value) => save([value, ...state.where((v) => v != value)]);
  void remove(String value) => save([...state.where((v) => v != value)]);
  void toggle(String value) => state.contains(value) ? remove(value) : add(value);
  void clear() => save(const []);

  void save(List<String> list) {
    state = list.take(max).toList();
    ref.read(prefsProvider)?.setStringList(key, state);
  }
}

/// Text kept on this phone by id, such as a private note about an event.
class TextMapPref extends Notifier<Map<String, String>> {
  TextMapPref(this.key);
  final String key;

  @override
  Map<String, String> build() {
    try {
      return (jsonDecode(ref.watch(prefsProvider)?.getString(key) ?? '{}') as Map).cast<String, String>();
    } on FormatException {
      return const {};
    }
  }

  /// Saves [text] under [id]. Empty text removes it.
  void put(String id, String text) {
    if (!ref.mounted) return; // a draft saved while the app is closing
    state = {
      for (final e in state.entries)
        if (e.key != id) e.key: e.value,
      if (text.trim().isNotEmpty) id: text,
    };
    ref.read(prefsProvider)?.setString(key, jsonEncode(state));
  }

  void clear() {
    state = const {};
    ref.read(prefsProvider)?.remove(key);
  }
}

typedef BoolPrefProvider = NotifierProvider<BoolPref, bool>;
typedef ListPrefProvider = NotifierProvider<ListPref, List<String>>;
typedef TextMapPrefProvider = NotifierProvider<TextMapPref, Map<String, String>>;

/// How much bigger to make text, on top of the phone's own setting.
enum TextSize {
  normal(1),
  large(1.15),
  larger(1.3),
  largest(1.5);

  const TextSize(this.factor);
  String get label => switch (this) {
        TextSize.normal => words.prefsNormal,
        TextSize.large => words.prefsLarge,
        TextSize.larger => words.prefsLarger,
        TextSize.largest => words.prefsLargest,
      };
  final double factor;
}

final textSizeProvider = NotifierProvider<TextSizeNotifier, TextSize>(TextSizeNotifier.new);

class TextSizeNotifier extends Notifier<TextSize> {
  static const _key = 'text_size';

  @override
  TextSize build() => TextSize.values.asNameMap()[ref.watch(prefsProvider)?.getString(_key)] ?? TextSize.normal;

  void set(TextSize size) {
    state = size;
    ref.read(prefsProvider)?.setString(_key, size.name);
  }
}

/// The tab the app opens on.
enum StartTab {
  home('/home'),
  explore('/explore'),
  tickets('/tickets'),
  connect('/connect');

  const StartTab(this.path);
  String get label => switch (this) {
        StartTab.home => words.prefsHome,
        StartTab.explore => words.prefsExplore,
        StartTab.tickets => words.prefsTickets,
        StartTab.connect => words.prefsConnect,
      };
  final String path;
}

final startTabProvider = NotifierProvider<StartTabNotifier, StartTab>(StartTabNotifier.new);

class StartTabNotifier extends Notifier<StartTab> {
  static const _key = 'start_tab';

  @override
  StartTab build() => StartTab.values.asNameMap()[ref.watch(prefsProvider)?.getString(_key)] ?? StartTab.home;

  void set(StartTab tab) {
    state = tab;
    ref.read(prefsProvider)?.setString(_key, tab.name);
  }
}

final BoolPrefProvider highContrastProvider = NotifierProvider(() => BoolPref('high_contrast'));
final BoolPrefProvider reduceMotionProvider = NotifierProvider(() => BoolPref('reduce_motion'));
final BoolPrefProvider dataSaverProvider = NotifierProvider(() => BoolPref('data_saver'));
final BoolPrefProvider hapticsProvider = NotifierProvider(() => BoolPref('haptics', fallback: true));
final BoolPrefProvider clock24Provider = NotifierProvider(() => BoolPref('clock_24h'));
final BoolPrefProvider compactListProvider = NotifierProvider(() => BoolPref('compact_list'));

/// Events opened lately, newest first, shown on Home.
final ListPrefProvider recentlyViewedProvider = NotifierProvider(() => ListPref('recently_viewed', max: 12));

/// Agenda items starred on the event page.
final ListPrefProvider starredSessionsProvider = NotifierProvider(() => ListPref('starred_sessions', max: 300));

/// Planner tasks ticked off, as "event:task".
final ListPrefProvider checklistDoneProvider = NotifierProvider(() => ListPref('checklist_done', max: 1000));

/// Messages typed but not sent, by conversation.
final TextMapPrefProvider draftsProvider = NotifierProvider(() => TextMapPref('chat_drafts'));

/// Private notes about events.
final TextMapPrefProvider eventNotesProvider = NotifierProvider(() => TextMapPref('event_notes'));

/// Private reminders about people, by profile id.
final TextMapPrefProvider personNotesProvider = NotifierProvider(() => TextMapPref('person_notes'));

/// Whether a help article helped: "yes" or "no".
final TextMapPrefProvider helpVotesProvider = NotifierProvider(() => TextMapPref('help_votes'));

/// Clears what someone did on this phone but not their settings or tickets.
void clearHistory(WidgetRef ref) {
  ref.read(recentSearchesProvider.notifier).clear();
  ref.read(recentlyViewedProvider.notifier).clear();
}

/// Wipes everything personal kept on the phone, so the next person to sign in starts clean.
Future<void> clearPersonalData(SharedPreferences? prefs) async {
  for (final key in const ['recent_searches', 'recently_viewed', 'starred_sessions', 'checklist_done', 'chat_drafts', 'event_notes', 'person_notes', 'saved_searches', 'home_city', 'help_votes', 'packing_ticked', 'packing_own', 'cards_kept', 'emergency_card', 'evening_budget', 'split_costs', 'event_budget', 'host_checks']) {
    await prefs?.remove(key);
  }
}
