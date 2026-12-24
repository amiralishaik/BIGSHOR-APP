import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor_localization/words.dart';

typedef EventCategory = ({int id, String name, String slug});

enum DateFilter {
  any,
  today,
  tomorrow,
  weekend,
  week,
  month,
  custom;

  String get label => switch (this) {
        DateFilter.any => words.eventFilterAnyDate,
        DateFilter.today => words.eventFilterToday,
        DateFilter.tomorrow => words.eventFilterTomorrow,
        DateFilter.weekend => words.eventFilterThisWeekend,
        DateFilter.week => words.eventFilterNext7Days,
        DateFilter.month => words.eventFilterThisMonth,
        DateFilter.custom => words.eventFilterChooseDates,
      };

  /// Local start (inclusive) and end (exclusive), or null for no limit.
  ({DateTime start, DateTime end})? range(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int n) => DateTime(today.year, today.month, today.day + n);
    switch (this) {
      case any || custom:
        return null;
      case DateFilter.today:
        return (start: now, end: day(1));
      case tomorrow:
        return (start: day(1), end: day(2));
      case week:
        return (start: now, end: day(7));
      case month:
        return (start: now, end: DateTime(now.year, now.month + 1));
      case weekend:
        // Saturday and Sunday. On a Sunday, just what's left of it.
        if (now.weekday == DateTime.sunday) return (start: now, end: day(1));
        final toSaturday = DateTime.saturday - now.weekday;
        return (start: toSaturday == 0 ? now : day(toSaturday), end: day(toSaturday + 2));
    }
  }
}

/// When in the day an event starts, in the phone's time.
enum DayPart {
  morning(5, 12),
  afternoon(12, 17),
  evening(17, 29); // to 5 am the next day

  const DayPart(this.from, this.to);
  String get label => switch (this) {
        DayPart.morning => words.eventFilterMorning,
        DayPart.afternoon => words.eventFilterAfternoon,
        DayPart.evening => words.eventFilterEvening,
      };
  final int from;
  final int to;

  bool contains(DateTime start) {
    final h = start.toLocal().hour;
    return (h >= from && h < to) || (h + 24 >= from && h + 24 < to);
  }
}

enum EventSort {
  soonest,
  cheapest,
  priciest,
  newest,
  title;

  String get label => switch (this) {
        EventSort.soonest => words.eventFilterSoonestFirst,
        EventSort.cheapest => words.eventFilterLowestPrice,
        EventSort.priciest => words.eventFilterHighestPrice,
        EventSort.newest => words.eventFilterNewlyAdded,
        EventSort.title => words.eventFilterAToZ,
      };
}

/// Everything Explore can narrow by.
class EventFilter {
  const EventFilter({
    this.text = '',
    this.categoryId,
    this.date = DateFilter.any,
    this.from,
    this.to,
    this.freeOnly = false,
    this.onlineOnly = false,
    this.inPersonOnly = false,
    this.availableOnly = false,
    this.maxPricePaise,
    this.dayPart,
    this.city,
    this.sort = EventSort.soonest,
  });

  final String text;
  final int? categoryId;
  final DateFilter date;

  /// First and last day when [date] is [DateFilter.custom]. Both days count.
  final DateTime? from;
  final DateTime? to;
  final bool freeOnly;
  final bool onlineOnly;
  final bool inPersonOnly;
  final bool availableOnly;
  final int? maxPricePaise;
  final DayPart? dayPart;
  final String? city;
  final EventSort sort;

  bool get isActive => activeCount > 0;

  /// How many filters are on, for the badge on the filter button.
  int get activeCount => [
        categoryId != null,
        date != DateFilter.any,
        freeOnly,
        onlineOnly,
        inPersonOnly,
        availableOnly,
        maxPricePaise != null,
        dayPart != null,
        city != null,
      ].where((on) => on).length;

  /// The dates to look between, whichever way they were chosen.
  ({DateTime start, DateTime end})? range(DateTime now) {
    if (date != DateFilter.custom) return date.range(now);
    if (from == null) return null;
    final last = to ?? from!;
    return (start: DateTime(from!.year, from!.month, from!.day), end: DateTime(last.year, last.month, last.day + 1));
  }

  EventFilter copyWith({
    String? text,
    int? Function()? categoryId,
    DateFilter? date,
    DateTime? from,
    DateTime? to,
    bool? freeOnly,
    bool? onlineOnly,
    bool? inPersonOnly,
    bool? availableOnly,
    int? Function()? maxPricePaise,
    DayPart? Function()? dayPart,
    String? Function()? city,
    EventSort? sort,
  }) =>
      EventFilter(
        text: text ?? this.text,
        categoryId: categoryId == null ? this.categoryId : categoryId(),
        date: date ?? this.date,
        from: from ?? this.from,
        to: to ?? this.to,
        freeOnly: freeOnly ?? this.freeOnly,
        // Online and in person rule each other out.
        onlineOnly: onlineOnly ?? (inPersonOnly == true ? false : this.onlineOnly),
        inPersonOnly: inPersonOnly ?? (onlineOnly == true ? false : this.inPersonOnly),
        availableOnly: availableOnly ?? this.availableOnly,
        maxPricePaise: maxPricePaise == null ? this.maxPricePaise : maxPricePaise(),
        dayPart: dayPart == null ? this.dayPart : dayPart(),
        city: city == null ? this.city : city(),
        sort: sort ?? this.sort,
      );

