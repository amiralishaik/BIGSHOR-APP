import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/links.dart';
import '../../core/supabase.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/adaptive_scaffold.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/shape_chip.dart';
import '../notifications/notifications_screen.dart';
import 'event_card.dart';
import 'event_cover.dart';
import 'event_filter.dart';
import 'event_models.dart';
import 'event_repository.dart';

/// Categories on Home. Each opens Explore filtered to that category; the slugs match the database.
final _categories = [
  (label: 'Concerts', slug: 'concerts', icon: Icons.music_note_rounded, shape: MaterialShapes.cookie6Sided, color: const Color(0xFF3B2FD9)),
  (label: 'Comedy', slug: 'comedy', icon: Icons.sentiment_very_satisfied_rounded, shape: MaterialShapes.clover4Leaf, color: const Color(0xFFE8473B)),
  (label: 'Business', slug: 'business', icon: Icons.handshake_rounded, shape: MaterialShapes.gem, color: const Color(0xFF7B3FE4)),
  (label: 'Workshops', slug: 'workshops', icon: Icons.auto_awesome_rounded, shape: MaterialShapes.pill, color: const Color(0xFFC77A00)),
  (label: 'Meetups', slug: 'meetups', icon: Icons.groups_rounded, shape: MaterialShapes.sunny, color: const Color(0xFF0B7FA3)),
  (label: 'Sports', slug: 'sports', icon: Icons.sports_soccer_rounded, shape: MaterialShapes.arch, color: const Color(0xFF1F9D55)),
  (label: 'Outdoors', slug: 'outdoors', icon: Icons.terrain_rounded, shape: MaterialShapes.clover4Leaf, color: const Color(0xFF3B2FD9)),
  (label: 'Exhibitions', slug: 'exhibitions', icon: Icons.museum_rounded, shape: MaterialShapes.cookie6Sided, color: const Color(0xFFE8473B)),
];

/// The city Home shows. Starts as the one on your profile; null means every city.
final homeCityProvider = NotifierProvider<_HomeCity, String?>(_HomeCity.new);

class _HomeCity extends Notifier<String?> {
  @override
  String? build() {
    final city = (ref.watch(myProfileProvider).value?['city'] as String?)?.trim();
    return city == null || city.isEmpty ? null : city;
  }

  void set(String? city) => state = city;
}

const _titlePad = EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.md);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider);
    final news = ref.watch(latestNewsProvider);
    final city = ref.watch(homeCityProvider);
    final wide = WindowSize.of(context) != WindowSize.compact;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(latestNewsProvider);
            ref.invalidate(notificationsProvider);
            // Wait for the events, so the spinner stays until there's something new to see.
            try {
              ref.invalidate(upcomingEventsProvider);
              await ref.read(upcomingEventsProvider.future);
            } catch (_) {
              // The list below shows the error.
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, BsSpace.md, 0, BsSpace.xl),
            children: [
              const _Header(),
              const SizedBox(height: BsSpace.lg),
              SizedBox(
                height: 60 + MediaQuery.textScalerOf(context).scale(24),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: BsSpace.md),
                  itemBuilder: (_, i) {
                    final c = _categories[i];
                    return SizedBox(
                      width: 72,
                      child: ShapeChip(
                        shape: c.shape,
                        color: c.color,
                        icon: c.icon,
                        label: c.label,
                        onTap: () => context.go('/explore?c=${c.slug}'),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: BsSpace.xl),
              AsyncView(
                value: events,
                onRetry: () => ref.invalidate(upcomingEventsProvider),
                isEmpty: (list) => list.isEmpty,
                empty: const EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'No upcoming events yet',
                  message: 'New events are added every week. Pull down to check again.',
                ),
                builder: (all) {
                  final cities = {for (final e in all) if (!e.isOnline && (e.city ?? '').isNotEmpty) e.city!}.toList()..sort();
                  final list = eventsForCity(all, city);
                  // Picked by the BIGSHOR team first, then the soonest.
                  final featured = [...list.where((e) => e.isFeatured), ...list.where((e) => !e.isFeatured)].take(5).toList();
                  final rest = list.where((e) => !featured.contains(e)).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CityPicker(city: city, cities: cities, onChanged: ref.read(homeCityProvider.notifier).set),
                      if (list.isEmpty)
                        EmptyState(
                          icon: Icons.location_city_rounded,
                          title: 'Nothing in $city yet',
                          message: all.length == 1 ? 'There is 1 event in another city.' : 'There are ${all.length} events in other cities.',
                          actionLabel: 'Show all cities',
                          onAction: () => ref.read(homeCityProvider.notifier).set(null),
                        ),
                      _Featured(events: featured, wide: wide),
                      if (rest.isNotEmpty) ...[
                        const SizedBox(height: BsSpace.xl),
                        SectionTitle(padding: _titlePad, city == null ? 'Coming up' : 'Happening near you'),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                          child: _Grid(columns: wide ? 2 : 1, children: [for (final e in rest) EventCard(event: e)]),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: BsSpace.xl),
              AsyncView(
                value: news,
                isEmpty: (list) => list.isEmpty,
                empty: const SizedBox.shrink(),
                builder: (list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(padding: _titlePad, 'BIGSHOR News'),
                    for (final a in list) _NewsRow(article: a),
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

/// Time-of-day greeting with the person's first name, and a search pill that opens Explore.
class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = (ref.watch(myProfileProvider).value?['full_name'] as String?)?.trim().split(' ').first;
    final unread = ref.watch(unreadNotificationsProvider);
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('BIGSHOR', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800))),
              IconButton(tooltip: 'Saved events', onPressed: () => context.push('/saved'), icon: const Icon(Icons.favorite_border_rounded)),
              IconButton(
                tooltip: unread == 0 ? 'Notifications' : 'Notifications, $unread unread',
                onPressed: () => context.push('/notifications'),
                icon: unread == 0 ? const Icon(Icons.notifications_none_rounded) : Badge.count(count: unread, child: const Icon(Icons.notifications_rounded)),
              ),
            ],
          ),
          Text(name == null || name.isEmpty ? greeting : '$greeting, $name', style: theme.textTheme.headlineSmall),
          const SizedBox(height: BsSpace.md),
          Semantics(
            button: true,
            label: 'Search events',
            onTap: () => context.go('/explore'),
            excludeSemantics: true,
            child: Material(
              color: theme.colorScheme.surfaceContainerHighest,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                // Opens Explore, which has the real search field and results.
                onTap: () => context.go('/explore'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: 14),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: BsSpace.md),
                      Expanded(
                        child: Text(
                          'Comedy, gigs, meetups…',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The city button above the events, to look at another city or all of them.
class _CityPicker extends StatelessWidget {
  const _CityPicker({required this.city, required this.cities, required this.onChanged});
  final String? city;
  final List<String> cities;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.sm),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: PopupMenuButton<String>(
            tooltip: 'Choose a city',
            onSelected: (v) => onChanged(v.isEmpty ? null : v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: '', child: Text('All cities')),
              for (final c in cities) PopupMenuItem(value: c, child: Text(c)),
            ],
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: BsSpace.md, vertical: BsSpace.xs),
              decoration: ShapeDecoration(shape: StadiumBorder(side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.place_outlined, size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: BsSpace.sm),
                  Flexible(child: Text(city ?? 'All cities', overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge)),
                  const Icon(Icons.arrow_drop_down_rounded),
                ],
              ),
            ),
          ),
        ),
      );
}

