import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/pressable.dart';
import 'event_cover.dart';
import 'event_models.dart';

/// An event in a list: cover with a date tile, then title, place and price.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = event.fromPricePaise;
    final place = [event.venueName ?? (event.mode == 'online' ? 'Online' : null), event.city].whereType<String>().join(' · ');
    return Semantics(
      button: true,
      label: '${event.title}, ${formatEventDate(event.startsAt)}',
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
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(padding: const EdgeInsets.all(BsSpace.md), child: DateBadge(when: event.startsAt)),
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
                      [shortWhen(event.startsAt), if (place.isNotEmpty) place].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: BsSpace.sm),
                    _PriceLabel(event: event, price: price),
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

class _PriceLabel extends StatelessWidget {
  const _PriceLabel({required this.event, required this.price});
  final EventSummary event;
  final int? price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (text, bg, fg) = event.isCancelled
        ? ('Cancelled', scheme.error.withValues(alpha: 0.12), scheme.error)
        : price == null
            ? ('Sold out', scheme.outline, scheme.onSurfaceVariant)
            : ('From ${formatPaise(price!)}', scheme.primaryContainer, scheme.onPrimaryContainer);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(BsRadius.chip)),
      child: Text(text, style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700)),
    );
  }
}
