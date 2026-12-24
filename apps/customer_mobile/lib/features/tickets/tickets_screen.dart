import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/motion.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/pressable.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/ticket_stub.dart';
import '../events/event_cover.dart';
import 'package:bigshor_localization/words.dart';

/// The signed-in person's tickets, newest booking first. Row-level security returns only their own.
/// With no signal, the copy kept on this phone is used; those rows carry `_cached: true`.
final myTicketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  final cache = TicketCache(ref.watch(prefsProvider), me);
  try {
    final rows = await ref
        .watch(supabaseProvider)
        .from('tickets')
        .select('id, status, order_id, checked_in_at, ticket_tiers(name), orders(subtotal_paise, discount_paise), '
            'events(id, title, starts_at, ends_at, city, status, refund_policy, venues(name))')
        .eq('holder_id', me)
        .order('created_at', ascending: false)
        .timeout(const Duration(seconds: 12));
    await cache.saveList(rows);
    // Fetch QR codes for what's coming up now, so they're on the phone before the venue's bad signal.
    final soon = rows.map(_Ticket.new).where((t) => !t.past && !t.checkedIn).take(10).toList();
    for (final t in soon) {
      if (cache.readQr(t.id) == null) unawaited(ref.read(ticketQrProvider(t.id).future).then((_) {}, onError: (_) {}));
    }
    return rows;
  } catch (e) {
    final saved = isOffline(e) ? cache.readList() : null;
    if (saved == null) rethrow;
    return [for (final r in saved) {...r, '_cached': true}];
  }
});

/// Signed QR payload for one ticket, from the ticket-qr function, with the copy on the phone as backup.
final ticketQrProvider = FutureProvider.family<String, String>((ref, ticketId) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) throw const AuthException('not_signed_in');
  final cache = TicketCache(ref.watch(prefsProvider), me);
  try {
    final res = await ref
        .watch(supabaseProvider)
        .functions
        .invoke('ticket-qr', method: HttpMethod.get, queryParameters: {'ticket_id': ticketId})
        .timeout(const Duration(seconds: 8));
    final qr = (res.data as Map)['qr'] as String;
    await cache.saveQr(ticketId, qr);
    return qr;
  } catch (e) {
    // "Cancelled" and "not yours" are real answers. Anything else can use the saved code.
    final refused = e is FunctionException && (e.status == 404 || e.status == 410 || e.status == 401);
    final saved = refused ? null : cache.readQr(ticketId);
    if (saved == null) rethrow;
    return saved;
  }
});

/// After paying, the server hears from Razorpay a few seconds later. This keeps looking for the new
/// tickets for about 30 seconds. The state is true while it's waiting.
final ticketArrivalProvider = NotifierProvider<TicketArrival, bool>(TicketArrival.new);

class TicketArrival extends Notifier<bool> {
  int _run = 0;

  @override
  bool build() {
    ref.onDispose(() => _run++);
    return false;
  }

  Future<void> waitFor(String eventId) async {
    final run = ++_run;
    Set<Object?> idsIn(List<Map<String, dynamic>> rows) => {
          for (final t in rows)
            if ((t['events'] as Map?)?['id'] == eventId) t['id'],
        };
    final before = idsIn(ref.read(myTicketsProvider).value ?? const []);
    state = true;
    for (final wait in const [0, 2, 3, 5, 8, 12]) {
      await Future<void>.delayed(Duration(seconds: wait));
      if (run != _run) return;
      try {
        final now = idsIn(await ref.refresh(myTicketsProvider.future));
        if (run != _run) return;
        if (now.difference(before).isNotEmpty) break;
      } catch (_) {
        // No signal for a moment. Try again on the next round.
      }
    }
    if (run == _run) state = false;
  }
}

/// A short code people can read out at the gate, from the ticket id: "BS-7Q4K-2291".
String ticketCode(String id) {
  final hex = id.replaceAll('-', '').toUpperCase();
  if (hex.length < 8) return 'BS-$hex';
  return 'BS-${hex.substring(0, 4)}-${hex.substring(hex.length - 4)}';
}