/// A story from news.bigshor.com. Opens in the browser.
class _NewsRow extends StatelessWidget {
  const _NewsRow({required this.article});
  final Map<String, dynamic> article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = article['image_url'] as String?;
    final when = DateTime.tryParse((article['published_at'] as String?) ?? '');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.xs),
      title: Text(article['title'] as String, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [if (when != null) timeAgo(when), if (article['summary'] != null) article['summary'] as String].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: image == null
          ? const Icon(Icons.open_in_new_rounded, size: 20)
          : ClipRRect(
              borderRadius: BorderRadius.circular(BsRadius.field),
              child: Image.network(image, width: 72, height: 72, cacheWidth: 216, fit: BoxFit.cover, excludeFromSemantics: true, errorBuilder: (_, _, _) => const SizedBox(width: 72, height: 72, child: Icon(Icons.article_outlined))),
            ),
      onTap: () => openLink(context, article['url'] as String),
    );
  }
}

/// The top events as a Material carousel: one large item with smaller ones peeking.
class _Featured extends StatelessWidget {
  const _Featured({required this.events, required this.wide});
  final List<EventSummary> events;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: wide ? 300 : 220,
      child: CarouselView.weighted(
        flexWeights: wide ? const [3, 2, 1] : const [6, 2, 1],
        itemSnapping: true,
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.xs),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.card)),
        onTap: (i) => context.push('/e/${events[i].id}'),
        children: [for (final e in events) _FeaturedItem(event: e)],
      ),
    );
  }
}

class _FeaturedItem extends StatelessWidget {
  const _FeaturedItem({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final price = event.fromPricePaise;
    return EventCover(
      event: event,
      child: LayoutBuilder(
        // Narrow items (the peeking ones) show only the art.
        builder: (context, box) => box.maxWidth < 160
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.all(BsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CoverTag(shortWhen(event.startsAt)),
                    const SizedBox(height: BsSpace.sm),
                    Text(event.title, style: AppTheme.display(22, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: BsSpace.xs),
                    Text(
                      [event.venueName ?? event.city, if (price != null) 'from ${formatPaise(price)}'].whereType<String>().join(' · '),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Simple grid of equal columns that sizes to its content.
class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});
  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: BsSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) const SizedBox(width: BsSpace.lg),
              Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink()),
            ],
          ],
        ),
      ));
    }
    return Column(children: rows);
  }
}
