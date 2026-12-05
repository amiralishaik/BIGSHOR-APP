import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import 'event_card.dart';
import 'event_models.dart';
import 'event_repository.dart';

final _searchQueryProvider = NotifierProvider<_Query, String>(_Query.new);

class _Query extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

final _searchResultsProvider = FutureProvider<List<EventSummary>>((ref) {
  final q = ref.watch(_searchQueryProvider).trim();
  final repo = ref.watch(eventRepositoryProvider);
  return q.isEmpty ? repo.upcoming(limit: 50) : repo.search(q);
});

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery});

  /// Search to run on open, for example from a category on Home (`/explore?q=Music`).
  final String? initialQuery;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);

  @override
  void initState() {
    super.initState();
    _apply(widget.initialQuery);
  }

  @override
  void didUpdateWidget(ExploreScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialQuery != old.initialQuery) {
      _controller.text = widget.initialQuery ?? '';
      _apply(widget.initialQuery);
    }
  }

  void _apply(String? q) {
    if (q == null) return;
    // Providers can't be changed during build, so set the query just after.
    Future.microtask(() {
      if (mounted) ref.read(_searchQueryProvider.notifier).set(q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(_searchResultsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.md),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Comedy, startups, trekking…'),
              onSubmitted: (v) => ref.read(_searchQueryProvider.notifier).set(v),
            ),
          ),
          Expanded(
            child: AsyncView(
              value: results,
              onRetry: () => ref.invalidate(_searchResultsProvider),
              isEmpty: (list) => list.isEmpty,
              empty: const EmptyState(icon: Icons.search_off, title: 'No matching events', message: 'Try a different word or a nearby city.'),
              builder: (list) => ListView.separated(
                padding: const EdgeInsets.all(BsSpace.lg),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: BsSpace.lg),
                itemBuilder: (_, i) => EventCard(event: list[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