  /// For a search kept on the phone. Sorting is kept too; fields at their default are left out.
  Map<String, dynamic> toJson() => {
        if (text.trim().isNotEmpty) 'text': text.trim(),
        'category': ?categoryId,
        if (date != DateFilter.any) 'date': date.name,
        'from': ?from?.toIso8601String(),
        'to': ?to?.toIso8601String(),
        if (freeOnly) 'free': true,
        if (onlineOnly) 'online': true,
        if (inPersonOnly) 'in_person': true,
        if (availableOnly) 'available': true,
        'max_price': ?maxPricePaise,
        'part': ?dayPart?.name,
        'city': ?city,
        if (sort != EventSort.soonest) 'sort': sort.name,
      };

  /// Reads a kept search. Anything this version doesn't know is ignored.
  factory EventFilter.fromJson(Map<String, dynamic> j) => EventFilter(
        text: (j['text'] as String?) ?? '',
        categoryId: j['category'] as int?,
        date: DateFilter.values.asNameMap()[j['date']] ?? DateFilter.any,
        from: DateTime.tryParse((j['from'] as String?) ?? ''),
        to: DateTime.tryParse((j['to'] as String?) ?? ''),
        freeOnly: j['free'] == true,
        onlineOnly: j['online'] == true,
        inPersonOnly: j['in_person'] == true,
        availableOnly: j['available'] == true,
        maxPricePaise: j['max_price'] as int?,
        dayPart: DayPart.values.asNameMap()[j['part']],
        city: j['city'] as String?,
        sort: EventSort.values.asNameMap()[j['sort']] ?? EventSort.soonest,
      );

  /// The parts the database query doesn't do: price lives on ticket types, not on the event.
  List<EventSummary> refine(List<EventSummary> events) {
    final out = events.where((e) {
      final price = e.fromPricePaise;
      if (freeOnly && price != 0) return false;
      if (availableOnly && e.saleState != SaleState.onSale) return false;
      if (maxPricePaise != null && (price == null || price > maxPricePaise!)) return false;
      if (inPersonOnly && e.isOnline) return false;
      if (dayPart != null && !dayPart!.contains(e.startsAt)) return false;
      if (city != null && e.city?.trim().toLowerCase() != city!.trim().toLowerCase()) return false;
      return true;
    }).toList();
    int soonest(EventSummary a, EventSummary b) => a.startsAt.compareTo(b.startsAt);
    int then(int first, EventSummary a, EventSummary b) => first != 0 ? first : soonest(a, b);
    const none = 1 << 40; // nothing on sale goes last
    switch (sort) {
      case EventSort.soonest:
        break; // the query already did it
      case EventSort.cheapest:
        out.sort((a, b) => then((a.fromPricePaise ?? none).compareTo(b.fromPricePaise ?? none), a, b));
      case EventSort.priciest:
        out.sort((a, b) => then((b.fromPricePaise ?? -1).compareTo(a.fromPricePaise ?? -1), a, b));
      case EventSort.newest:
        out.sort((a, b) => then((b.publishedAt ?? DateTime(2000)).compareTo(a.publishedAt ?? DateTime(2000)), a, b));
      case EventSort.title:
        out.sort((a, b) => then(a.title.toLowerCase().compareTo(b.title.toLowerCase()), a, b));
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

/// Other events someone looking at [event] may like: same host or category first, then the same city. Soonest first.
List<EventSummary> similarEvents(EventSummary event, List<EventSummary> all, {int limit = 6}) {
  int score(EventSummary e) =>
      (e.organizerId != null && e.organizerId == event.organizerId ? 3 : 0) +
      (e.category != null && e.category == event.category ? 3 : 0) +
      (e.city != null && e.city == event.city ? 1 : 0);
  final list = [for (final e in all) if (e.id != event.id && !e.isPast && !e.isCancelled && score(e) > 0) e]
    ..sort((a, b) {
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : a.startsAt.compareTo(b.startsAt);
    });
  return list.take(limit).toList();
}

/// Splits events into Today, Tomorrow, This week and Later, in that order. Empty groups are left out.
List<({String label, List<EventSummary> events})> groupByWhen(List<EventSummary> events, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  String label(EventSummary e) {
    final s = e.startsAt.toLocal();
    final days = DateTime.utc(s.year, s.month, s.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    return days <= 0 ? words.eventFilterToday : days == 1 ? words.eventFilterTomorrow : days < 7 ? words.eventFilterThisWeek : days < 31 ? words.eventFilterThisMonth : words.eventFilterLater;
  }

  final groups = <String, List<EventSummary>>{};
  for (final e in events) {
    groups.putIfAbsent(label(e), () => []).add(e);
  }
  return [
    for (final l in [words.eventFilterToday, words.eventFilterTomorrow, words.eventFilterThisWeek, words.eventFilterThisMonth, words.eventFilterLater])
      if (groups[l] != null) (label: l, events: groups[l]!),
  ];
}
