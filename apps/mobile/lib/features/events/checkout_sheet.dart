import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../tickets/tickets_screen.dart';
import 'event_models.dart';
import 'event_repository.dart';

Future<void> showCheckoutSheet(BuildContext context, {required EventSummary event, required Selection selection}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CheckoutSheet(event: event, selection: selection),
  );
}

/// Reserves the tickets, shows the price breakdown, then opens Razorpay.
/// The app never marks an order paid itself: the server's webhook does that, and Tickets refreshes.
class _CheckoutSheet extends ConsumerStatefulWidget {
  const _CheckoutSheet({required this.event, required this.selection});
  final EventSummary event;
  final Selection selection;

  @override
  ConsumerState<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<_CheckoutSheet> {
  final _promo = TextEditingController();
  final _razorpay = Razorpay();
  Map<String, dynamic>? _order;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (_) => _done());
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      setState(() => _error = 'Payment didn\'t go through. Your tickets are held for a few more minutes.');
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _reserve() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final order = await ref.read(eventRepositoryProvider).startCheckout(widget.event.id, widget.selection, promoCode: _promo.text);
      if (order['status'] == 'paid') return _done(); // free tickets
      setState(() => _order = order);
    } catch (e) {
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _pay() {
    final o = _order!;
    _razorpay.open({
      'key': o['razorpay_key_id'],
      'order_id': o['razorpay_order_id'],
      'amount': o['amount_paise'],
      'currency': o['currency'],
      'name': 'BIGSHOR',
      'description': widget.event.title,
      'theme': {'color': '#3B2FD9'},
    });
  }

  void _done() {
    ref.invalidate(myTicketsProvider);
    if (!mounted) return;
    Navigator.of(context).pop();
    context.go('/tickets');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You\'re going! Your tickets will appear in a moment.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = _order;
    final breakdown = (o?['breakdown'] as Map?)?.cast<String, dynamic>();
    return Padding(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, BsSpace.xl, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Checkout', style: theme.textTheme.titleLarge),
          const SizedBox(height: BsSpace.md),
          for (final t in widget.event.tiers)
            if ((widget.selection.quantities[t.id] ?? 0) > 0)
              Text('${widget.selection.quantities[t.id]} × ${t.name}  ·  ${formatPaise(t.pricePaise * widget.selection.quantities[t.id]!)}'),
          const SizedBox(height: BsSpace.md),
          if (o == null) ...[
            TextField(controller: _promo, decoration: const InputDecoration(labelText: 'Promo code (optional)')),
            const SizedBox(height: BsSpace.lg),
            FilledButton(onPressed: _busy ? null : _reserve, child: const Text('Reserve tickets')),
          ] else ...[
            _Row('Tickets', breakdown!['subtotal'] as int),
            if ((breakdown['discount'] as int) > 0) _Row('Discount', -(breakdown['discount'] as int)),
            _Row('Convenience fee', breakdown['convenience_fee'] as int),
            _Row('GST on fee', breakdown['fee_tax'] as int),
            const Divider(),
            _Row('Total', o['amount_paise'] as int, bold: true),
            const SizedBox(height: BsSpace.sm),
            Text('Tickets are held for 10 minutes.', style: theme.textTheme.bodySmall),
            const SizedBox(height: BsSpace.lg),
            FilledButton(onPressed: _pay, child: Text('Pay ${formatPaise(o['amount_paise'] as int)}')),
          ],
          if (_error != null) ...[
            const SizedBox(height: BsSpace.md),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.paise, {this.bold = false});
  final String label;
  final int paise;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.w700) : null;
    final amount = paise < 0 ? '−${formatPaise(-paise, freeLabel: false)}' : formatPaise(paise, freeLabel: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(amount, style: style)]),
    );
  }
}