/// The countdown pill on a ticket: "Doors in 2h 14m", "Tomorrow", "In 5 days", "Happening now".
String doorsLabel(DateTime startsAt, DateTime? endsAt, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final left = startsAt.difference(n);
  if (left.isNegative) return (endsAt != null && endsAt.isAfter(n)) ? words.ticketsHappeningNow : words.ticketsEnded;
  if (left.inMinutes < 60) return words.ticketsDoorsInM(left.inMinutes);
  if (left.inHours < 12) return words.ticketsDoorsInHM(left.inHours, left.inMinutes % 60);
  final days = calendarDaysBetween(n, startsAt);
  if (days <= 0) return words.ticketsToday;
  if (days == 1) return words.ticketsTomorrow;
  return words.ticketsInDays(days);
}

/// A ticket row from Supabase, read into the parts the wallet shows.
class _Ticket {
  _Ticket(this.row)
      : event = (row['events'] as Map?)?.cast<String, dynamic>() ?? const {},
        tier = (row['ticket_tiers'] as Map?)?['name'] as String? ?? words.ticketsTicket;

  final Map<String, dynamic> row;
  final Map<String, dynamic> event;
  final String tier;

  String get id => row['id'] as String;
  String get status => row['status'] as String;
  /// 2 of 3, when one booking has several tickets.
  int number = 1;
  int count = 1;
  String get tierLine => count > 1 ? words.ticketsOf(tier, number, count) : tier;

  /// What was paid for the seats, without fees. Null on rows saved by an older version.
  int? get paidPaise {
    final o = row['orders'] as Map?;
    return o == null ? null : (o['subtotal_paise'] as int) - (o['discount_paise'] as int);
  }

  String get eventId => (event['id'] as String?) ?? '';
  String get title => (event['title'] as String?) ?? words.ticketsEvent;
  DateTime? get startsAt => event['starts_at'] == null ? null : DateTime.parse(event['starts_at'] as String);
  DateTime? get endsAt => event['ends_at'] == null ? null : DateTime.parse(event['ends_at'] as String);
  String? get place => ((event['venues'] as Map?)?['name'] as String?) ?? event['city'] as String?;
  bool get cancelled => status == 'cancelled';
  bool get checkedIn => status == 'checked_in';
  bool get past => cancelled || (endsAt ?? startsAt)?.isBefore(DateTime.now()) == true;
  String get when => [if (startsAt != null) formatEventDate(startsAt!), ?place].join(' · ');
}

List<_Ticket> _numbered(List<Map<String, dynamic>> rows) {
  final all = rows.map(_Ticket.new).toList();
  final byOrder = <Object?, List<_Ticket>>{};
  for (final t in all) {
    (byOrder[t.row['order_id']] ??= []).add(t);
  }
  for (final group in byOrder.values) {
    group.sort((a, b) => a.id.compareTo(b.id)); // the same order every time
    for (final (i, t) in group.indexed) {
      t
        ..number = i + 1
        ..count = group.length;
    }
  }
  return all;
}

/// The event's artwork colour, or its darker partner when white text wouldn't read on it.
Color _stubColor(String eventId) {
  final p = EventCover.paletteOf(eventId);
  return p.first.computeLuminance() > 0.4 ? p.last : p.first;
}

/// What gets sent when someone shares a ticket's details. Never the code or the QR: either of those lets someone in.
String ticketShareText({required String title, required String eventId, DateTime? startsAt, String? place, int count = 1}) => [
      words.ticketsImGoingTo(title, count > 1 ? words.ticketsWithOthers(count - 1, formatCount(count - 1)) : ''),
      [if (startsAt != null) formatEventDate(startsAt), ?place].join(' · '),
      BigshorLinks.event(eventId),
    ].where((l) => l.isNotEmpty).join('\n');

