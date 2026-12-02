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

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(_searchResultsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.md),
            child: TextField(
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
