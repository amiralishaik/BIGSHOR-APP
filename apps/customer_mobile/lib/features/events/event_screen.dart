import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/note_sheet.dart';
import '../../core/widgets/report_sheet.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import '../connect/chat_view.dart';
import '../connect/connect_screen.dart';
import '../connect/person_screen.dart';
import '../tickets/tickets_screen.dart';
import 'categories.dart';
import 'checkout_sheet.dart';
import 'comments_sheet.dart';
import 'community_repository.dart' hide Row;
import 'event_card.dart';
import 'event_cover.dart';
import 'event_filter.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'event_repository.dart';
import 'polls.dart';
import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_localization/words.dart';

part 'event_about_tab.dart';
part 'event_tickets_tab.dart';
part 'event_community_tabs.dart';
part 'event_extras.dart';
part 'event_together.dart';

/// My live tickets for one event, from the wallet that's already loaded.
final myTicketsForEventProvider = Provider.family<List<Map<String, dynamic>>, String>((ref, eventId) => [
      for (final t in ref.watch(myTicketsProvider).value ?? const <Map<String, dynamic>>[])
        if ((t['events'] as Map?)?['id'] == eventId && t['status'] != 'cancelled') t,
    ]);

/// Every event is a small community: About, Tickets, People, Feed and Chat live on one page.
class EventScreen extends ConsumerWidget {
  const EventScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventProvider(eventId));
    if (event.hasValue) return _EventPage(event: event.value!);
    // Loading and errors need their own page, with a way back.
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => _leave(context))),
      body: event.hasError && event.error is PostgrestException && (event.error! as PostgrestException).code == 'PGRST116'
          ? EmptyState(
              icon: Icons.event_busy_outlined,
              title: words.eventWeCouldntFindThisEvent,
              message: words.eventItMayHaveBeenRemoved,
              actionLabel: words.eventFindEvents,
              onAction: () => context.go('/explore'),
            )
          : AsyncView(value: event, onRetry: () => ref.invalidate(eventProvider(eventId)), builder: (_) => const SizedBox.shrink()),
    );
  }
}

/// Back, or Home when the page was opened from a link and there's nothing behind it.
void _leave(BuildContext context) => context.canPop() ? context.pop() : context.go('/home');

class _EventPage extends ConsumerStatefulWidget {
  const _EventPage({required this.event});
  final EventSummary event;

  @override
  ConsumerState<_EventPage> createState() => _EventPageState();
}

class _EventPageState extends ConsumerState<_EventPage> with SingleTickerProviderStateMixin {
  static const _ticketsTab = 1;
  late final TabController _tabs = TabController(length: 5, vsync: this)..addListener(_onTab);

  /// The small title in the app bar shows only once the cover has scrolled away.
  bool _collapsed = false;

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(recentlyViewedProvider.notifier).add(widget.event.id);
      if (!widget.event.isPast) ref.read(communityProvider).logView(widget.event.id);
    });
  }

  void _onMenu(String choice) {
    final e = widget.event;
    switch (choice) {
      case 'copy':
        copyText(context, BigshorLinks.event(e.id), words.eventLinkCopied);
      case 'calendar':
        showCalendarSheet(context, CalendarEntry.of(e), googleLink: calendarLink(e));
      case 'note':
        _editNote(context, ref, e);
      case 'report':
        showReportSheet(context, type: 'event', id: e.id, title: words.eventReportThisEvent);
    }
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
    final going = ref.watch(myTicketsForEventProvider(e.id)).isNotEmpty;
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: 240,
              leading: const Padding(padding: EdgeInsets.all(BsSpace.sm), child: _RoundBack()),
              actions: [
                SaveButton(eventId: e.id),
                const SizedBox(width: BsSpace.sm),
                _RoundAction(
                  child: Builder(
                    builder: (context) => IconButton(
                      tooltip: words.eventShare,
                      icon: const Icon(Icons.share_rounded, color: BsLightColors.textPrimary),
                      onPressed: () => shareEvent(context, e),
                    ),
                  ),
                ),
                const SizedBox(width: BsSpace.sm),
                _RoundAction(
                  child: PopupMenuButton<String>(
                    tooltip: words.eventMore,
                    icon: const Icon(Icons.more_vert_rounded, color: BsLightColors.textPrimary),
                    onSelected: _onMenu,
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'copy', child: Text(words.eventCopyLink)),
                      if (!e.isPast && !e.isCancelled) PopupMenuItem(value: 'calendar', child: Text(words.eventAddToCalendar)),
                      PopupMenuItem(value: 'note', child: Text(words.eventPrivateNote)),
                      PopupMenuItem(value: 'report', child: Text(words.eventReportEvent)),
                    ],
                  ),
                ),
                const SizedBox(width: BsSpace.sm),
              ],
              title: AnimatedOpacity(
                opacity: _collapsed ? 1 : 0,
                duration: BsMotion.fast,
                child: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: _TapToEnlarge(event: e, child: EventCover(
                  event: e,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(BsSpace.lg),
                      child: DateBadge(when: e.startsAt),
                    ),
                  ),
                )),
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
      bottomNavigationBar: _tabs.index == _ticketsTab ? null : _BookingBar(event: e, going: going, onBook: () => _tabs.animateTo(_ticketsTab)),
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack();

  @override
  Widget build(BuildContext context) => _RoundAction(child: BackButton(color: BsLightColors.textPrimary, onPressed: () => _leave(context)));
}

