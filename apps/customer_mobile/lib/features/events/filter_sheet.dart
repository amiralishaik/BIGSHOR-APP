import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'event_filter.dart';
import 'event_repository.dart';
import 'package:bigshor_localization/words.dart';

/// All filters in one place. Resolves to the new filter, or null when it was closed.
Future<EventFilter?> showFilterSheet(BuildContext context, EventFilter filter, {List<String> cities = const []}) => showModalBottomSheet<EventFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FilterSheet(filter: filter, cities: cities),
    );

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.filter, this.cities = const []});
  final EventFilter filter;
  final List<String> cities;

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late EventFilter _f = widget.filter;

  /// Price steps on the slider, in rupees. The last one means any price.
  static const _prices = [0, 100, 250, 500, 1000, 2000, 5000];

  double get _priceStep => _f.freeOnly
      ? 0
      : _f.maxPricePaise == null
          ? _prices.length.toDouble()
          : _prices.lastIndexWhere((p) => p * 100 <= _f.maxPricePaise!).toDouble();

  void _setPrice(double v) {
    final i = v.round();
    setState(() => _f = _f.copyWith(freeOnly: i == 0, maxPricePaise: () => i == 0 || i >= _prices.length ? null : _prices[i] * 100));
  }

  String get _priceLabel => _f.freeOnly ? words.filterFreeOnly : _f.maxPricePaise == null ? words.filterAnyPrice : words.filterUpTo(formatPaise(_f.maxPricePaise!));

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDateRange: _f.date == DateFilter.custom && _f.from != null && !_f.from!.isBefore(DateTime(now.year, now.month, now.day)) ? DateTimeRange(start: _f.from!, end: _f.to ?? _f.from!) : null,
      helpText: words.filterChooseDates,
      saveText: words.filterDone,
    );
    if (range != null && mounted) setState(() => _f = _f.copyWith(date: DateFilter.custom, from: range.start, to: range.end));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    Widget group(String title, List<Widget> chips) => Padding(
          padding: const EdgeInsets.only(top: BsSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
              const SizedBox(height: BsSpace.sm),
              Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: chips),
            ],
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, BsSpace.lg),
            children: [
              Row(children: [
                Expanded(child: Text(words.filterFilters, style: AppTheme.display(24))),
                TextButton(onPressed: _f.isActive ? () => setState(() => _f = EventFilter(text: _f.text, sort: _f.sort)) : null, child: Text(words.filterClearAll)),
              ]),
              group(words.filterWhen, [
                for (final d in DateFilter.values)
                  ChoiceChip(
                    label: Text(d == DateFilter.custom && _f.date == d && _f.from != null ? _datesLabel(_f.from!, _f.to ?? _f.from!) : d.label),
                    selected: _f.date == d,
                    onSelected: (_) => d == DateFilter.custom ? _pickDates() : setState(() => _f = _f.copyWith(date: d)),
                  ),
              ]),
              group(words.filterTimeOfDay, [
                for (final p in DayPart.values)
                  FilterChip(label: Text(p.label), selected: _f.dayPart == p, onSelected: (on) => setState(() => _f = _f.copyWith(dayPart: () => on ? p : null))),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: BsSpace.lg),
                child: Row(children: [
                  Expanded(child: Semantics(header: true, child: Text(words.filterPrice, style: theme.textTheme.titleMedium))),
                  Text(_priceLabel, style: theme.textTheme.labelLarge),
                ]),
              ),
              Slider(
                value: _priceStep,
                max: _prices.length.toDouble(),
                divisions: _prices.length,
                label: _priceLabel,
                semanticFormatterCallback: (_) => _priceLabel,
                onChanged: _setPrice,
              ),
              group(words.filterWhere, [
                FilterChip(label: Text(words.filterInPerson), selected: _f.inPersonOnly, onSelected: (on) => setState(() => _f = _f.copyWith(inPersonOnly: on))),
                FilterChip(label: Text(words.filterOnline), selected: _f.onlineOnly, onSelected: (on) => setState(() => _f = _f.copyWith(onlineOnly: on))),
                for (final c in {...widget.cities, ?_f.city})
                  FilterChip(label: Text(c), selected: _f.city == c, onSelected: (on) => setState(() => _f = _f.copyWith(city: () => on ? c : null))),
              ]),
              if (categories.isNotEmpty)
                group(words.filterCategory, [
                  for (final c in categories)
                    FilterChip(label: Text(c.name), selected: _f.categoryId == c.id, onSelected: (on) => setState(() => _f = _f.copyWith(categoryId: () => on ? c.id : null))),
                ]),
              const SizedBox(height: BsSpace.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(words.filterOnlyEventsWithTicketsLeft),
                value: _f.availableOnly,
                onChanged: (on) => setState(() => _f = _f.copyWith(availableOnly: on)),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.xl, BsSpace.sm, BsSpace.xl, BsSpace.lg),
            child: FilledButton(onPressed: () => Navigator.pop(context, _f), child: Text(_f.isActive ? words.filterShowEventsFilters(_f.activeCount, formatCount(_f.activeCount)) : words.filterShowAllEvents)),
          ),
        ),
      ],
    );
  }
}

/// "14 Dec" or "14 Dec to 16 Dec"
String _datesLabel(DateTime from, DateTime to) => from == to ? _short(from) : words.filterTo(_short(from), _short(to));
String _short(DateTime d) => formatDay(d).replaceFirst(RegExp(r' \d{4}$'), '');

/// The dates a custom filter covers, in words.
String datesLabel(EventFilter f) => f.date == DateFilter.custom && f.from != null ? _datesLabel(f.from!, f.to ?? f.from!) : f.date.label;
