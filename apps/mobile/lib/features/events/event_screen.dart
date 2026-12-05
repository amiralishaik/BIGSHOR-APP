import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/shape_chip.dart';
import '../connect/chat_view.dart';
import 'checkout_sheet.dart';
import 'event_cover.dart';
import 'event_models.dart';
import 'event_repository.dart';

/// Every event is a small community: About, Tickets, People, Feed and Chat live on one page.
class EventScreen extends ConsumerWidget {
  const EventScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventProvider(eventId));
    return AsyncView(
      value: event,
      onRetry: () => ref.invalidate(eventProvider(eventId)),
      builder: (e) => _EventPage(event: e),
    );
  }
}

class _EventPage extends StatefulWidget {
  const _EventPage({required this.event});
  final EventSummary event;

  @override
  State<_EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<_EventPage> with SingleTickerProviderStateMixin {
  static const _ticketsTab = 1;
  late final TabController _tabs = TabController(length: 5, vsync: this)..addListener(_onTab);

  /// The small title in the app bar shows only once the cover has scrolled away.
  bool _collapsed = false;

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0) {
      final collapsed = n.metrics.pixels > 200;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    }
    return false;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final price = e.fromPricePaise;
    final bookable = !e.isCancelled && !e.isPast && price != null;
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: 240,
              leading: const Padding(padding: EdgeInsets.all(BsSpace.sm), child: _RoundBack()),
              title: AnimatedOpacity(
                opacity: _collapsed ? 1 : 0,
                duration: BsMotion.fast,
                child: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: EventCover(
                  event: e,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(BsSpace.lg),
                      child: DateBadge(when: e.startsAt),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _Header(event: e)),
            SliverPersistentHeader(pinned: true, delegate: _TabsHeader(_tabs)),
          ],
          body: TabBarView(
            controller: _tabs,
            children: [
              _AboutTab(event: e),
              _TicketsTab(event: e),
              _PeopleTab(event: e),
              _FeedTab(event: e),
              _ChatTab(event: e),
            ],
          ),
        ),
      ),
      // The Tickets tab has its own Continue button, so the booking bar hides there.
      bottomNavigationBar: bookable && _tabs.index != _ticketsTab
          ? _BookingBar(fromPaise: price, onBook: () => _tabs.animateTo(_ticketsTab))
          : null,
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack();

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    child: BackButton(color: BsLightColors.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
  );
}

/// Title, when, where and host under the cover.
class _Header extends StatelessWidget {
  const _Header({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final where = event.mode == 'online' ? 'Online event' : [event.venueName, event.city].whereType<String>().join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(event.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: BsSpace.sm),
          Text(
            [
              formatEventDate(event.startsAt),
              if (where.isNotEmpty) where,
              if (event.organizerName != null) 'by ${event.organizerName}',
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// The five community areas as pill tabs, pinned under the app bar while scrolling.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.controller);
  final TabController controller;

  static const _height = 56.0;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.md),
        tabs: const [
          Tab(text: 'About'),
          Tab(text: 'Tickets'),
          Tab(text: 'People'),
          Tab(text: 'Feed'),
          Tab(text: 'Chat'),
        ],
      ),
    ),
  );

