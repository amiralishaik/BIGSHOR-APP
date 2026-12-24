import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/pressable.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'event_cover.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'event_repository.dart';
import 'package:bigshor_localization/words.dart';

/// An event in a list: cover with a date tile, then title, place and price.
class EventCard extends ConsumerWidget {
  const EventCard({super.key, required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final place = event.isOnline ? words.eventCardOnline : [?event.venueName, ?event.city].join(' · ');
    return Semantics(
      button: true,
      label: words.eventCardText(event.title, formatEventDate(event.startsAt), priceLabel(event)),
      child: Pressable(
        onTap: () => context.push('/e/${event.id}'),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: EventCover(
                  event: event,
                  child: Stack(
                    children: [
                      Positioned(right: BsSpace.md, bottom: BsSpace.md, child: DateBadge(when: event.startsAt)),
                      Positioned(right: BsSpace.sm, top: BsSpace.sm, child: SaveButton(eventId: event.id)),
                      if (eventFlag(event) case final flag?) Positioned(left: BsSpace.md, top: BsSpace.md, child: CoverTag(flag)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, BsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: BsSpace.xs),
                    Text(
                      [shortWhen(event.startsAt), if (place.isNotEmpty) place, ?event.category].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: BsSpace.sm),
                    _PriceLabel(event: event),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An event on one line, for long lists: small picture, title, when, where and price.
class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event, this.showSave = true});
  final EventSummary event;
  final bool showSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(BsRadius.card),
        onTap: () => context.push('/e/${event.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
          child: Row(
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(BsRadius.field), child: SizedBox(width: 72, height: 72, child: EventCover(event: event))),
              const SizedBox(width: BsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(formatEventDate(event.startsAt), style: muted),
                    Text([if (event.placeLine.isNotEmpty) event.placeLine, priceLabel(event)].join(' · '), style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (showSave) SaveButton(eventId: event.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sideways row of small event cards under a heading. Draws nothing when there are no events.
class EventRail extends StatelessWidget {
  const EventRail({super.key, required this.title, required this.events, this.onMore, this.padding = const EdgeInsets.symmetric(horizontal: BsSpace.lg)});
  final String title;
  final List<EventSummary> events;
  final VoidCallback? onMore;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: BsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: padding,
            child: Row(children: [
              Expanded(child: SectionTitle(title, padding: EdgeInsets.zero)),
              if (onMore != null) TextButton(onPressed: onMore, child: Text(words.eventCardSeeAll, semanticsLabel: words.eventCardSeeAll2(title))),
            ]),
          ),
          const SizedBox(height: BsSpace.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: padding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: BsSpace.md,
              children: [
                for (final e in events)
                  SizedBox(
                    width: 200,
                    child: Semantics(
                      button: true,
                      label: words.eventCardText(e.title, formatEventDate(e.startsAt), priceLabel(e)),
                      onTap: () => context.push('/e/${e.id}'),
                      excludeSemantics: true,
                      child: Pressable(
                        onTap: () => context.push('/e/${e.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(BsRadius.card),
                              child: SizedBox(
                                height: 120,
                                child: EventCover(event: e, child: Align(alignment: Alignment.bottomLeft, child: Padding(padding: const EdgeInsets.all(BsSpace.sm), child: CoverTag(shortWhen(e.startsAt))))),
                              ),
                            ),
                            const SizedBox(height: BsSpace.sm),
                            Text(e.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                            Text(
                              [e.isOnline ? words.eventCardOnline : e.city ?? '', priceLabel(e)].where((s) => s.isNotEmpty).join(' · '),
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "From ₹499", or why it can't be booked.
String priceLabel(EventSummary e) => switch (e.saleState) {
      SaleState.cancelled => words.eventCardCancelled,
      SaleState.ended => words.eventCardEnded,
      SaleState.soldOut => words.eventCardSoldOut,
      SaleState.over => words.eventCardBookingClosed,
      SaleState.notStarted => words.eventCardOnSaleSoon,
      SaleState.onSale => e.fromPricePaise == 0 ? (e.tiers.where((t) => t.onSale).every((t) => t.pricePaise == 0) ? words.eventCardFree : words.eventCardFromFree) : words.eventCardFrom(formatPaise(e.fromPricePaise!)),
    };

/// The one thing most worth knowing at a glance, or null: it's on now, nearly full, or just added.
String? eventFlag(EventSummary e) {
  if (e.isLive) return words.eventCardHappeningNow;
  if (e.saleState != SaleState.onSale) return null;
  if (e.ticketsLeft <= 10) return words.eventCardOnlyTicketsLeft(e.ticketsLeft, formatCount(e.ticketsLeft));
  return e.isNew ? words.eventCardNew : null;
}

/// Heart that saves an event for later.
class SaveButton extends ConsumerWidget {
  const SaveButton({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedEventsProvider).value?.contains(eventId) ?? false;
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: saved ? words.eventCardRemoveFromSaved : words.eventCardSaveEvent,
        icon: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: saved ? BsLightColors.accent : BsLightColors.textPrimary),
        onPressed: () {
          BsHaptics.tick();
          runWithFeedback(context, () => ref.read(savedEventsProvider.notifier).toggle(eventId));
        },
      ),
    );
  }
}

class _PriceLabel extends StatelessWidget {
  const _PriceLabel({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (bg, fg) = switch (event.saleState) {
      SaleState.cancelled => (scheme.error.withValues(alpha: 0.12), scheme.error),
      SaleState.onSale || SaleState.notStarted => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _ => (scheme.outline, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(BsRadius.chip)),
      child: Text(priceLabel(event), style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700)),
    );
  }
}
