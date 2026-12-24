import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'tickets_screen.dart' show showSplitSheet;
import 'package:bigshor_localization/words.dart';

/// Bookings that were paid for, with their refunds. Abandoned checkouts aren't listed.
final ordersProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref
      .watch(supabaseProvider)
      .from('orders')
      .select('id, status, subtotal_paise, discount_paise, convenience_fee_paise, fee_tax_paise, total_paise, paid_at, created_at, '
          'events(id, title, starts_at), order_items(quantity, unit_price_paise, ticket_tiers(name)), refunds(id, amount_paise, status, created_at)')
      .eq('buyer_id', me)
      .inFilter('status', ['paid', 'refunded', 'partially_refunded', 'needs_refund'])
      .order('created_at', ascending: false);
});

/// Order status in plain words.
String orderStatusLabel(String status) => switch (status) {
      'paid' => words.ordersPaid,
      'refunded' => words.ordersRefunded,
      'partially_refunded' => words.ordersPartRefunded,
      'needs_refund' => words.ordersRefundOnItsWay,
      _ => words.ordersNotCompleted,
    };

String refundStatusLabel(String status) => switch (status) {
      'processed' => words.ordersSentToYourBankOr,
      'failed' => words.ordersDelayedWereRetryingAndSupport,
      _ => words.ordersBeingProcessed,
    };

/// A receipt as plain text, for expenses or a friend. It isn't a tax invoice, and it says so.
String receiptText(Map<String, dynamic> order) {
  String money(int paise) => formatPaise(paise, freeLabel: false);
  final event = (order['events'] as Map?) ?? const {};
  final items = ((order['order_items'] as List?) ?? const []).cast<Map<String, dynamic>>();
  final refunds = ((order['refunds'] as List?) ?? const []).cast<Map<String, dynamic>>();
  return [
    words.ordersReceiptHeading,
    words.ordersOrder((order['id'] as String).substring(0, 8).toUpperCase()),
    words.ordersPaid2(formatEventDate(DateTime.parse((order['paid_at'] ?? order['created_at']) as String))),
    '',
    (event['title'] as String?) ?? words.ordersEvent,
    for (final i in items) '${i['quantity']} × ${(i['ticket_tiers'] as Map?)?['name'] ?? words.ordersTicket}: ${money((i['quantity'] as int) * (i['unit_price_paise'] as int))}',
    if ((order['discount_paise'] as int) > 0) words.ordersDiscount(money(order['discount_paise'] as int)),
    if ((order['convenience_fee_paise'] as int) > 0) words.ordersBookingFee(money(order['convenience_fee_paise'] as int)),
    if ((order['fee_tax_paise'] as int) > 0) words.ordersGstOnFee(money(order['fee_tax_paise'] as int)),
    words.ordersTotal(money(order['total_paise'] as int)),
    for (final r in refunds) if (r['status'] != 'failed') words.ordersRefund(money(r['amount_paise'] as int)),
    '',
    words.ordersThisIsAPaymentSummary,
  ].join('\n');
}

