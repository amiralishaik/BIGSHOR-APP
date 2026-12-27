import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import '../notifications/notifications_screen.dart';
import '../tickets/tickets_screen.dart';
import 'categories.dart';
import 'event_card.dart';
import 'event_cover.dart';
import 'event_filter.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'community_repository.dart' hide Row;
import 'event_repository.dart';
import 'package:bigshor_localization/words.dart';

/// The city Home shows, remembered on this phone. Starts as the one on your profile; null means every city.
final homeCityProvider = NotifierProvider<_HomeCity, String?>(_HomeCity.new);

class _HomeCity extends Notifier<String?> {
  static const _key = 'home_city';
  static const _everywhere = '*';

  @override
  String? build() {
    final kept = ref.watch(prefsProvider)?.getString(_key);
    if (kept != null) return kept == _everywhere ? null : kept;
    final city = (ref.watch(myProfileProvider).value?['city'] as String?)?.trim();
    return city == null || city.isEmpty ? null : city;
  }

  void set(String? city) {
    state = city;
    ref.read(prefsProvider)?.setString(_key, city ?? _everywhere);
  }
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
              const _Banner(),
              const _UpNext(),
              const SizedBox(height: BsSpace.lg),
              SizedBox(
                height: 60 + MediaQuery.textScalerOf(context).scale(24),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                  itemCount: categoryLooks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: BsSpace.md),
                  itemBuilder: (_, i) {
                    final c = categoryLooks[i];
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
              const SizedBox(height: BsSpace.md),
              const _QuickPicks(),
              const SizedBox(height: BsSpace.xl),
              AsyncView(
                value: events,
                onRetry: () => ref.invalidate(upcomingEventsProvider),
                isEmpty: (list) => list.isEmpty,
                empty: EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: words.homeNoUpcomingEventsYet,
                  message: words.homeNewEventsAreAddedEvery,
                ),
                builder: (all) {
                  final cities = {for (final e in all) if (!e.isOnline && (e.city ?? '').isNotEmpty) e.city!}.toList()..sort();
                  final list = eventsForCity(all, city);
                  // Picked by the BIGSHOR team first, then the soonest.
                  final featured = [...list.where((e) => e.isFeatured), ...list.where((e) => !e.isFeatured)].take(5).toList();
                  final live = list.where((e) => e.isLive).take(8).toList();
                  final rest = list.where((e) => !featured.contains(e) && !live.contains(e)).toList();
                  final now = DateTime.now();
                  final weekend = DateFilter.weekend.range(now)!;
                  final byId = {for (final e in all) e.id: e};
                  List<EventSummary> pick(bool Function(EventSummary) test) => list.where(test).take(8).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CityPicker(city: city, cities: cities, onChanged: ref.read(homeCityProvider.notifier).set),
                      if (list.isEmpty)
                        EmptyState(
                          icon: Icons.location_city_rounded,
                          title: words.homeNothingInYet(city),
                          message: all.length == 1 ? words.homeThereIs1EventIn : words.homeThereAreEventsInOther(all.length),
                          actionLabel: words.homeShowAllCities,
                          onAction: () => ref.read(homeCityProvider.notifier).set(null),
                        ),
                      _Featured(events: featured, wide: wide),
                      EventRail(title: words.homeOnNow, events: live),
                      _PickedForYou(byId: byId),
                      EventRail(
                        title: words.homeRecentlyViewed,
                        events: [for (final id in ref.watch(recentlyViewedProvider)) if (byId[id] != null) byId[id]!],
                      ),
                      // With only a handful of events, these would repeat the same few cards.
                      if (list.length > 8) ...[
                        EventRail(
                          title: words.homeThisWeekend,
                          events: pick((e) => e.endsAt.isAfter(weekend.start) && e.startsAt.isBefore(weekend.end)),
                          onMore: () => context.go('/explore?show=weekend'),
                        ),
                        EventRail(title: words.homeFreeToJoin, events: pick((e) => e.fromPricePaise == 0), onMore: () => context.go('/explore?show=free')),
                        EventRail(title: words.homeFromYourSofa, events: pick((e) => e.isOnline), onMore: () => context.go('/explore?show=online')),
                        EventRail(title: words.homeJustAdded, events: pick((e) => e.isNew), onMore: () => context.go('/explore?show=new')),
                      ],
                      if (rest.isNotEmpty) ...[
                        const SizedBox(height: BsSpace.xl),
                        SectionTitle(padding: _titlePad, city == null ? words.homeComingUp : words.homeHappeningNearYou),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                          child: _Grid(columns: wide ? 2 : 1, children: [for (final e in rest.take(12)) EventCard(event: e)]),
                        ),
                        if (rest.length > 12)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                            child: OutlinedButton(onPressed: () => context.go('/explore'), child: Text(words.homeSeeAllEvents(list.length))),
                          ),
                      ],
                      if (cityGuide(city) case final g?) _CityGuideCard(guide: g),
                    ],
                  );
                },
              ),
              const _TipOfTheDay(),
              const _DailyTip(),
              const SizedBox(height: BsSpace.xl),
              AsyncView(
                value: news,
                isEmpty: (list) => list.isEmpty,
                empty: const SizedBox.shrink(),
                builder: (list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(padding: _titlePad, words.homeBigshorNews),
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

/// The next event someone has a ticket for, with a countdown. Shows from two weeks before.
class _UpNext extends ConsumerWidget {
  const _UpNext();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = nextTicket(ref.watch(myTicketsProvider).value ?? const [], DateTime.now());
    if (next == null) return const SizedBox.shrink();
    final event = (next['events'] as Map).cast<String, dynamic>();
    final start = DateTime.parse(event['starts_at'] as String);
    final scheme = Theme.of(context).colorScheme;
    final when = countdown(start);
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, 0),
      child: Card(
        color: scheme.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(Icons.confirmation_number_rounded, color: scheme.onPrimaryContainer),
          title: Text(event['title'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700)),
          subtitle: Text(when == null ? words.homeHappeningNow : words.homeStarts(when, formatEventDate(start)), style: TextStyle(color: scheme.onPrimaryContainer)),
          trailing: Icon(Icons.chevron_right_rounded, color: scheme.onPrimaryContainer),
          onTap: () => context.go('/tickets'),
        ),
      ),
    );
  }
}

