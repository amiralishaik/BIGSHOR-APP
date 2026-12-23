/// The sums and dates behind the organizer tools. No widgets and no network, so all of it can be tested.
library;

import 'dart:math' as math;

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_shared_models/event_models.dart';

/// What BIGSHOR charges, in hundredths of a percent. Read from the server, with these as the fallback.
class FeeRates {
  const FeeRates({this.commissionBps = 800, this.buyerFeeBps = 250, this.buyerFeeTaxBps = 1800, this.tdsBps = 10});

  factory FeeRates.fromRows(List<Map<String, dynamic>> rows) {
    int? of(String key) => int.tryParse('${rows.where((r) => r['key'] == key).firstOrNull?['value']}'.replaceAll('"', ''));
    const d = FeeRates();
    return FeeRates(
      commissionBps: of('commission_bps') ?? d.commissionBps,
      buyerFeeBps: of('convenience_fee_bps') ?? d.buyerFeeBps,
      buyerFeeTaxBps: of('convenience_fee_tax_bps') ?? d.buyerFeeTaxBps,
      tdsBps: of('payout_tds_bps') ?? d.tdsBps,
    );
  }

  final int commissionBps;
  final int buyerFeeBps;
  final int buyerFeeTaxBps;
  final int tdsBps;
}

typedef PayoutEstimate = ({int gross, int commission, int tds, int net, int buyerPays});

/// What reaches the organizer after BIGSHOR's fee and tax deducted at source, and what one buyer pays in total.
/// The same sums as the payout job on the server.
PayoutEstimate estimatePayout({required int pricePaise, required int tickets, FeeRates rates = const FeeRates()}) {
  final gross = pricePaise * tickets;
  final commission = gross * rates.commissionBps ~/ 10000;
  final tds = gross * rates.tdsBps ~/ 10000;
  final fee = pricePaise * rates.buyerFeeBps ~/ 10000;
  final tax = fee * rates.buyerFeeTaxBps ~/ 10000;
  return (gross: gross, commission: commission, tds: tds, net: gross - commission - tds, buyerPays: pricePaise + fee + tax);
}

/// How many tickets cover [costPaise]. Null when no number of them would.
int? breakEvenTickets({required int costPaise, required int pricePaise, FeeRates rates = const FeeRates()}) {
  if (costPaise <= 0) return 0;
  final each = estimatePayout(pricePaise: pricePaise, tickets: 1, rates: rates).net;
  if (each <= 0) return null;
  var n = (costPaise / each).floor();
  while (estimatePayout(pricePaise: pricePaise, tickets: n, rates: rates).net < costPaise) {
    n++;
  }
  return n;
}

/// How many phones to scan with, if most people arrive in the last [minutes] before the start.
/// One phone lets in about ten people a minute when tickets are open.
int scannersNeeded({required int guests, required int minutes, int perMinute = 10}) =>
    guests <= 0 ? 0 : math.max(1, (guests / (math.max(1, minutes) * perMinute)).ceil());

/// How long the queue takes to clear with [scanners] phones.
int minutesToClear({required int guests, required int scanners, int perMinute = 10}) => guests <= 0 ? 0 : (guests / (math.max(1, scanners) * perMinute)).ceil();

typedef PlanTask = ({String id, String task, DateTime due, bool late});

/// The planning checklist with real dates for an event, soonest first. A task is late when its day has passed and it isn't ticked.
List<PlanTask> planFor(DateTime startsAt, Set<String> done, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  return [
    for (final t in BsContent.checklist)
      () {
        final due = DateTime(startsAt.year, startsAt.month, startsAt.day - t.daysBefore);
        return (id: t.id, task: t.task, due: due, late: due.isBefore(today) && !done.contains(t.id));
      }(),
  ];
}

/// What still stops an event from being sent for review, in the order to fix it. Empty when it's ready.
List<String> missingBeforeReview(EventSummary e, {required bool verified, DateTime? now}) => [
      if (e.startsAt.isBefore(now ?? DateTime.now())) 'Choose a start time in the future',
      if (!e.isOnline && e.venueName == null) 'Add a venue',
      if (e.tiers.isEmpty) 'Add a ticket type',
      if (!verified && e.tiers.any((t) => t.pricePaise > 0)) 'Get verified, or make the tickets free',
    ];

/// Things that aren't required but make people more likely to book.
List<String> listingTips(EventSummary e) => [
      if (e.title.length > 60) 'Shorten the title to 60 letters, so phones show all of it',
      if ((e.summary ?? '').trim().isEmpty) 'Write a one-line summary. It shows on cards and in shared links',
      if ((e.description ?? '').trim().length < 200) 'Say more in the description: what happens, who it\'s for, what to bring',
      if (RegExp(r'\[[^\]]+\]').hasMatch('${e.summary ?? ''} ${e.description ?? ''}')) 'Replace the parts still in [brackets]',
      if (e.coverUrl == null) 'Add a cover photo',
      if (e.category == null) 'Pick a category, so people browsing can find it',
      if (e.tiers.length > 4) 'Use four ticket types at most. More makes people stop and think',
    ];

/// How the sale is going across all ticket types.
({int sold, int capacity, int soldPaise}) salesOf(List<Map<String, dynamic>> tiers) => (
      sold: tiers.fold(0, (n, t) => n + ((t['sold'] as int?) ?? 0)),
      capacity: tiers.fold(0, (n, t) => n + ((t['quantity'] as int?) ?? 0)),
      soldPaise: tiers.fold(0, (n, t) => n + ((t['sold'] as int?) ?? 0) * ((t['price_paise'] as int?) ?? 0)),
    );