/// A white circle behind a bar button, so it reads over any cover.
class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(color: Colors.white, shape: const CircleBorder(), clipBehavior: Clip.antiAlias, child: child);
}

/// Title, when, where and host under the cover.
class _Header extends StatelessWidget {
  const _Header({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final where = event.isOnline ? words.eventOnlineEvent : event.placeLine;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(event.title, style: theme.textTheme.headlineSmall)),
          const SizedBox(height: BsSpace.sm),
          _FactPills(event: event),
          Text(
            [
              formatEventRange(event.startsAt, event.endsAt),
              if (where.isNotEmpty) where,
              if (event.organizerName != null) words.eventBy(event.organizerName),
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          _SocialLine(event: event),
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
        tabs: [
          Tab(text: words.eventAbout),
          Tab(text: words.eventTickets),
          Tab(text: words.eventPeople),
          Tab(text: words.eventFeed),
          Tab(text: words.eventChat),
        ],
      ),
    ),
  );

  @override
  bool shouldRebuild(covariant _TabsHeader old) => old.controller != controller;
}

/// Price and Book while tickets are on sale. Otherwise it says why you can't book, or that you're going.
class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.event, required this.going, required this.onBook});
  final EventSummary event;
  final bool going;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final sale = event.saleState;
    final (title, subtitle) = switch (sale) {
      _ when going && sale != SaleState.cancelled && sale != SaleState.ended => (words.eventYoureGoing, words.eventYourTicketsAreInThe),
      SaleState.onSale => (_priceRange(event), event.ticketsLeft <= 10 ? words.eventOnlyTicketsLeft(event.ticketsLeft, formatCount(event.ticketsLeft)) : _saleEnds(event)),
      SaleState.cancelled => (words.eventCancelled, words.eventEveryoneWhoBookedGetsA),
      SaleState.ended => (words.eventThisEventHasEnded, formatEventDate(event.startsAt)),
      SaleState.soldOut => (words.eventSoldOut, words.eventSaveItInCaseTickets),
      SaleState.over => (words.eventBookingClosed, words.eventTicketSalesHaveEnded),
      SaleState.notStarted => (words.eventOnSaleSoon, words.eventFrom(formatEventDate(_firstSale(event)))),
    };
    final action = going && sale != SaleState.cancelled && sale != SaleState.ended
        ? FilledButton(onPressed: () => context.go('/tickets'), child: Text(words.eventMyTickets))
        : sale == SaleState.onSale
            ? FilledButton(onPressed: onBook, child: Text(words.eventBook))
            : null;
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
                  children: [Text(title, style: AppTheme.display(22)), Text(subtitle, style: muted)],
                ),
              ),
              if (action != null) SizedBox(width: 148, child: action),
            ],
          ),
        ),
      ),
    );
  }

  /// "₹499", or "₹499 to ₹1,499" when ticket types differ.
  static String _priceRange(EventSummary e) {
    final prices = [for (final t in e.tiers) if (t.onSale) t.pricePaise]..sort();
    return prices.first == prices.last ? formatPaise(prices.first) : words.eventTo(formatPaise(prices.first), formatPaise(prices.last));
  }

  /// When booking closes, if that is within a week. Otherwise a plain line about fees.
  static String _saleEnds(EventSummary e) {
    final ends = [for (final t in e.tiers) if (t.onSale) t.salesEnd ?? e.startsAt]..sort();
    final last = ends.last;
    if (last.difference(DateTime.now()) < const Duration(days: 7)) return words.eventBookingCloses(formatEventDate(last));
    return e.tiers.any((t) => t.onSale && t.pricePaise > 0) ? words.eventPlusABookingFee : words.eventNoBookingFee;
  }

  static DateTime _firstSale(EventSummary e) =>
      e.tiers.where((t) => t.notStarted && !t.soldOut).map((t) => t.salesStart!).reduce((a, b) => a.isBefore(b) ? a : b);
}
