import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/ticket_stub.dart';
import '../events/event_cover.dart';

/// The signed-in person's tickets, newest booking first. Row-level security returns only their own.
final myTicketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref
      .watch(supabaseProvider)
      .from('tickets')
      .select('id, status, order_id, checked_in_at, ticket_tiers(name), events(id, title, starts_at, ends_at, city, venues(name))')
      .eq('holder_id', me)
      .order('created_at', ascending: false);
});

/// Signed QR payload for one ticket, from the ticket-qr function. Kept for the session so it opens offline.
final ticketQrProvider = FutureProvider.family<String, String>((ref, ticketId) async {
  ref.keepAlive();
  final res = await ref.watch(supabaseProvider).functions.invoke(
        'ticket-qr',
        method: HttpMethod.get,
        queryParameters: {'ticket_id': ticketId},
      );
  return (res.data as Map)['qr'] as String;
});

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
  if (left.isNegative) return (endsAt != null && endsAt.isAfter(n)) ? 'Happening now' : 'Ended';
  if (left.inMinutes < 60) return 'Doors in ${left.inMinutes}m';
  if (left.inHours < 12) return 'Doors in ${left.inHours}h ${left.inMinutes % 60}m';
  final days = DateTime(startsAt.year, startsAt.month, startsAt.day).difference(DateTime(n.year, n.month, n.day)).inDays;
  if (days <= 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  return 'In $days days';
}

/// A ticket row from Supabase, read into the parts the wallet shows.
class _Ticket {
  _Ticket(this.row)
      : event = (row['events'] as Map?)?.cast<String, dynamic>() ?? const {},
        tier = (row['ticket_tiers'] as Map?)?['name'] as String? ?? 'Ticket';

  final Map<String, dynamic> row;
  final Map<String, dynamic> event;
  final String tier;

  String get id => row['id'] as String;
  String get status => row['status'] as String;
  String get eventId => (event['id'] as String?) ?? '';
  String get title => (event['title'] as String?) ?? 'Event';
  DateTime? get startsAt => event['starts_at'] == null ? null : DateTime.parse(event['starts_at'] as String);
  DateTime? get endsAt => event['ends_at'] == null ? null : DateTime.parse(event['ends_at'] as String);
  String? get place => ((event['venues'] as Map?)?['name'] as String?) ?? event['city'] as String?;
  bool get cancelled => status == 'cancelled';
  bool get checkedIn => status == 'checked_in';
  bool get past => cancelled || (endsAt ?? startsAt)?.isBefore(DateTime.now()) == true;
  String get when => [if (startsAt != null) formatEventDate(startsAt!), ?place].join(' · ');
}

/// The event's artwork colour, or its darker partner when white text wouldn't read on it.
Color _stubColor(String eventId) {
  final p = EventCover.paletteOf(eventId);
  return p.first.computeLuminance() > 0.4 ? p.last : p.first;
}

enum _Filter { upcoming, past }

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  _Filter _filter = _Filter.upcoming;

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
              final all = rows.map(_Ticket.new).toList();
              final shown = all.where((t) => t.past == (_filter == _Filter.past)).toList();
              if (_filter == _Filter.upcoming) {
                shown.sort((a, b) => (a.startsAt ?? DateTime(9999)).compareTo(b.startsAt ?? DateTime(9999)));
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  const ScreenHeader(title: 'Tickets'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SegmentedButton<_Filter>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: _Filter.upcoming, label: Text('Upcoming')),
                          ButtonSegment(value: _Filter.past, label: Text('Past')),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (s) => setState(() => _filter = s.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: BsSpace.lg),
                  if (shown.isEmpty)
                    _filter == _Filter.upcoming
                        ? EmptyState(
                            icon: Icons.confirmation_number_outlined,
                            title: 'No tickets yet',
                            message: 'Tickets you book show up here, and work offline at the venue.',
                            actionLabel: 'Find events',
                            onAction: () => context.go('/explore'),
                          )
                        : const EmptyState(icon: Icons.history_rounded, title: 'Nothing here yet', message: 'Events you\'ve been to will be kept here.')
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
      'cancelled' => 'Cancelled',
      'checked_in' => 'Checked in',
      _ => t.startsAt == null ? 'Ticket' : doorsLabel(t.startsAt!, t.endsAt),
    };
    return Semantics(
      button: !t.cancelled,
      label: '${t.title}, ${t.tier}, $pill',
      child: Pressable(
        onTap: t.cancelled
            ? null
            : () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => TicketSheet(ticket: t.row),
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
                    Text(t.tier, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(ticketCode(t.id), style: const TextStyle(color: BsLightColors.textSecondary, fontSize: BsFontSize.caption)),
                  ],
                ),
              ),
              if (!t.cancelled)
                const Text('Show QR', style: TextStyle(color: BsLightColors.primary, fontWeight: FontWeight.w700, fontSize: BsFontSize.label)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The full-size ticket: drops in on a spring, the QR fades up, with a medium haptic.
class TicketSheet extends ConsumerStatefulWidget {
  const TicketSheet({super.key, required this.ticket});
  final Map<String, dynamic> ticket;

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
      HapticFeedback.mediumImpact();
      BsMotionX.springTo(context, _drop, 1, spring: Springs.expressiveDefaultSpatial);
    });
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  Future<void> _cancel(_Ticket t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.event_busy_rounded),
        title: const Text('Cancel this booking?'),
        content: const Text('Every ticket in this order is cancelled. The refund follows the event\'s policy, and the booking fee is not refunded.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep tickets')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel booking')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final refund = await ref.read(supabaseProvider).rpc('request_cancellation', params: {'p_order': t.row['order_id']});
      ref.invalidate(myTicketsProvider);
      nav.pop();
      final amount = (refund as Map?)?['amount_paise'] as int? ?? 0;
      messenger.showSnackBar(SnackBar(content: Text('Booking cancelled. ${formatPaise(amount, freeLabel: false)} will be refunded in 5–7 working days.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _Ticket(widget.ticket);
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
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: BsSpace.xxl),
                          child: Column(children: [
                            Icon(Icons.check_circle_rounded, size: 64, color: BsLightColors.success),
                            SizedBox(height: BsSpace.sm),
                            Text('You\'re checked in. Enjoy the event!', style: TextStyle(fontWeight: FontWeight.w700)),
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
                              child: QrImageView(data: qr, padding: EdgeInsets.zero, semanticsLabel: 'Ticket QR code'),
                            ),
                          ),
                        ),
                      const SizedBox(height: BsSpace.md),
                      Row(
                        children: [
                          Expanded(child: Text(t.tier, style: const TextStyle(fontWeight: FontWeight.w800))),
                          Text(ticketCode(t.id), style: const TextStyle(color: BsLightColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: BsSpace.md),
              Text(
                'Show this at the entrance. Turn your screen brightness up.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: BsSpace.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.primaryContainer, foregroundColor: theme.colorScheme.onPrimaryContainer),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/e/${t.eventId}');
                },
                icon: const Icon(Icons.forum_outlined),
                label: const Text('Event page, people and chat'),
              ),
              if (!t.checkedIn && !t.past)
                TextButton(
                  onPressed: () => _cancel(t),
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  child: const Text('Cancel booking'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
