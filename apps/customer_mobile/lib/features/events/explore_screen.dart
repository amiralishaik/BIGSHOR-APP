import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'categories.dart';
import 'event_card.dart';
import 'event_filter.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'event_repository.dart';
import 'filter_sheet.dart';
import 'saved_searches.dart';
import 'package:bigshor_localization/words.dart';

final exploreFilterProvider = NotifierProvider<_FilterNotifier, EventFilter>(_FilterNotifier.new);

class _FilterNotifier extends Notifier<EventFilter> {
  @override
  EventFilter build() => const EventFilter();
  void set(EventFilter value) => state = value;
}

/// The filter behind a link such as `/explore?show=free`. Anything unknown shows everything.
EventFilter presetFilter(String? show) => switch (show) {
      'today' => const EventFilter(date: DateFilter.today),
      'tomorrow' => const EventFilter(date: DateFilter.tomorrow),
      'weekend' => const EventFilter(date: DateFilter.weekend),
      'free' => const EventFilter(freeOnly: true),
      'online' => const EventFilter(onlineOnly: true),
      'new' => const EventFilter(sort: EventSort.newest),
      _ => const EventFilter(),
    };

final exploreResultsProvider = FutureProvider<List<EventSummary>>((ref) => ref.watch(eventRepositoryProvider).search(ref.watch(exploreFilterProvider)));

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery, this.initialCategory, this.initialShow});

  /// A ready-made filter to start on, from Home (`/explore?show=weekend`).
  final String? initialShow;

  /// Search to run on open (`/explore?q=music`).
  final String? initialQuery;

  /// Category slug to start on, from a chip on Home (`/explore?c=comedy`).
  final String? initialCategory;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  final _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _applyRoute();
  }

  @override
  void didUpdateWidget(ExploreScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialQuery != old.initialQuery || widget.initialCategory != old.initialCategory || widget.initialShow != old.initialShow) _applyRoute();
  }

  /// Starts from what the link asked for. A plain visit to the tab keeps the current search.
  Future<void> _applyRoute() async {
    if (widget.initialQuery == null && widget.initialCategory == null && widget.initialShow == null) return;
    _controller.text = widget.initialQuery ?? '';
    // Providers can't be changed during build, so set the filter just after.
    await Future<void>.value();
    int? categoryId;
    if (widget.initialCategory != null) {
      try {
        final all = await ref.read(categoriesProvider.future);
        categoryId = all.where((c) => c.slug == widget.initialCategory).firstOrNull?.id;
      } catch (_) {
        // Offline: the results area shows that already.
      }
    }
    if (!mounted) return;
    ref.read(exploreFilterProvider.notifier).set(presetFilter(widget.initialShow).copyWith(text: widget.initialQuery ?? '', categoryId: () => categoryId));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(EventFilter f) => ref.read(exploreFilterProvider.notifier).set(f);

  void _onTyped(String v) {
    setState(() {}); // the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _set(ref.read(exploreFilterProvider).copyWith(text: v)));
  }

  void _submit(String v) {
    _debounce?.cancel();
    _controller.text = v;
    _focus.unfocus();
    ref.read(recentSearchesProvider.notifier).add(v);
    _set(ref.read(exploreFilterProvider).copyWith(text: v));
  }

  Future<void> _openFilters(EventFilter filter, List<String> cities) async {
    final f = await showFilterSheet(context, filter, cities: cities);
    if (f != null && mounted) _set(f);
  }

  void _runSaved(SavedSearch s) {
    _controller.text = s.filter.text;
    _focus.unfocus();
    _set(s.filter);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(exploreFilterProvider);
    final results = ref.watch(exploreResultsProvider);
    final recent = ref.watch(recentSearchesProvider);
    final saved = ref.watch(savedSearchesProvider);
    final compact = ref.watch(compactListProvider);
    final all = ref.watch(upcomingEventsProvider).value ?? const <EventSummary>[];
    final cities = {for (final e in all) if (!e.isOnline && (e.city ?? '').isNotEmpty) e.city!}.toList()..sort();
    final category = (ref.watch(categoriesProvider).value ?? const <EventCategory>[]).where((c) => c.id == filter.categoryId).firstOrNull;
    final columns = WindowSize.of(context) == WindowSize.compact ? 1 : 2;
    final typed = _controller.text.trim().toLowerCase();
    final searching = filter.isActive || filter.text.trim().isNotEmpty;
    // Titles that match while typing, from events already on the phone.
    final titles = !_focus.hasFocus || typed.length < 2 ? const <EventSummary>[] : all.where((e) => e.title.toLowerCase().split(' ').any((w) => w.startsWith(typed)) || e.title.toLowerCase().startsWith(typed)).take(4).toList();
    final list = results.value ?? const <EventSummary>[];
    // Day headings only make sense when the list is in date order.
    final groups = filter.sort == EventSort.soonest ? groupByWhen(list) : [(label: '', events: list)];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(exploreResultsProvider.future),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: ScreenHeader(
                  title: words.exploreExplore,
                  trailing: IconButton(
                    tooltip: compact ? words.exploreShowBigCards : words.exploreShowACompactList,
                    icon: Icon(compact ? Icons.view_agenda_outlined : Icons.view_list_rounded),
                    onPressed: () => ref.read(compactListProvider.notifier).set(!compact),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: words.exploreComedyStartupsTrekking,
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: words.exploreClearSearch,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _controller.clear();
                                _onTyped('');
                              },
                            ),
                    ),
                    onChanged: _onTyped,
                    onSubmitted: _submit,
                  ),
                ),
              ),
              if (titles.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                    child: Column(children: [
                      for (final e in titles)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_rounded),
                          title: Text(e.title),
                          subtitle: Text(formatEventDate(e.startsAt)),
                          onTap: () => context.push('/e/${e.id}'),
                        ),
                    ]),
                  ),
                ),
              if (_focus.hasFocus && _controller.text.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (recent.isNotEmpty) ...[
                          Row(children: [
                            Expanded(child: Text(words.exploreRecentSearches, style: Theme.of(context).textTheme.labelMedium)),
                            TextButton(onPressed: ref.read(recentSearchesProvider.notifier).clear, child: Text(words.exploreClear)),
                          ]),
                          for (final q in recent)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.history_rounded),
                              title: Text(q),
                              trailing: IconButton(tooltip: words.exploreRemove(q), icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => ref.read(recentSearchesProvider.notifier).remove(q)),
                              onTap: () => _submit(q),
                            ),
                        ],
                        const SizedBox(height: BsSpace.sm),
                        Text(words.exploreTry, style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: BsSpace.xs),
                        Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
                          for (final q in _ideas) ActionChip(label: Text(q), onPressed: () => _submit(q)),
                        ]),
                      ],
                    ),
                  ),
                ),
              if (saved.isNotEmpty)
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, 0),
                    child: Row(spacing: BsSpace.sm, children: [
                      for (final s in saved)
                        InputChip(
                          avatar: const Icon(Icons.bookmark_rounded, size: 18),
                          label: Text(s.name),
                          onPressed: () => _runSaved(s),
                          deleteButtonTooltipMessage: words.exploreRemoveThisSavedSearch,
                          onDeleted: () => ref.read(savedSearchesProvider.notifier).remove(s),
                        ),
                    ]),
                  ),
                ),
              SliverToBoxAdapter(child: _Filters(filter: filter, onChanged: _set, onOpen: () => _openFilters(filter, cities))),
              if (results.hasValue && list.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.sm, BsSpace.sm),
                    child: Row(children: [
                      Expanded(child: Semantics(liveRegion: true, child: Text(words.exploreEvents(list.length, formatCount(list.length)), style: Theme.of(context).textTheme.labelLarge))),
                      if (searching && !ref.watch(savedSearchesProvider.notifier).contains(filter))
                        TextButton.icon(
                          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                          label: Text(words.exploreSaveThisSearch),
                          onPressed: () {
                            ref.read(savedSearchesProvider.notifier).add(describeFilter(filter, category: category?.name), filter);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words.exploreSearchSavedOnThisPhone)));
                          },
                        ),
                    ]),
                  ),
                ),
              if (category != null && categoryGuide(slug: category.slug) != null)
                SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg), child: CategoryGuideCard(guide: categoryGuide(slug: category.slug)!))),
              if (list.isNotEmpty)
                for (final g in groups) ...[
                  if (g.label.isNotEmpty) SliverToBoxAdapter(child: SectionTitle(g.label, count: g.events.length, padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, BsSpace.md))),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.xl),
                    sliver: SliverList.separated(
                      itemCount: (g.events.length / columns).ceil(),
                      separatorBuilder: (_, _) => SizedBox(height: compact ? BsSpace.xs : BsSpace.lg),
                      itemBuilder: (_, row) => Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var c = 0; c < columns; c++) ...[
                            if (c > 0) const SizedBox(width: BsSpace.lg),
                            Expanded(
                              child: row * columns + c < g.events.length
                                  ? (compact ? EventRow(event: g.events[row * columns + c]) : EventCard(event: g.events[row * columns + c]))
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ]
              else
                SliverToBoxAdapter(
                  child: AsyncView(
                    value: results,
                    onRetry: () => ref.invalidate(exploreResultsProvider),
                    builder: (_) => searching
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: words.exploreNoMatchingEvents,
                            message: filter.activeCount > 0 ? words.exploreYouHaveFiltersOnRemove(filter.activeCount, formatCount(filter.activeCount)) : words.exploreTryADifferentWord,
                            actionLabel: words.exploreShowAllEvents,
                            onAction: () {
                              _controller.clear();
                              _set(EventFilter(sort: filter.sort));
                            },
                          )
                        : EmptyState(icon: Icons.event_busy_outlined, title: words.exploreNoUpcomingEventsYet, message: words.exploreNewEventsAreAddedEvery),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Searches that work in any city, for when the box is empty.
List<String> get _ideas => [words.exploreLiveMusic, words.exploreStandUp, words.explorePottery, words.exploreStartups, words.exploreFootball, words.exploreTrek, words.exploreFood, words.exploreOpenMic];

/// What to expect at this kind of event. Folded until tapped, so the events stay in view.
class CategoryGuideCard extends StatelessWidget {
  const CategoryGuideCard({super.key, required this.guide});
  final CategoryGuide guide;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          leading: const Icon(Icons.lightbulb_outline_rounded),
          title: Text(words.exploreNewTo(guide.name.toLowerCase())),
          subtitle: Text(guide.line),
          childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(guide.expect),
            const SizedBox(height: BsSpace.md),
            Text(words.exploreBring, style: const TextStyle(fontWeight: FontWeight.w700)),
            for (final b in guide.bring) Text('• $b'),
            const SizedBox(height: BsSpace.md),
            Text(words.exploreFirstTime, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(guide.firstTime),
          ],
        ),
      );
}

