import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import '../tickets/tickets_screen.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'event_repository.dart';

/// Opens checkout as a bottom sheet on phones and as a side sheet from the right on wide windows.
Future<void> showCheckoutSheet(BuildContext context, {required EventSummary event, required Selection selection}) {
  final sheet = CheckoutSheet(event: event, selection: selection);
  if (WindowSize.of(context) != WindowSize.expanded) {
    return showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => sheet);
  }
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close checkout',
    barrierColor: Colors.black54,
    transitionDuration: MediaQuery.maybeOf(context)?.reduceMotion ?? false ? Duration.zero : const Duration(milliseconds: 380),
    pageBuilder: (context, _, _) => Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(left: Radius.circular(BsRadius.sheet))),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: 420, height: double.infinity, child: SafeArea(child: SingleChildScrollView(child: sheet))),
      ),
    ),
    transitionBuilder: (_, anim, _, child) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn)),
      child: child,
    ),
  );
}

/// What went wrong with a payment, from Razorpay's error code.
String paymentErrorText(int? code) => switch (code) {
      Razorpay.PAYMENT_CANCELLED => 'Payment cancelled. Your tickets are still held, so you can try again.',
      Razorpay.NETWORK_ERROR => 'The connection dropped. If money left your account, your tickets will appear by themselves. If not, try again.',
      _ => 'Payment didn\'t go through. Your tickets are still held, so you can try again.',
    };

