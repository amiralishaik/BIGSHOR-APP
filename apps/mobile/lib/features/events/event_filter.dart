import 'event_models.dart';

typedef EventCategory = ({int id, String name, String slug});

enum DateFilter {
  any('Any date'),
  today('Today'),
  weekend('This weekend'),
  week('Next 7 days');

  const DateFilter(this.label);
  final String label;

  /// Local start (inclusive) and end (exclusive), or null for no limit.
  ({DateTime start, DateTime end})? range(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int n) => DateTime(today.year, today.month, today.day + n);
    switch (this) {
      case any:
        return null;
      case DateFilter.today:
        return (start: now, end: day(1));
      case week:
        return (start: now, end: day(7));
      case weekend:
        // Saturday and Sunday. On a Sunday, just what's left of it.
        if (now.weekday == DateTime.sunday) return (start: now, end: day(1));
        final toSaturday = DateTime.saturday - now.weekday;
        return (start: toSaturday == 0 ? now : day(toSaturday), end: day(toSaturday + 2));
    }
  }
}

enum EventSort {
  soonest('Soonest first'),
  cheapest('Lowest price');

  const EventSort(this.label);
  final String label;
}

/// Everything Explore can narrow by.
class EventFilter {
  const EventFilter({this.text = '', this.categoryId, this.date = DateFilter.any, this.freeOnly = false, this.onlineOnly = false, this.sort = EventSort.soonest});

  final String text;
  final int? categoryId;
  final DateFilter date;
  final bool freeOnly;
  final bool onlineOnly;
  final EventSort sort;

  bool get isActive => categoryId != null || date != DateFilter.any || freeOnly || onlineOnly;

  EventFilter copyWith({String? text, int? Function()? categoryId, DateFilter? date, bool? freeOnly, bool? onlineOnly, EventSort? sort}) => EventFilter(
        text: text ?? this.text,
        categoryId: categoryId == null ? this.categoryId : categoryId(),
        date: date ?? this.date,
        freeOnly: freeOnly ?? this.freeOnly,
        onlineOnly: onlineOnly ?? this.onlineOnly,
        sort: sort ?? this.sort,
      );

  /// The parts the database query doesn't do: price lives on ticket types, not on the event.
  List<EventSummary> refine(List<EventSummary> events) {
    final out = freeOnly ? events.where((e) => e.fromPricePaise == 0).toList() : [...events];
    if (sort == EventSort.cheapest) {
      const none = 1 << 40; // nothing on sale goes last
      out.sort((a, b) {
        final byPrice = (a.fromPricePaise ?? none).compareTo(b.fromPricePaise ?? none);
        return byPrice != 0 ? byPrice : a.startsAt.compareTo(b.startsAt);
      });
    }
    return out;
  }
}

/// "live com" becomes "live:* & com:*" for Postgres. Null when there's nothing to search for.
String? prefixQuery(String input) {
  final words = input.toLowerCase().split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true)).where((w) => w.isNotEmpty);
  return words.isEmpty ? null : words.map((w) => '$w:*').join(' & ');
}

/// Events for one city, plus online ones, which are for everyone. Null means every city.
List<EventSummary> eventsForCity(List<EventSummary> events, String? city) {
  final c = city?.trim().toLowerCase() ?? '';
  if (c.isEmpty) return events;
  return events.where((e) => e.isOnline || e.city?.trim().toLowerCase() == c).toList();
}