/// The Filters button, sort and quick chips in one scrolling row, then the filters that are on.
class _Filters extends ConsumerWidget {
  const _Filters({required this.filter, required this.onChanged, required this.onOpen});
  final EventFilter filter;
  final ValueChanged<EventFilter> onChanged;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final n = filter.activeCount;
    Widget row(List<Widget> chips) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: Row(spacing: BsSpace.sm, children: chips),
        );
    // Filters without a quick chip get one here, so everything that is on can be seen and removed.
    final extra = <(String, EventFilter)>[
      if (filter.date == DateFilter.month || filter.date == DateFilter.week || filter.date == DateFilter.custom) (datesLabel(filter), filter.copyWith(date: DateFilter.any)),
      if (filter.dayPart != null) (filter.dayPart!.label, filter.copyWith(dayPart: () => null)),
      if (filter.maxPricePaise != null) (words.exploreUpTo(formatPaise(filter.maxPricePaise!)), filter.copyWith(maxPricePaise: () => null)),
      if (filter.inPersonOnly) (words.exploreInPerson, filter.copyWith(inPersonOnly: false)),
      if (filter.availableOnly) (words.exploreTicketsLeft, filter.copyWith(availableOnly: false)),
      if (filter.city != null) (filter.city!, filter.copyWith(city: () => null)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row([
            ActionChip(
              avatar: const Icon(Icons.tune_rounded, size: 18),
              label: Text(n == 0 ? words.exploreFilters : words.exploreFilters2(n)),
              tooltip: n == 0 ? words.exploreFilters : words.exploreFiltersOn(n),
              onPressed: onOpen,
            ),
            PopupMenuButton<EventSort>(
              tooltip: words.exploreSort,
              initialValue: filter.sort,
              onSelected: (s) => onChanged(filter.copyWith(sort: s)),
              itemBuilder: (_) => [for (final s in EventSort.values) PopupMenuItem(value: s, child: Text(s.label))],
              child: Chip(avatar: const Icon(Icons.swap_vert_rounded, size: 18), label: Text(filter.sort.label)),
            ),
            for (final (label, without) in extra)
              InputChip(label: Text(label), selected: true, showCheckmark: false, onDeleted: () => onChanged(without), deleteButtonTooltipMessage: words.exploreRemove2(label)),
            for (final d in const [DateFilter.today, DateFilter.tomorrow, DateFilter.weekend])
              FilterChip(
                label: Text(d.label),
                selected: filter.date == d,
                onSelected: (on) => onChanged(filter.copyWith(date: on ? d : DateFilter.any)),
              ),
            FilterChip(label: Text(words.exploreFree), selected: filter.freeOnly, onSelected: (on) => onChanged(filter.copyWith(freeOnly: on, maxPricePaise: on ? () => null : null))),
            FilterChip(label: Text(words.exploreOnline), selected: filter.onlineOnly, onSelected: (on) => onChanged(filter.copyWith(onlineOnly: on))),
          ]),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: BsSpace.xs),
            row([
              for (final c in categories)
                FilterChip(
                  label: Text(c.name),
                  selected: filter.categoryId == c.id,
                  onSelected: (on) => onChanged(filter.copyWith(categoryId: () => on ? c.id : null)),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}
