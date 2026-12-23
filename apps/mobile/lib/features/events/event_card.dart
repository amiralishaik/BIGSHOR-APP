import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/screen_header.dart';
import 'event_cover.dart';
import 'event_models.dart';
import 'event_repository.dart';

/// An event in a list: cover with a date tile, then title, place and price.
class EventCard extends ConsumerWidget {
  const EventCard({super.key, required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final place = event.isOnline ? 'Online' : [?event.venueName, ?event.city].join(' · ');
    return Semantics(
      button: true,
      label: '${event.title}, ${formatEventDate(event.startsAt)}, ${priceLabel(event)}',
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

/// "From ₹499", or why it can't be booked.
String priceLabel(EventSummary e) => switch (e.saleState) {
      SaleState.cancelled => 'Cancelled',
      SaleState.ended => 'Ended',
      SaleState.soldOut => 'Sold out',
      SaleState.over => 'Booking closed',
      SaleState.notStarted => 'On sale soon',
      SaleState.onSale => e.fromPricePaise == 0 ? (e.tiers.where((t) => t.onSale).every((t) => t.pricePaise == 0) ? 'Free' : 'From free') : 'From ${formatPaise(e.fromPricePaise!)}',
    };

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
        tooltip: saved ? 'Remove from saved' : 'Save event',
        icon: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: saved ? BsLightColors.accent : BsLightColors.textPrimary),
        onPressed: () {
          HapticFeedback.selectionClick();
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