enum _Filter { upcoming, past }

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  _Filter _filter = _Filter.upcoming;
  String _find = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myTicketsProvider.future),
          child: AsyncView(
            value: ref.watch(myTicketsProvider),
            onRetry: () => ref.invalidate(myTicketsProvider),
            builder: (rows) {
              final all = _numbered(rows);
              final offline = rows.any((r) => r['_cached'] == true);
              final inTab = all.where((t) => t.past == (_filter == _Filter.past)).toList();
              final q = _find.trim().toLowerCase();
              final shown = q.isEmpty ? inTab : inTab.where((t) => '${t.title} ${t.place ?? ''} ${t.tier} ${ticketCode(t.id)}'.toLowerCase().contains(q)).toList();
              final upcoming = all.where((t) => !t.past).length;
              if (_filter == _Filter.upcoming) {
                shown.sort((a, b) => (a.startsAt ?? DateTime(9999)).compareTo(b.startsAt ?? DateTime(9999)));
              }
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  ScreenHeader(
                    title: words.ticketsTickets,
                    trailing: IconButton(tooltip: words.ticketsOrdersAndRefunds, onPressed: () => context.push('/orders'), icon: const Icon(Icons.receipt_long_outlined)),
                  ),
                  if (ref.watch(ticketArrivalProvider))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
                      child: NoticeBox(icon: Icons.hourglass_top_rounded, text: words.ticketsGettingYourNewTicketsThis),
                    ),
                  if (offline)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
                      child: NoticeBox(icon: Icons.wifi_off_rounded, text: words.ticketsYoureOfflineTheseTicketsAre),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SegmentedButton<_Filter>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(value: _Filter.upcoming, label: Text(upcoming == 0 ? words.ticketsUpcoming : words.ticketsUpcoming2(upcoming))),
                          ButtonSegment(value: _Filter.past, label: Text(words.ticketsPast)),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (s) => setState(() => _filter = s.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: BsSpace.lg),
                  if (all.length > 5)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
                      child: TextField(
                        onChanged: (v) => setState(() => _find = v),
                        decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.ticketsEventVenueOrTicketCode),
                      ),
                    ),
                  if (shown.isEmpty && inTab.isNotEmpty)
                    EmptyState(icon: Icons.search_off_rounded, title: words.ticketsNoTicketsMatchThat)
                  else if (shown.isEmpty)
                    _filter == _Filter.upcoming
                        ? EmptyState(
                            icon: Icons.confirmation_number_outlined,
                            title: words.ticketsNoTicketsYet,
                            message: words.ticketsTicketsYouBookShowUp,
                            actionLabel: words.ticketsFindEvents,
                            onAction: () => context.go('/explore'),
                          )
                        : EmptyState(icon: Icons.history_rounded, title: words.ticketsNothingHereYet, message: words.ticketsEventsYouveBeenToWill)
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                      child: LayoutBuilder(builder: (context, c) {
                        // One ticket per row on phones, two or three side by side on wider windows.
                        final columns = (c.maxWidth / 380).floor().clamp(1, 3);
                        final width = (c.maxWidth - BsSpace.lg * (columns - 1)) / columns;
                        return Wrap(
                          spacing: BsSpace.lg,
                          runSpacing: BsSpace.lg,
                          children: [for (final t in shown) SizedBox(width: width, child: _TicketCard(ticket: t))],
                        );
                      }),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});
  final _Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = ticket;
    final color = t.past ? theme.colorScheme.onSurfaceVariant : _stubColor(t.eventId);
    final pill = switch (t.status) {
      'cancelled' => words.ticketsCancelled,
      'checked_in' => words.ticketsCheckedIn,
      _ => t.startsAt == null ? words.ticketsTicket : doorsLabel(t.startsAt!, t.endsAt),
    };
    return Semantics(
      button: !t.cancelled,
      label: words.ticketsText(t.title, t.tierLine, t.when, pill),
      child: Pressable(
        onTap: t.cancelled
            ? null
            : () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => TicketSheet(ticket: t.row, number: t.number, count: t.count),
                ),
        child: TicketStub(
          color: color,
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(label: pill, background: BsDarkColors.background, foreground: t.past ? Colors.white : BsDarkColors.primary),
              const SizedBox(height: BsSpace.sm),
              Text(t.title, style: AppTheme.display(21, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: BsSpace.xs),
              Text(t.when, style: const TextStyle(color: Colors.white, fontSize: BsFontSize.caption), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
          stub: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: BsLightColors.surface, borderRadius: BorderRadius.circular(BsRadius.buttonPressed)),
                child: Icon(t.cancelled ? Icons.block_rounded : Icons.qr_code_2_rounded, size: 32, color: BsLightColors.textPrimary),
              ),
              const SizedBox(width: BsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.tierLine, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(ticketCode(t.id), style: const TextStyle(color: BsLightColors.textSecondary, fontSize: BsFontSize.caption)),
                  ],
                ),
              ),
              if (!t.cancelled)
                Text(words.ticketsShowQr, style: const TextStyle(color: BsLightColors.primary, fontWeight: FontWeight.w700, fontSize: BsFontSize.label)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The full-size ticket: drops in on a spring, the QR fades up, with a medium haptic.
class TicketSheet extends ConsumerStatefulWidget {
  const TicketSheet({super.key, required this.ticket, this.number = 1, this.count = 1});
  final Map<String, dynamic> ticket;

  /// Which ticket this is in its booking.
  final int number;
  final int count;

  @override
  ConsumerState<TicketSheet> createState() => _TicketSheetState();
}

class _TicketSheetState extends ConsumerState<TicketSheet> with SingleTickerProviderStateMixin {
  // 0 = above its resting place, 1 = in place. Unbounded so the spring can overshoot.
  late final AnimationController _drop = AnimationController.unbounded(vsync: this, value: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      BsHaptics.medium();
      BsMotionX.springTo(context, _drop, 1, spring: Springs.expressiveDefaultSpatial);
    });
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  Future<void> _cancel(_Ticket t) async {
    final paid = t.paidPaise;
    final policy = (t.event['refund_policy'] as Map?)?.cast<String, dynamic>() ?? const {};
    final percent = t.startsAt == null ? 0 : refundPercent(policy, t.startsAt!);
    final all = t.count == 1 ? words.ticketsYourTicketIs : words.ticketsAllTicketsInThisBooking(t.count);
    if (paid != null && paid > 0 && percent == 0) {
      await confirm(
        context,
        icon: Icons.event_busy_rounded,
        title: words.ticketsThisBookingCantBeRefunded,
        message: refundPolicyLines(policy).join('\n'),
        action: words.ticketsOk,
        cancel: words.ticketsClose,
      );
      return;
    }
    final ok = await confirm(
      context,
      icon: Icons.event_busy_rounded,
      title: words.ticketsCancelThisBooking,
      message: paid == null
          ? words.ticketsCancelledTheRefundFollowsThe(all)
          : paid == 0
              ? words.ticketsCancelledAndSomeoneElseCan(all)
              : words.ticketsCancelledYouGetBackOf(all, formatPaise(paid * percent ~/ 100, freeLabel: false), percent),
      action: words.ticketsCancelBooking,
      cancel: words.ticketsKeepTickets,
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final refund = await ref.read(supabaseProvider).rpc('request_cancellation', params: {'p_order': t.row['order_id']});
      ref.invalidate(myTicketsProvider);
      nav.pop();
      final amount = (refund as Map?)?['amount_paise'] as int? ?? 0;
      messenger.showSnackBar(SnackBar(
        content: Text(amount == 0 ? words.ticketsBookingCancelled : words.ticketsBookingCancelledWillBeRefunded(formatPaise(amount, freeLabel: false))),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _Ticket(widget.ticket)
      ..number = widget.number
      ..count = widget.count;
    final started = t.startsAt?.isBefore(DateTime.now()) ?? false;
    final color = t.past ? theme.colorScheme.onSurfaceVariant : _stubColor(t.eventId);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, BsSpace.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedBuilder(
                animation: _drop,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, (1 - _drop.value) * -80),
                  child: Opacity(opacity: _drop.value.clamp(0.0, 1.0), child: child),
                ),
                child: TicketStub(
                  color: color,
                  top: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.title, style: AppTheme.display(24, color: Colors.white)),
                      const SizedBox(height: BsSpace.xs),
                      Text(t.when, style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                  stub: Column(
                    children: [
                      if (t.checkedIn)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: BsSpace.xxl),
                          child: Column(children: [
                            const Icon(Icons.check_circle_rounded, size: 64, color: BsLightColors.success),
                            const SizedBox(height: BsSpace.sm),
                            Text(words.ticketsYoureCheckedInEnjoyThe, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ]),
                        )
                      else
                        AspectRatio(
                          aspectRatio: 1,
                          child: AsyncView(
                            value: ref.watch(ticketQrProvider(t.id)),
                            onRetry: () => ref.invalidate(ticketQrProvider(t.id)),
                            builder: (qr) => TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: BsMotionX.reduced(context) ? Duration.zero : const Duration(milliseconds: 400),
                              builder: (_, v, child) => Opacity(opacity: v, child: child),
                              // QR codes need a light background, which the stub always is.
                              child: QrImageView(data: qr, padding: EdgeInsets.zero, semanticsLabel: words.ticketsTicketQrCode),
                            ),
                          ),
                        ),
                      const SizedBox(height: BsSpace.md),
                      Row(
                        children: [
                          Expanded(child: Text(t.tierLine, style: const TextStyle(fontWeight: FontWeight.w800, color: BsLightColors.textPrimary))),
                          Semantics(
                            button: true,
                            label: words.ticketsCopyTicketCode(ticketCode(t.id)),
                            excludeSemantics: true,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: BsLightColors.textSecondary),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: ticketCode(t.id)));
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words.ticketsTicketCodeCopied)));
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: Text(ticketCode(t.id)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: BsSpace.md),
              Text(
                t.count > 1
                    ? words.ticketsEachPersonNeedsTheirOwn
                    : words.ticketsShowThisAtTheEntrance,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: BsSpace.md),
              _TicketActions(ticket: t),
              const SizedBox(height: BsSpace.md),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.primaryContainer, foregroundColor: theme.colorScheme.onPrimaryContainer),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/e/${t.eventId}');
                },
                icon: const Icon(Icons.forum_outlined),
                label: Text(words.ticketsEventPagePeopleAndChat),
              ),
              if (!t.checkedIn && !t.past && !started)
                TextButton(
                  onPressed: () => _cancel(t),
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  child: Text(words.ticketsCancelBooking),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Things to do with a ticket besides showing it.
class _TicketActions extends ConsumerWidget {
  const _TicketActions({required this.ticket});
  final _Ticket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ticket;
    final paid = t.paidPaise ?? 0;
    final start = t.startsAt;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: BsSpace.sm,
      runSpacing: BsSpace.sm,
      children: [
        if (!t.checkedIn && !t.past)
          ActionChip(
            avatar: const Icon(Icons.fullscreen_rounded, size: 18),
            label: Text(words.ticketsFullScreen),
            onPressed: () {
              final rows = ref.read(myTicketsProvider).value ?? [t.row];
              final mine = _numbered(rows).where((o) => o.row['order_id'] == t.row['order_id'] && !o.cancelled && !o.checkedIn).toList();
              final list = mine.any((o) => o.id == t.id) ? mine : [t];
              Navigator.of(context).push(MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => _DoorView(tickets: list, start: list.indexWhere((o) => o.id == t.id)),
              ));
            },
          ),
        if (start != null && !t.past)
          ActionChip(
            avatar: const Icon(Icons.event_available_rounded, size: 18),
            label: Text(words.ticketsAddToCalendar),
            onPressed: () {
              final entry = CalendarEntry(id: t.eventId, title: t.title, start: start, end: t.endsAt ?? start.add(const Duration(hours: 2)), place: t.place);
              showCalendarSheet(context, entry, googleLink: googleCalendarLink(entry));
            },
          ),
        ActionChip(
          avatar: const Icon(Icons.ios_share_rounded, size: 18),
          label: Text(words.ticketsTellAFriend),
          onPressed: () => shareTextFrom(context, ticketShareText(title: t.title, eventId: t.eventId, startsAt: start, place: t.place, count: t.count), subject: t.title),
        ),
        if (paid > 0)
          ActionChip(
            avatar: const Icon(Icons.call_split_rounded, size: 18),
            label: Text(words.ticketsSplitTheCost),
            onPressed: () => showSplitSheet(context, title: t.title, totalPaise: paid, people: t.count < 2 ? 2 : t.count),
          ),
      ],
    );
  }
}

