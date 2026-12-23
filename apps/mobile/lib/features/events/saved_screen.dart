import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';
import 'event_card.dart';
import 'event_models.dart';
import 'event_repository.dart';

/// Loaded when the screen opens. Un-saving hides a card at once without loading again.
final _savedListProvider = FutureProvider.autoDispose<List<EventSummary>>((ref) async {
  final ids = await ref.read(savedEventsProvider.future);
  return ref.watch(eventRepositoryProvider).byIds(ids);
});

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedEventsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('Saved events')),
      body: AsyncView(
        value: ref.watch(_savedListProvider).whenData((l) => l.where((e) => saved.contains(e.id)).toList()),
        onRetry: () {
          ref.invalidate(savedEventsProvider);
          ref.invalidate(_savedListProvider);
        },
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'Nothing saved yet',
          message: 'Tap the heart on an event to keep it here.',
          actionLabel: 'Find events',
          onAction: () => context.go('/explore'),
        ),
        builder: (l) => ListView.separated(
          padding: const EdgeInsets.all(BsSpace.lg),
          itemCount: l.length,
          separatorBuilder: (_, _) => const SizedBox(height: BsSpace.lg),
          itemBuilder: (_, i) => ContentWidth(child: EventCard(event: l[i])),
        ),
      ),
    );
  }
}