/// What someone spent on these orders after refunds.
int netSpentPaise(List<Map<String, dynamic>> orders) => orders.fold(0, (sum, o) {
      final refunds = ((o['refunds'] as List?) ?? const []).cast<Map<String, dynamic>>();
      return sum + (o['total_paise'] as int) - refunds.where((r) => r['status'] == 'processed').fold<int>(0, (a, r) => a + (r['amount_paise'] as int));
    });

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _find = '';
  bool _refundsOnly = false;

  bool _matches(Map<String, dynamic> o) {
    if (_refundsOnly && o['status'] == 'paid') return false;
    final q = _find.trim().toLowerCase();
    return q.isEmpty || '${(o['events'] as Map?)?['title'] ?? ''} ${o['id']}'.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(words.ordersOrdersAndRefunds)),
        body: RefreshIndicator(
          onRefresh: () => ref.refresh(ordersProvider.future),
          child: AsyncView(
            value: ref.watch(ordersProvider),
            onRetry: () => ref.invalidate(ordersProvider),
            isEmpty: (l) => l.isEmpty,
            empty: EmptyState(icon: Icons.receipt_long_outlined, title: words.ordersNoOrdersYet, message: words.ordersReceiptsAndRefundsForYour),
            builder: (all) {
              final list = all.where(_matches).toList();
              final refunded = all.where((o) => o['status'] != 'paid').length;
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: BsSpace.md),
                children: [
                  ContentWidth(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
                        Text(words.ordersOrdersSpentAfterRefunds(all.length, formatCount(all.length), formatPaise(netSpentPaise(all), freeLabel: false))),
                        if (all.length > 5)
                          TextField(
                            onChanged: (v) => setState(() => _find = v),
                            decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.ordersEventOrOrderNumber),
                          ),
                        if (refunded > 0 && refunded < all.length)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilterChip(label: Text(words.ordersWithARefund(refunded)), selected: _refundsOnly, onSelected: (v) => setState(() => _refundsOnly = v)),
                          ),
                      ]),
                    ),
                  ),
                  if (list.isEmpty) EmptyState(icon: Icons.search_off_rounded, title: words.ordersNoOrdersMatchThat),
                  for (final o in list) ContentWidth(child: _OrderCard(order: o)),
                  Center(child: TextButton(onPressed: () => context.push('/help/topic/refunds'), child: Text(words.ordersHelpWithRefunds))),
                ],
              );
            },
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
          title: Text((event['title'] as String?) ?? words.ordersEvent, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${orderStatusLabel(order['status'] as String)} · ${formatEventDate(paidAt)}'),
          trailing: Text(formatPaise(total), style: theme.textTheme.titleMedium),
          childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final i in items) line('${i['quantity']} × ${(i['ticket_tiers'] as Map?)?['name'] ?? words.ordersTicket}', (i['quantity'] as int) * (i['unit_price_paise'] as int)),
            if ((order['discount_paise'] as int) > 0) line(words.ordersDiscount2, -(order['discount_paise'] as int)),
            if ((order['convenience_fee_paise'] as int) > 0) line(words.ordersBookingFee2, order['convenience_fee_paise'] as int),
            if ((order['fee_tax_paise'] as int) > 0) line(words.ordersGstOnFee2, order['fee_tax_paise'] as int),
            const Divider(),
            line(words.ordersTotal2, total),
            for (final r in refunds) ...[
              const SizedBox(height: BsSpace.sm),
              Text(words.ordersRefund2(formatPaise(r['amount_paise'] as int, freeLabel: false)), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(refundStatusLabel(r['status'] as String), style: muted),
            ],
            const SizedBox(height: BsSpace.sm),
            Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.sm, children: [
              ActionChip(
                avatar: const Icon(Icons.copy_rounded, size: 18),
                label: Text(words.ordersOrder2(reference)),
                tooltip: words.ordersCopyTheOrderNumber,
                onPressed: () => copyText(context, order['id'] as String, words.ordersOrderNumberCopied),
              ),
              ActionChip(avatar: const Icon(Icons.ios_share_rounded, size: 18), label: Text(words.ordersShareReceipt), onPressed: () => shareTextFrom(context, receiptText(order), subject: words.ordersBigshorReceipt(reference))),
              if (total > 0)
                ActionChip(
                  avatar: const Icon(Icons.call_split_rounded, size: 18),
                  label: Text(words.ordersSplitTheCost),
                  onPressed: () => showSplitSheet(context, title: (event['title'] as String?) ?? words.ordersTheEvent, totalPaise: (order['subtotal_paise'] as int) - (order['discount_paise'] as int)),
                ),
              if (event['id'] != null) ActionChip(avatar: const Icon(Icons.event_rounded, size: 18), label: Text(words.ordersEventPage), onPressed: () => context.push('/e/${event['id']}')),
            ]),
          ],
        ),
      ),
    );
  }
}
