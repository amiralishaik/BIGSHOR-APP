part of 'event_screen.dart';

class _TicketsTab extends StatefulWidget {
  const _TicketsTab({required this.event});
  final EventSummary event;

  @override
  State<_TicketsTab> createState() => _TicketsTabState();
}

/// The line under a ticket type's name: price, and anything that affects buying it.
String tierNote(TicketTier t) {
  final price = formatPaise(t.pricePaise);
  if (t.soldOut) return words.eventTicketsTabSoldOut(price);
  if (t.notStarted) return words.eventTicketsTabOnSale(price, formatEventDate(t.salesStart!));
  if (t.salesOver) return words.eventTicketsTabSalesClosed(price);
  return [price, if (t.runningLow) words.eventTicketsTabOnlyLeft(t.remaining), if (t.salesEnd != null) words.eventTicketsTabUntil(formatEventDate(t.salesEnd!))].join(' · ');
}

class _TicketsTabState extends State<_TicketsTab> {
  final Map<String, int> _qty = {};

  @override
  void didUpdateWidget(_TicketsTab old) {
    super.didUpdateWidget(old);
    // Stock may have moved since you chose. Never keep more than can be bought.
    for (final t in widget.event.tiers) {
      final most = _most(t);
      if ((_qty[t.id] ?? 0) > most) _qty[t.id] = most;
    }
  }

  int _most(TicketTier t) => !t.onSale || widget.event.saleState != SaleState.onSale ? 0 : (t.remaining < t.maxPerOrder ? t.remaining : t.maxPerOrder);

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final scheme = Theme.of(context).colorScheme;
    final selection = Selection(Map.of(_qty));
    final open = e.saleState == SaleState.onSale;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(BsSpace.lg),
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: BsSpace.md,
                  children: [
                    if (e.tiers.isEmpty) EmptyState(icon: Icons.confirmation_number_outlined, title: words.eventTicketsTabNoTicketsYet, message: words.eventTicketsTabTheOrganizerHasntAddedTickets),
                    _WaitlistCard(event: e),
                    for (final t in e.tiers)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
                          child: ListTile(
                            title: Text(t.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tierNote(t), style: TextStyle(color: t.runningLow ? scheme.error : null, fontWeight: FontWeight.w600)),
                                if ((t.description ?? '').isNotEmpty) Text(t.description!),
                                if (_most(t) > 0 && (_qty[t.id] ?? 0) >= t.maxPerOrder) Text(words.eventTicketsTabIsTheMostForOne(t.maxPerOrder)),
                              ],
                            ),
                            trailing: _most(t) == 0
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: words.eventTicketsTabRemoveOne(t.name),
                                        onPressed: (_qty[t.id] ?? 0) == 0 ? null : () => setState(() => _qty[t.id] = (_qty[t.id] ?? 0) - 1),
                                        icon: const Icon(Icons.remove_circle_outline),
                                      ),
                                      Semantics(liveRegion: true, child: Text('${_qty[t.id] ?? 0}')),
                                      IconButton(
                                        tooltip: words.eventTicketsTabAddOne(t.name),
                                        onPressed: (_qty[t.id] ?? 0) >= _most(t) ? null : () => setState(() => _qty[t.id] = (_qty[t.id] ?? 0) + 1),
                                        icon: const Icon(Icons.add_circle_outline),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    if (e.tiers.any((t) => t.pricePaise > 0)) Text(refundPolicyLines(e.refundPolicy).first, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: FilledButton(
              onPressed: open && selection.count > 0 ? () => showCheckoutSheet(context, event: e, selection: selection) : null,
              child: Text(
                !open
                    ? priceLabel(e)
                    : selection.count == 0
                        ? words.eventTicketsTabChooseTickets
                        : words.eventTicketsTabContinue(formatPaise(selection.subtotalPaise(e.tiers), freeLabel: false)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
