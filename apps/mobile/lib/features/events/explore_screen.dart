import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/prefs.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/adaptive_scaffold.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';
import 'event_card.dart';
import 'event_filter.dart';
import 'event_models.dart';
import 'event_repository.dart';

final exploreFilterProvider = NotifierProvider<_FilterNotifier, EventFilter>(_FilterNotifier.new);

class _FilterNotifier extends Notifier<EventFilter> {
  @override
  EventFilter build() => const EventFilter();
  void set(EventFilter value) => state = value;
}

final exploreResultsProvider = FutureProvider<List<EventSummary>>((ref) => ref.watch(eventRepositoryProvider).search(ref.watch(exploreFilterProvider)));

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery, this.initialCategory});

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
    if (widget.initialQuery != old.initialQuery || widget.initialCategory != old.initialCategory) _applyRoute();
  }

  /// Starts from what the link asked for. A plain visit to the tab keeps the current search.
  Future<void> _applyRoute() async {
    if (widget.initialQuery == null && widget.initialCategory == null) return;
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
    ref.read(exploreFilterProvider.notifier).set(EventFilter(text: widget.initialQuery ?? '', categoryId: categoryId));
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

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(exploreFilterProvider);
    final results = ref.watch(exploreResultsProvider);
    final recent = ref.watch(recentSearchesProvider);
    final columns = WindowSize.of(context) == WindowSize.compact ? 1 : 2;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(exploreResultsProvider.future),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(child: ScreenHeader(title: 'Explore')),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Comedy, startups, trekking…',
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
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
              if (_focus.hasFocus && _controller.text.isEmpty && recent.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Expanded(child: Text('Recent searches', style: Theme.of(context).textTheme.labelMedium)),
                          TextButton(onPressed: ref.read(recentSearchesProvider.notifier).clear, child: const Text('Clear')),
                        ]),
                        for (final q in recent)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.history_rounded),
                            title: Text(q),
                            onTap: () => _submit(q),
                          ),
                      ],
                    ),
                  ),
                ),
              SliverToBoxAdapter(child: _Filters(filter: filter, onChanged: _set)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, 120),
                sliver: results.hasValue && results.value!.isNotEmpty
                    ? SliverList.separated(
                        itemCount: (results.value!.length / columns).ceil(),
                        separatorBuilder: (_, _) => const SizedBox(height: BsSpace.lg),
                        itemBuilder: (_, row) => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var c = 0; c < columns; c++) ...[
                              if (c > 0) const SizedBox(width: BsSpace.lg),
                              Expanded(
                                child: row * columns + c < results.value!.length ? EventCard(event: results.value![row * columns + c]) : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      )
                    : SliverToBoxAdapter(
                        child: AsyncView(
                          value: results,
                          onRetry: () => ref.invalidate(exploreResultsProvider),
                          builder: (_) => filter.isActive || filter.text.trim().isNotEmpty
                              ? EmptyState(
                                  icon: Icons.search_off_rounded,
                                  title: 'No matching events',
                                  message: 'Try a different word, or remove a filter.',
                                  actionLabel: 'Show all events',
                                  onAction: () {
                                    _controller.clear();
                                    _set(EventFilter(sort: filter.sort));
                                  },
                                )
                              : const EmptyState(icon: Icons.event_busy_outlined, title: 'No upcoming events yet', message: 'New events are added every week.'),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sort and filter chips in one scrolling row, then categories in another.
class _Filters extends ConsumerWidget {
  const _Filters({required this.filter, required this.onChanged});
  final EventFilter filter;
  final ValueChanged<EventFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    Widget row(List<Widget> chips) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: Row(spacing: BsSpace.sm, children: chips),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row([
            PopupMenuButton<EventSort>(
              tooltip: 'Sort',
              initialValue: filter.sort,
              onSelected: (s) => onChanged(filter.copyWith(sort: s)),
              itemBuilder: (_) => [for (final s in EventSort.values) PopupMenuItem(value: s, child: Text(s.label))],
              child: Chip(avatar: const Icon(Icons.swap_vert_rounded, size: 18), label: Text(filter.sort.label)),
            ),
            for (final d in DateFilter.values.skip(1))
              FilterChip(
                label: Text(d.label),
                selected: filter.date == d,
                onSelected: (on) => onChanged(filter.copyWith(date: on ? d : DateFilter.any)),
              ),
            FilterChip(label: const Text('Free'), selected: filter.freeOnly, onSelected: (on) => onChanged(filter.copyWith(freeOnly: on))),
            FilterChip(label: const Text('Online'), selected: filter.onlineOnly, onSelected: (on) => onChanged(filter.copyWith(onlineOnly: on))),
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
