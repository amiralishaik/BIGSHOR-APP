import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'event_card.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'event_repository.dart';
import 'package:bigshor_localization/words.dart';

/// Loaded when the screen opens. Un-saving hides a card at once without loading again.
final _savedListProvider = FutureProvider.autoDispose<List<EventSummary>>((ref) async {
  final ids = await ref.read(savedEventsProvider.future);
  return ref.watch(eventRepositoryProvider).byIds(ids);
});

enum SavedOrder {
  soonest,
  cheapest,
  az;

  String get label => switch (this) {
        SavedOrder.soonest => words.savedSoonest,
        SavedOrder.cheapest => words.savedCheapest,
        SavedOrder.az => words.savedAToZ,
      };
}

/// Events still to come in the chosen order, then the ones that are over, newest first.
({List<EventSummary> upcoming, List<EventSummary> past}) arrangeSaved(List<EventSummary> all, SavedOrder order) {
  int price(EventSummary e) => e.tiers.isEmpty ? 1 << 40 : e.tiers.map((t) => t.pricePaise).reduce((a, b) => a < b ? a : b);
  final upcoming = all.where((e) => !e.isPast).toList()
    ..sort(
      (a, b) => switch (order) {
        SavedOrder.soonest => a.startsAt.compareTo(b.startsAt),
        SavedOrder.cheapest => price(a).compareTo(price(b)),
        SavedOrder.az => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      },
    );
  return (upcoming: upcoming, past: all.where((e) => e.isPast).toList()..sort((a, b) => b.startsAt.compareTo(a.startsAt)));
}

/// The saved list as text to send to friends.
String savedAsText(List<EventSummary> events) =>
    [words.savedEventsIWantToGo, for (final e in events) '${e.title}\n${formatEventDate(e.startsAt)}${e.placeLine.isEmpty ? '' : ' · ${e.placeLine}'}\n${BigshorLinks.event(e.id)}'].join('\n\n');

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  SavedOrder _order = SavedOrder.soonest;

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(savedEventsProvider).value ?? const {};
    final shown = (ref.watch(_savedListProvider).value ?? const <EventSummary>[]).where((e) => saved.contains(e.id)).toList();
    final upcoming = arrangeSaved(shown, _order).upcoming;
    return Scaffold(
      appBar: AppBar(
        title: Text(words.savedSavedEvents),
        actions: [if (upcoming.isNotEmpty) IconButton(tooltip: words.savedShareThisList, icon: const Icon(Icons.ios_share_rounded), onPressed: () => shareTextFrom(context, savedAsText(upcoming)))],
      ),
      body: AsyncView(
        value: ref.watch(_savedListProvider).whenData((l) => l.where((e) => saved.contains(e.id)).toList()),
        onRetry: () {
          ref.invalidate(savedEventsProvider);
          ref.invalidate(_savedListProvider);
        },
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.favorite_border_rounded,
          title: words.savedNothingSavedYet,
          message: words.savedTapTheHeartOnAn,
          actionLabel: words.savedFindEvents,
          onAction: () => context.go('/explore'),
        ),
        builder: (l) {
          final list = arrangeSaved(l, _order);
          final items = <Widget>[
            if (list.upcoming.length > 1)
              Wrap(
                spacing: BsSpace.sm,
                children: [for (final o in SavedOrder.values) ChoiceChip(label: Text(o.label), selected: _order == o, onSelected: (_) => setState(() => _order = o))],
              ),
            for (final e in list.upcoming) EventCard(event: e),
            if (list.past.isNotEmpty)
              SectionTitle(
                words.savedAlreadyHappened,
                count: list.past.length,
                padding: const EdgeInsets.only(top: BsSpace.lg),
              ),
            for (final e in list.past) EventCard(event: e),
          ];
          return ListView.separated(
            padding: const EdgeInsets.all(BsSpace.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: BsSpace.lg),
            itemBuilder: (_, i) => ContentWidth(child: items[i]),
          );
        },
      ),
    );
  }
}