/// Reserves the tickets, shows the price breakdown, then opens Razorpay.
/// The app never marks an order paid itself: the server's webhook does that, and Tickets refreshes.
class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key, required this.event, required this.selection});
  final EventSummary event;
  final Selection selection;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  final _promo = TextEditingController();
  Razorpay? _razorpay;
  Map<String, dynamic>? _order;
  bool _busy = false;
  String? _error;

  /// True once the order is paid (or a wallet app took over), so closing must not give the seats back.
  bool _settled = false;
  bool _expired = false;
  Timer? _expiry;
  /// Kept because ref can't be used in dispose.
  late EventRepository _events;

  Razorpay get _rzp => _razorpay ??= Razorpay()
    ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (_) => _done())
    ..on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      _settled = true;
      if (mounted) setState(() => _error = 'Finish paying in ${r.walletName ?? 'your wallet app'}. Your tickets appear here once it goes through.');
    })
    ..on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      BsHaptics.heavy();
      // The payment may still have gone through, so keep the seats until the hold ends.
      if (r.code == Razorpay.NETWORK_ERROR) _settled = true;
      if (mounted) setState(() => _error = paymentErrorText(r.code));
    });

  @override
  void dispose() {
    final id = _order?['order_id'] as String?;
    if (id != null && !_settled && !_expired) unawaited(_events.releaseHold(id));
    _expiry?.cancel();
    _razorpay?.clear();
    _promo.dispose();
    super.dispose();
  }

  Future<void> _reserve() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      _events = ref.read(eventRepositoryProvider);
      final order = await _events.startCheckout(widget.event.id, widget.selection, promoCode: _promo.text);
      if (order['status'] == 'paid') return _done(); // free tickets
      if (!mounted) return unawaited(_events.releaseHold(order['order_id'] as String));
      BsHaptics.tick();
      final until = DateTime.tryParse((order['hold_expires_at'] as String?) ?? '');
      _expiry?.cancel();
      if (until != null) {
        _expiry = Timer(until.difference(DateTime.now()), () {
          if (mounted) setState(() => _expired = true);
        });
      }
      setState(() {
        _order = order;
        _expired = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
      // Prices or stock moved. Show the new ones behind this sheet.
      ref.invalidate(eventProvider(widget.event.id));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _pay() {
    final o = _order!;
    final user = ref.read(supabaseProvider).auth.currentUser;
    final email = user?.email;
    setState(() => _error = null);
    try {
      _rzp.open({
        'key': o['razorpay_key_id'],
        'order_id': o['razorpay_order_id'],
        'amount': o['amount_paise'],
        'currency': o['currency'],
        'name': 'BIGSHOR',
        'description': widget.event.title,
        'theme': {'color': '#3B2FD9'},
        'prefill': {
          if ((user?.phone ?? '').isNotEmpty) 'contact': user!.phone,
          // Username accounts have an internal address that no mail reaches.
          if (email != null && !email.endsWith('@users.bigshor.app')) 'email': email,
        },
      });
    } catch (_) {
      setState(() => _error = 'Couldn\'t open the payment page. Please try again.');
    }
  }

  /// The hold ran out: start over with the same tickets.
  void _again() {
    setState(() {
      _order = null;
      _expired = false;
      _error = null;
    });
    _reserve();
  }

  void _done() {
    _settled = true;
    if (!mounted) return;
    BsHaptics.medium();
    ref.read(ticketArrivalProvider.notifier).waitFor(widget.event.id);
    ref.invalidate(eventProvider(widget.event.id));
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/tickets');
    messenger.showSnackBar(const SnackBar(content: Text('You\'re going! Your tickets will appear in a moment.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final o = _order;
    final breakdown = (o?['breakdown'] as Map?)?.cast<String, dynamic>();
    final subtotal = widget.selection.subtotalPaise(widget.event.tiers);
    final holdUntil = DateTime.tryParse((o?['hold_expires_at'] as String?) ?? '');
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, BsSpace.sm, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(o == null ? 'Checkout' : 'Review and pay', style: AppTheme.display(BsFontSize.headline))),
          const SizedBox(height: BsSpace.xs),
          Text('${widget.event.title} · ${formatEventDate(widget.event.startsAt)}', style: muted, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: BsSpace.lg),
          _Panel(
            children: [
              for (final t in widget.event.tiers)
                if ((widget.selection.quantities[t.id] ?? 0) > 0)
                  _LineItem(
                    title: '${widget.selection.quantities[t.id]} × ${t.name}',
                    subtitle: t.description,
                    amount: formatPaise(t.pricePaise * widget.selection.quantities[t.id]!, freeLabel: false),
                  ),
            ],
          ),
          const SizedBox(height: BsSpace.md),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: o == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _promo,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _busy ? null : _reserve(),
                        decoration: InputDecoration(
                          hintText: 'Promo code (optional)',
                          prefixIcon: Icon(Icons.local_offer_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(BsRadius.chip)), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: const BorderRadius.all(Radius.circular(BsRadius.chip)),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                        ),
                      ),
                      const SizedBox(height: BsSpace.lg),
                      Text(subtotal == 0 ? 'No payment needed.' : 'Fees and GST are added on the next step, before you pay.', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: BsSpace.md),
                      FilledButton.icon(
                        onPressed: _busy ? null : _reserve,
                        icon: _busy
                            ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onSurfaceVariant))
                            : const Icon(Icons.event_seat_rounded),
                        label: Text(subtotal == 0 ? 'Get free tickets' : 'Reserve · ${formatPaise(subtotal, freeLabel: false)}'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Panel(
                        children: [
                          _Row('Tickets', breakdown!['subtotal'] as int),
                          if ((breakdown['discount'] as int) > 0) _Row('Discount', -(breakdown['discount'] as int), color: BsLightColors.success),
                          if ((breakdown['convenience_fee'] as int) > 0) _Row('Booking fee', breakdown['convenience_fee'] as int),
                          if ((breakdown['fee_tax'] as int) > 0) _Row('GST on fee', breakdown['fee_tax'] as int),
                          const Padding(padding: EdgeInsets.symmetric(vertical: BsSpace.sm), child: Divider()),
                          Row(
                            children: [
                              Expanded(child: Text('Total', style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary))),
                              Text(formatPaise(o['amount_paise'] as int, freeLabel: false), style: AppTheme.display(24, color: scheme.primary)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: BsSpace.md),
                      if (holdUntil != null) Center(child: HoldCountdown(until: holdUntil)),
                      const SizedBox(height: BsSpace.lg),
                      FilledButton.icon(
                        onPressed: _busy ? null : (_expired ? _again : _pay),
                        icon: Icon(_expired ? Icons.event_seat_rounded : Icons.lock_rounded),
                        label: Text(_expired ? 'Reserve again' : 'Pay ${formatPaise(o['amount_paise'] as int)}'),
                      ),
                      const SizedBox(height: BsSpace.sm),
                      Text(refundPolicyLines(widget.event.refundPolicy).first, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                      const SizedBox(height: BsSpace.xs),
                      Text('Secure payment by Razorpay. UPI, cards and netbanking.', textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
          ),
          if (_error != null) ...[
            const SizedBox(height: BsSpace.md),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(BsSpace.md),
                decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(BsRadius.field)),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: scheme.onSecondaryContainer),
                    const SizedBox(width: BsSpace.sm),
                    Expanded(child: Text(_error!, style: TextStyle(color: scheme.onSecondaryContainer))),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Held for 9:41" in marigold, counting down to when the reserved seats are released.
class HoldCountdown extends StatefulWidget {
  const HoldCountdown({super.key, required this.until, this.now});
  final DateTime until;

  /// For tests.
  final DateTime Function()? now;

  @override
  State<HoldCountdown> createState() => _HoldCountdownState();
}

class _HoldCountdownState extends State<HoldCountdown> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference((widget.now ?? DateTime.now)());
    final expired = left.isNegative;
    final mm = left.inMinutes.toString();
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    return StatusPill(
      icon: expired ? Icons.timer_off_outlined : Icons.timer_outlined,
      label: expired ? 'Hold expired. Reserve again to pay.' : 'Tickets held for $mm:$ss',
      background: BsLightColors.highlight,
      foreground: BsLightColors.onHighlight,
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(BsRadius.card)),
        child: Padding(
          padding: const EdgeInsets.all(BsSpace.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}

class _LineItem extends StatelessWidget {
  const _LineItem({required this.title, required this.amount, this.subtitle});
  final String title;
  final String? subtitle;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          Text(amount, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.paise, {this.color});
  final String label;
  final int paise;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: color ?? Theme.of(context).colorScheme.onSurfaceVariant);
    final amount = paise < 0 ? '−${formatPaise(-paise, freeLabel: false)}' : formatPaise(paise, freeLabel: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(amount, style: style)]),
    );
  }
}