/// One ticket at a time on plain white, as large as the phone allows. Swipe for the rest of the booking.
class _DoorView extends StatefulWidget {
  const _DoorView({required this.tickets, required this.start});
  final List<_Ticket> tickets;
  final int start;

  @override
  State<_DoorView> createState() => _DoorViewState();
}

class _DoorViewState extends State<_DoorView> {
  late final _pages = PageController(initialPage: widget.start);
  late int _at = widget.start;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.tickets;
    const ink = TextStyle(color: BsLightColors.textPrimary);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: BsLightColors.textPrimary,
        title: Text(list.length == 1 ? words.ticketsYourTicket : words.ticketsTicketOf(_at + 1, list.length)),
      ),
      body: SafeArea(
        child: Consumer(
          builder: (context, ref, _) => PageView.builder(
            controller: _pages,
            itemCount: list.length,
            onPageChanged: (i) {
              BsHaptics.tick();
              setState(() => _at = i);
            },
            itemBuilder: (_, i) {
              final t = list[i];
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(BsSpace.xl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      spacing: BsSpace.md,
                      children: [
                        Text(t.title, style: AppTheme.display(22, color: BsLightColors.textPrimary), textAlign: TextAlign.center),
                        AspectRatio(
                          aspectRatio: 1,
                          child: AsyncView(
                            value: ref.watch(ticketQrProvider(t.id)),
                            onRetry: () => ref.invalidate(ticketQrProvider(t.id)),
                            builder: (qr) => QrImageView(data: qr, padding: EdgeInsets.zero, semanticsLabel: words.ticketsTicketQrCode),
                          ),
                        ),
                        Text(t.tierLine, style: ink.copyWith(fontWeight: FontWeight.w800, fontSize: 18)),
                        Text(ticketCode(t.id), style: ink.copyWith(fontSize: 22, letterSpacing: 1)),
                        Text(list.length == 1 ? words.ticketsTurnYourScreenBrightnessUp : words.ticketsSwipeForTheNextTicket, style: ink, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Works out what each person owes and makes a message to send them.
Future<void> showSplitSheet(BuildContext context, {required String title, required int totalPaise, int people = 2}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SplitSheet(title: title, totalPaise: totalPaise, people: people),
    );

/// "Your share for Monsoon Beats Live is ₹499 (₹998 between 2)."
String splitMessage(String title, int totalPaise, int people) {
  final parts = splitPaise(totalPaise, people);
  return words.ticketsYourShareForIsBetween(title, formatPaise(parts.first, freeLabel: false), formatPaise(totalPaise, freeLabel: false), people);
}

class _SplitSheet extends StatefulWidget {
  const _SplitSheet({required this.title, required this.totalPaise, required this.people});
  final String title;
  final int totalPaise;
  final int people;

  @override
  State<_SplitSheet> createState() => _SplitSheetState();
}

class _SplitSheetState extends State<_SplitSheet> {
  late int _people = widget.people;

  @override
  Widget build(BuildContext context) {
    final each = splitPaise(widget.totalPaise, _people).first;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, BsSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BsSpace.md,
        children: [
          Text(words.ticketsSplitTheCost, style: AppTheme.display(24)),
          Text(words.ticketsForTheTicketsWithoutThe(formatPaise(widget.totalPaise, freeLabel: false))),
          Row(children: [
            Expanded(child: Text(words.ticketsPeopleWithYou)),
            IconButton(tooltip: words.ticketsOneFewer, onPressed: _people > 2 ? () => setState(() => _people--) : null, icon: const Icon(Icons.remove_circle_outline)),
            Text('$_people', style: Theme.of(context).textTheme.titleLarge),
            IconButton(tooltip: words.ticketsOneMore, onPressed: _people < 50 ? () => setState(() => _people++) : null, icon: const Icon(Icons.add_circle_outline)),
          ]),
          Semantics(liveRegion: true, child: Text(words.ticketsEach(formatPaise(each, freeLabel: false)), style: AppTheme.display(32))),
          FilledButton.icon(
            onPressed: () => shareTextFrom(context, splitMessage(widget.title, widget.totalPaise, _people)),
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(words.ticketsSendTheMessage),
          ),
          Text(words.ticketsBigshorDoesntCollectThisMoney, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
