import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import 'event_card.dart';
import 'event_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider);
    final news = ref.watch(latestNewsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('BIGSHOR')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(upcomingEventsProvider);
          ref.invalidate(latestNewsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [
            Text('Happening near you', style: theme.textTheme.headlineSmall),
            const SizedBox(height: BsSpace.md),
            AsyncView(
              value: events,
              onRetry: () => ref.invalidate(upcomingEventsProvider),
              isEmpty: (list) => list.isEmpty,
              empty: const EmptyState(
                icon: Icons.event_busy_outlined,
                title: 'No events in your city yet',
                message: 'New events are added every week. Check Explore for online events.',
              ),
              builder: (list) => Column(
                children: [
                  for (final e in list) ...[EventCard(event: e), const SizedBox(height: BsSpace.lg)],
                ],
              ),
            ),
            const SizedBox(height: BsSpace.xl),
            Text('BIGSHOR News', style: theme.textTheme.headlineSmall),
            const SizedBox(height: BsSpace.md),
            AsyncView(
              value: news,
              isEmpty: (list) => list.isEmpty,
              empty: const SizedBox.shrink(),
              builder: (list) => Column(
                children: [
                  for (final a in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(a['title'] as String),
                      subtitle: a['summary'] == null ? null : Text(a['summary'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                      // Reader view and save/share come next; for now articles open on news.bigshor.com.
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