  @override
  bool shouldRebuild(covariant _TabsHeader old) => old.controller != controller;
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.fromPaise, required this.onBook});
  final int fromPaise;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, BsSpace.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatPaise(fromPaise), style: AppTheme.display(22)),
                    Text('onwards', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              SizedBox(
                width: 148,
                child: FilledButton(onPressed: onBook, child: const Text('Book')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(BsSpace.lg),
      children: [
        if (event.isCancelled)
          Card(
            color: theme.colorScheme.error.withValues(alpha: 0.1),
            child: const Padding(
              padding: EdgeInsets.all(BsSpace.md),
              child: Text('This event was cancelled. Everyone who booked gets a full refund automatically.'),
            ),
          ),
        _Line(
          icon: event.mode == 'online' ? Icons.videocam_outlined : Icons.place_outlined,
          text: event.mode == 'online' ? 'Online event' : [event.venueName, event.venueAddress].whereType<String>().join(', '),
        ),
        const SizedBox(height: BsSpace.lg),
        if (event.summary != null) Text(event.summary!, style: theme.textTheme.bodyLarge),
        if (event.description != null) ...[const SizedBox(height: BsSpace.md), Text(event.description!)],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: BsSpace.sm),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _TicketsTab extends StatefulWidget {
  const _TicketsTab({required this.event});
  final EventSummary event;

  @override
  State<_TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<_TicketsTab> {
  final Map<String, int> _qty = {};

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final selection = Selection(Map.of(_qty));
    final canBuy = !e.isCancelled && !e.isPast && selection.count > 0;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(BsSpace.lg),
            children: [
              for (final t in e.tiers)
                Card(
                  child: ListTile(
                    title: Text(t.name),
                    subtitle: Text(t.soldOut ? 'Sold out' : formatPaise(t.pricePaise)),
                    trailing: t.soldOut || e.isCancelled
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Remove one',
                                onPressed: (_qty[t.id] ?? 0) == 0 ? null : () => setState(() => _qty[t.id] = (_qty[t.id] ?? 0) - 1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${_qty[t.id] ?? 0}'),
                              IconButton(
                                tooltip: 'Add one',
                                onPressed: (_qty[t.id] ?? 0) >= t.maxPerOrder || (_qty[t.id] ?? 0) >= t.remaining
                                    ? null
                                    : () => setState(() => _qty[t.id] = (_qty[t.id] ?? 0) + 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: FilledButton(
              onPressed: canBuy ? () => showCheckoutSheet(context, event: e, selection: selection) : null,
              child: Text(
                selection.count == 0 ? 'Choose tickets' : 'Continue · ${formatPaise(selection.subtotalPaise(e.tiers), freeLabel: false)}',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeopleTab extends ConsumerWidget {
  const _PeopleTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!event.attendeeListEnabled) {
      return const EmptyState(icon: Icons.visibility_off_outlined, title: 'The organizer turned off the attendee list');
    }
    final people = ref.watch(attendeesProvider(event.id));
    final me = ref.watch(currentUserIdProvider);
    return AsyncView(
      value: people,
      onRetry: () => ref.invalidate(attendeesProvider(event.id)),
      isEmpty: (list) => list.isEmpty,
      empty: const EmptyState(
        icon: Icons.groups_outlined,
        title: 'Book a ticket to meet other attendees',
        message: 'Once you have a ticket, you can see people who chose to be visible, and choose whether to show yourself.',
      ),
      builder: (list) => ListView(
        children: [
          if (me != null) _VisibilityToggle(eventId: event.id, userId: me),
          for (final row in list)
            if (row['profile_id'] != me)
              ListTile(
                leading: ShapeAvatar(
                  seed: row['profile_id'] as String,
                  initials: ShapeAvatar.initialsOf(row['profiles']['full_name'] as String),
                ),
                title: Text(row['profiles']['full_name'] as String),
                subtitle: Text((row['profiles']['headline'] as String?) ?? '@${row['profiles']['username']}'),
                trailing: TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await ref.read(eventRepositoryProvider).sendConnectionRequest(row['profile_id'] as String, eventId: event.id);
                      messenger.showSnackBar(const SnackBar(content: Text('Request sent')));
                    } catch (e) {
                      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
                    }
                  },
                  child: const Text('Connect'),
                ),
              ),
        ],
      ),
    );
  }
}

class _VisibilityToggle extends ConsumerStatefulWidget {
  const _VisibilityToggle({required this.eventId, required this.userId});
  final String eventId;
  final String userId;

  @override
  ConsumerState<_VisibilityToggle> createState() => _VisibilityToggleState();
}

class _VisibilityToggleState extends ConsumerState<_VisibilityToggle> {
  bool? _visible;

  @override
  void initState() {
    super.initState();
    ref.read(eventRepositoryProvider).myAttendance(widget.eventId, widget.userId).then((row) {
      if (mounted) setState(() => _visible = row?['visible_in_directory'] as bool?);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_visible == null) return const SizedBox.shrink(); // no ticket yet
    return SwitchListTile(
      title: const Text('Show me in the attendee list'),
      subtitle: const Text('Others see your name, photo and headline. Change this any time.'),
      value: _visible!,
      onChanged: (v) async {
        setState(() => _visible = v);
        await ref.read(eventRepositoryProvider).setVisibility(widget.eventId, v, const ['personal']);
        ref.invalidate(attendeesProvider(widget.eventId));
      },
    );
  }
}

final _postsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(eventRepositoryProvider).posts(id));
final _announcementsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).announcements(id),
);

class _FeedTab extends ConsumerWidget {
  const _FeedTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = ref.watch(_announcementsProvider(event.id)).value ?? const [];
    final posts = ref.watch(_postsProvider(event.id));
    return AsyncView(
      value: posts,
      onRetry: () => ref.invalidate(_postsProvider(event.id)),
      builder: (list) => ListView(
        padding: const EdgeInsets.all(BsSpace.lg),
        children: [
          for (final a in announcements)
            Card(
              child: ListTile(
                leading: const Icon(Icons.campaign_outlined),
                title: Text(a['title'] as String),
                subtitle: Text(a['body'] as String),
              ),
            ),
          if (list.isEmpty && announcements.isEmpty)
            const EmptyState(
              icon: Icons.dynamic_feed_outlined,
              title: 'No posts yet',
              message: 'Ticket holders can post photos and updates here.',
            ),
          for (final p in list)
            ListTile(title: Text((p['profiles']?['full_name'] as String?) ?? 'Attendee'), subtitle: Text((p['body'] as String?) ?? '')),
        ],
      ),
    );
  }
}

final _eventChatIdProvider = FutureProvider.family<String?, String>((ref, eventId) async {
  final row = await ref
      .watch(supabaseProvider)
      .from('conversations')
      .select('id')
      .eq('event_id', eventId)
      .eq('kind', 'event_group')
      .maybeSingle();
  return row?['id'] as String?;
});

class _ChatTab extends ConsumerWidget {
  const _ChatTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(_eventChatIdProvider(event.id)),
      builder: (id) => id == null
          ? const EmptyState(icon: Icons.forum_outlined, title: 'Book a ticket to join the event chat')
          : ChatView(conversationId: id, readOnly: !event.chatOpen),
    );
  }
}
