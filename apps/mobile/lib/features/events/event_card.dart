import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.g.dart';
import 'event_models.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = event.fromPricePaise;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/e/${event.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: event.coverUrl == null
                  ? Container(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.celebration_outlined, size: 40, color: theme.colorScheme.primary),
                    )
                  : Image.network(event.coverUrl!, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(BsSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatEventDate(event.startsAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: BsSpace.xs),
                  Text(event.title, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: BsSpace.xs),
                  Text(
                    [event.venueName ?? (event.mode == 'online' ? 'Online' : null), event.city].whereType<String>().join(' · '),
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: BsSpace.sm),
                  Text(
                    event.isCancelled ? 'Cancelled' : price == null ? 'Sold out' : 'From ${formatPaise(price)}',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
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
