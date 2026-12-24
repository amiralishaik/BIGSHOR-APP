import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bigshor_core/prefs.dart';
import 'event_filter.dart';
import 'package:bigshor_localization/words.dart';

typedef SavedSearch = ({String name, EventFilter filter});

/// Searches kept on this phone, newest first.
final savedSearchesProvider = NotifierProvider<SavedSearches, List<SavedSearch>>(SavedSearches.new);

class SavedSearches extends Notifier<List<SavedSearch>> {
  static const _key = 'saved_searches';
  static const max = 10;

  @override
  List<SavedSearch> build() {
    final out = <SavedSearch>[];
    for (final raw in ref.watch(prefsProvider)?.getStringList(_key) ?? const <String>[]) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        out.add((name: j['name'] as String, filter: EventFilter.fromJson(j['filter'] as Map<String, dynamic>)));
      } catch (_) {
        // One unreadable entry shouldn't lose the others.
      }
    }
    return out;
  }

  bool contains(EventFilter f) => state.any((s) => _same(s.filter, f));

  void add(String name, EventFilter filter) => _save([(name: name, filter: filter), ...state.where((s) => !_same(s.filter, filter))].take(max).toList());
  void remove(SavedSearch search) => _save([...state.where((s) => s != search)]);

  static bool _same(EventFilter a, EventFilter b) => jsonEncode(a.toJson()) == jsonEncode(b.toJson());

  void _save(List<SavedSearch> list) {
    state = list;
    ref.read(prefsProvider)?.setStringList(_key, [for (final s in list) jsonEncode({'name': s.name, 'filter': s.filter.toJson()})]);
  }
}

/// A short name for a search, from what it narrows by: "Comedy, free, this weekend".
String describeFilter(EventFilter f, {String? category}) {
  final parts = [
    if (f.text.trim().isNotEmpty) '"${f.text.trim()}"',
    ?category,
    if (f.date != DateFilter.any) f.date.label.toLowerCase(),
    if (f.dayPart != null) f.dayPart!.label.toLowerCase(),
    if (f.freeOnly) words.savedSearchesFree,
    if (f.maxPricePaise != null) words.savedSearchesUpTo(f.maxPricePaise! ~/ 100),
    if (f.onlineOnly) words.savedSearchesOnline,
    if (f.inPersonOnly) words.savedSearchesInPerson,
    if (f.availableOnly) words.savedSearchesWithTicketsLeft,
    ?f.city,
  ];
  if (parts.isEmpty) return words.savedSearchesAllEvents;
  final s = parts.join(', ');
  return s[0].toUpperCase() + s.substring(1);
}