/// The soonest event still to finish that I hold a live ticket for, if it starts within two weeks.
Map<String, dynamic>? nextTicket(List<Map<String, dynamic>> tickets, DateTime now) {
  DateTime? at(Map<String, dynamic> t, String key) => DateTime.tryParse(((t['events'] as Map?)?[key] as String?) ?? '');
  final live = [
    for (final t in tickets)
      if (t['status'] != 'cancelled' && at(t, 'starts_at') != null && (at(t, 'ends_at') ?? at(t, 'starts_at')!).isAfter(now) && at(t, 'starts_at')!.difference(now) < const Duration(days: 14)) t,
  ]..sort((a, b) => at(a, 'starts_at')!.compareTo(at(b, 'starts_at')!));
  return live.firstOrNull;
}

/// One tap to the lists people look for most.
class _QuickPicks extends StatelessWidget {
  const _QuickPicks();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
        child: Row(spacing: BsSpace.sm, children: [
          for (final (label, show) in [(words.homeToday, 'today'), (words.homeTomorrow, 'tomorrow'), (words.homeThisWeekend, 'weekend'), (words.homeFree, 'free'), (words.homeOnline, 'online')])
            ActionChip(label: Text(label), onPressed: () => context.go('/explore?show=$show')),
        ]),
      );
}

/// A short message from the BIGSHOR team. Nothing shows unless they set one.
class _Banner extends ConsumerWidget {
  const _Banner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(homeBannerProvider).value ?? const {};
    final text = [b['title'], b['body']].whereType<String>().map((t) => t.trim()).where((t) => t.isNotEmpty).join('\n');
    if (b['active'] != true || text.isEmpty) return const SizedBox.shrink();
    final link = b['link'] as String?;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, 0),
      child: NoticeBox(
        icon: Icons.campaign_outlined,
        text: text,
        action: link == null || link.isEmpty ? null : TextButton(onPressed: () => link.startsWith('/') ? context.push(link) : openLink(context, link), child: Text(words.homeOpen)),
      ),
    );
  }
}

