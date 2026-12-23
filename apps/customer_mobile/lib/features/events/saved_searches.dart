import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bigshor_core/prefs.dart';
import 'event_filter.dart';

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
    if (f.freeOnly) 'free',
    if (f.maxPricePaise != null) 'up to ₹${f.maxPricePaise! ~/ 100}',
    if (f.onlineOnly) 'online',
    if (f.inPersonOnly) 'in person',
    if (f.availableOnly) 'with tickets left',
    ?f.city,
  ];
  if (parts.isEmpty) return 'All events';
  final s = parts.join(', ');
  return s[0].toUpperCase() + s.substring(1);
}
