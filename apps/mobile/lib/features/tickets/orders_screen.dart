import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';

/// Bookings that were paid for, with their refunds. Abandoned checkouts aren't listed.
final ordersProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref
      .watch(supabaseProvider)
      .from('orders')
      .select('id, status, subtotal_paise, discount_paise, convenience_fee_paise, fee_tax_paise, total_paise, paid_at, created_at, '
          'events(title, starts_at), order_items(quantity, unit_price_paise, ticket_tiers(name)), refunds(id, amount_paise, status, created_at)')
      .eq('buyer_id', me)
      .inFilter('status', ['paid', 'refunded', 'partially_refunded', 'needs_refund'])
      .order('created_at', ascending: false);
});

/// Order status in plain words.
String orderStatusLabel(String status) => switch (status) {
      'paid' => 'Paid',
      'refunded' => 'Refunded',
      'partially_refunded' => 'Part refunded',
      'needs_refund' => 'Refund on its way',
      _ => 'Not completed',
    };

String refundStatusLabel(String status) => switch (status) {
      'processed' => 'Sent to your bank or UPI. It can take 5 to 7 working days to show.',
      'failed' => 'Delayed. We\'re retrying, and support can help.',
      _ => 'Being processed.',
    };

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('Orders and refunds')),
        body: RefreshIndicator(
          onRefresh: () => ref.refresh(ordersProvider.future),
          child: AsyncView(
            value: ref.watch(ordersProvider),
            onRetry: () => ref.invalidate(ordersProvider),
            isEmpty: (l) => l.isEmpty,
            empty: const EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', message: 'Receipts and refunds for your bookings show up here.'),
            builder: (list) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: BsSpace.md),
              children: [for (final o in list) ContentWidth(child: _OrderCard(order: o))],
            ),
          ),
        ),
      );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = (order['events'] as Map?)?.cast<String, dynamic>() ?? const {};
    final items = ((order['order_items'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final refunds = ((order['refunds'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final total = order['total_paise'] as int;
    final reference = (order['id'] as String).substring(0, 8).toUpperCase();
    final paidAt = DateTime.parse((order['paid_at'] ?? order['created_at']) as String);
    Widget line(String label, int paise) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(label, style: muted)),
            Text(paise < 0 ? '−${formatPaise(-paise, freeLabel: false)}' : formatPaise(paise, freeLabel: false), style: muted),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.xs),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          title: Text((event['title'] as String?) ?? 'Event', maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${orderStatusLabel(order['status'] as String)} · ${formatEventDate(paidAt)}'),
          trailing: Text(formatPaise(total), style: theme.textTheme.titleMedium),
          childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final i in items) line('${i['quantity']} × ${(i['ticket_tiers'] as Map?)?['name'] ?? 'Ticket'}', (i['quantity'] as int) * (i['unit_price_paise'] as int)),
            if ((order['discount_paise'] as int) > 0) line('Discount', -(order['discount_paise'] as int)),
            if ((order['convenience_fee_paise'] as int) > 0) line('Booking fee', order['convenience_fee_paise'] as int),
            if ((order['fee_tax_paise'] as int) > 0) line('GST on fee', order['fee_tax_paise'] as int),
            const Divider(),
            line('Total', total),
            for (final r in refunds) ...[
              const SizedBox(height: BsSpace.sm),
              Text('Refund ${formatPaise(r['amount_paise'] as int, freeLabel: false)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(refundStatusLabel(r['status'] as String), style: muted),
            ],
            const SizedBox(height: BsSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: order['id'] as String));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order number copied.')));
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text('Order $reference'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
