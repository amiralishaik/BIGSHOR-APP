import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';

/// The signed-in person's tickets, newest event first. Row-level security returns only their own.
final myTicketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref
      .watch(supabaseProvider)
      .from('tickets')
      .select('id, status, order_id, checked_in_at, ticket_tiers(name), events(id, title, starts_at)')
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

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tickets')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myTicketsProvider.future),
        child: AsyncView(
          value: ref.watch(myTicketsProvider),
          onRetry: () => ref.invalidate(myTicketsProvider),
          isEmpty: (list) => list.isEmpty,
          empty: EmptyState(
            icon: Icons.confirmation_number_outlined,
            title: 'No tickets yet',
            message: 'Tickets you book show up here, and work offline at the venue.',
            actionLabel: 'Find events',
            onAction: () => context.go('/explore'),
          ),
          builder: (list) => ListView.separated(
            padding: const EdgeInsets.all(BsSpace.lg),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: BsSpace.md),
            itemBuilder: (_, i) => _TicketCard(ticket: list[i]),
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});
  final Map<String, dynamic> ticket;

  @override
  Widget build(BuildContext context) {
    final event = (ticket['events'] as Map?)?.cast<String, dynamic>() ?? const {};
    final tier = (ticket['ticket_tiers'] as Map?)?['name'] as String? ?? 'Ticket';
    final status = ticket['status'] as String;
    final startsAt = event['starts_at'] == null ? null : DateTime.parse(event['starts_at'] as String);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.sm),
        title: Text((event['title'] as String?) ?? 'Event'),
        subtitle: Text([tier, if (startsAt != null) formatEventDate(startsAt)].join(' · ')),
        trailing: switch (status) {
          'checked_in' => const Chip(label: Text('Checked in')),
          'cancelled' => const Chip(label: Text('Cancelled')),
          _ => const Icon(Icons.qr_code_2),
        },
        onTap: status == 'cancelled'
            ? null
            : () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => _TicketSheet(ticket: ticket, eventTitle: (event['title'] as String?) ?? 'Event', tier: tier),
                ),
      ),
    );
  }
}

class _TicketSheet extends ConsumerWidget {
  const _TicketSheet({required this.ticket, required this.eventTitle, required this.tier});
  final Map<String, dynamic> ticket;
  final String eventTitle;
  final String tier;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: const Text('Every ticket in this order is cancelled. The refund follows the event\'s policy, and the convenience fee is not refunded.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep tickets')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel booking')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final refund = await ref.read(supabaseProvider).rpc('request_cancellation', params: {'p_order': ticket['order_id']});
      ref.invalidate(myTicketsProvider);
      nav.pop();
      final amount = (refund as Map?)?['amount_paise'] as int? ?? 0;
      messenger.showSnackBar(SnackBar(content: Text('Booking cancelled. ${formatPaise(amount, freeLabel: false)} will be refunded in 5–7 working days.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final checkedIn = ticket['status'] == 'checked_in';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(BsSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(eventTitle, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            Text(tier, style: theme.textTheme.bodyMedium),
            const SizedBox(height: BsSpace.lg),
            if (checkedIn)
              const Padding(padding: EdgeInsets.all(BsSpace.xl), child: Text('You\'re checked in. Enjoy the event!'))
            else
              AsyncView(
                value: ref.watch(ticketQrProvider(ticket['id'] as String)),
                onRetry: () => ref.invalidate(ticketQrProvider(ticket['id'] as String)),
                builder: (qr) => Container(
                  color: Colors.white, // QR codes need a light background in dark mode too
                  padding: const EdgeInsets.all(BsSpace.md),
                  child: QrImageView(data: qr, size: 240, semanticsLabel: 'Ticket QR code'),
                ),
              ),
            const SizedBox(height: BsSpace.sm),
            Text('Show this at the entrance. Screen brightness up helps.', style: theme.textTheme.bodySmall),
            const SizedBox(height: BsSpace.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/e/${(ticket['events'] as Map)['id']}');
                    },
                    child: const Text('Event page'),
                  ),
                ),
                if (!checkedIn) ...[
                  const SizedBox(width: BsSpace.md),
                  Expanded(child: TextButton(onPressed: () => _cancel(context, ref), child: const Text('Cancel booking'))),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