/// Events chosen from my interests, what I saved and who I follow, each with the reason.
class _PickedForYou extends ConsumerWidget {
  const _PickedForYou({required this.byId});
  final Map<String, EventSummary> byId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picks = [
      for (final r in ref.watch(recommendedProvider).value ?? const [])
        if (byId[r['event_id']] case final e?) (e, r['reason'] as String?),
    ];
    if (picks.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: BsSpace.xl),
      SectionTitle(words.homePickedForYou, padding: _titlePad),
      RowGroup(children: [
        for (final (e, why) in picks.take(5))
          ListTile(
            title: Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text([formatEventDate(e.startsAt), if (why != null && why.isNotEmpty) why].join('\n')),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/e/${e.id}'),
          ),
        ListTile(leading: const Icon(Icons.interests_outlined), title: Text(words.homeChangeYourInterests), onTap: () => context.push('/profile/interests')),
      ]),
    ]);
  }
}

/// A tip for getting more out of an evening, with another one a tap away.
class _DailyTip extends StatefulWidget {
  const _DailyTip();

  @override
  State<_DailyTip> createState() => _DailyTipState();
}

class _DailyTipState extends State<_DailyTip> {
  late int _at = DateTime.now().difference(DateTime(2026)).inDays % BsContent.dailyTips.length;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, 0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(liveRegion: true, child: Text(BsContent.dailyTips[_at])),
              Wrap(spacing: BsSpace.sm, children: [
                TextButton(onPressed: () => setState(() => _at = (_at + 1) % BsContent.dailyTips.length), child: Text(words.homeAnotherTip)),
                TextButton(onPressed: () => context.push('/tools'), child: Text(words.homeToolsForGoingOut)),
              ]),
            ]),
          ),
        ),
      );
}

class _CityGuideCard extends StatelessWidget {
  const _CityGuideCard({required this.guide});
  final CityGuide guide;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, 0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(words.homeGoingOutIn(guide.name), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: BsSpace.md),
                for (final (icon, text) in [(Icons.directions_transit_rounded, guide.gettingAround), (Icons.umbrella_rounded, guide.weather)])
                  Padding(
                    padding: const EdgeInsets.only(bottom: BsSpace.sm),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: BsSpace.md),
                      Expanded(child: Text(text)),
                    ]),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// A different safety tip each day.
class _TipOfTheDay extends StatelessWidget {
  const _TipOfTheDay();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2026)).inDays;
    final tip = BsContent.safetyTips[day % BsContent.safetyTips.length];
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, 0),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.health_and_safety_outlined),
          title: Text(tip.title),
          subtitle: Text(tip.body),
          onTap: () => context.push('/safety'),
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
    final greeting = hour < 12 ? words.homeGoodMorning : (hour < 17 ? words.homeGoodAfternoon : words.homeGoodEvening);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('BIGSHOR', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800))),
              IconButton(tooltip: words.homeSavedEvents, onPressed: () => context.push('/saved'), icon: const Icon(Icons.favorite_border_rounded)),
              IconButton(
                tooltip: unread == 0 ? words.homeNotifications : words.homeNotificationsUnread(unread),
                onPressed: () => context.push('/notifications'),
                icon: unread == 0 ? const Icon(Icons.notifications_none_rounded) : Badge.count(count: unread, child: const Icon(Icons.notifications_rounded)),
              ),
            ],
          ),
          Text(name == null || name.isEmpty ? greeting : words.homeText(greeting, name), style: theme.textTheme.headlineSmall),
          const SizedBox(height: BsSpace.md),
          Semantics(
            button: true,
            label: words.homeSearchEvents,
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
                          words.homeComedyGigsMeetups,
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
            tooltip: words.homeChooseACity,
            onSelected: (v) => onChanged(v.isEmpty ? null : v),
            itemBuilder: (_) => [
              PopupMenuItem(value: '', child: Text(words.homeAllCities)),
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
                  Flexible(child: Text(city ?? words.homeAllCities, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge)),
                  const Icon(Icons.arrow_drop_down_rounded),
                ],
              ),
            ),
          ),
        ),
      );
}

/// A story from news.bigshor.com. Opens in the browser.
class _NewsRow extends ConsumerWidget {
  const _NewsRow({required this.article});
  final Map<String, dynamic> article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final image = ref.watch(dataSaverProvider) ? null : article['image_url'] as String?;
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
      onLongPress: () => shareTextFrom(context, '${article['title']}\n${article['url']}'),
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
                      [event.venueName ?? event.city, if (price != null) words.homeFrom(formatPaise(price))].whereType<String>().join(' · '),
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
