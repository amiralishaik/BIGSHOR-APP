import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'host_math.dart';
import 'organizer_repository.dart';
import 'package:bigshor_localization/words.dart';

class _ToolPage extends StatelessWidget {
  const _ToolPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [ContentWidth(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.lg, children: children))],
        ),
      );
}

class _Sum extends StatelessWidget {
  const _Sum(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? Theme.of(context).textTheme.titleLarge : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(value, style: style)]),
    );
  }
}

/// Type a price and a number of tickets, and see what arrives in the bank.
class PayoutScreen extends ConsumerStatefulWidget {
  const PayoutScreen({super.key});

  @override
  ConsumerState<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends ConsumerState<PayoutScreen> {
  final _price = TextEditingController(text: '499');
  final _count = TextEditingController(text: '100');
  final _cost = TextEditingController();

  @override
  void dispose() {
    for (final c in [_price, _count, _cost]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rates = ref.watch(feeRatesProvider).value ?? const FeeRates();
    final price = parseRupees(_price.text), tickets = int.tryParse(_count.text), cost = parseRupees(_cost.text);
    String money(int p) => formatPaise(p, freeLabel: false);
    String percent(int bps) => '${(bps / 100).toStringAsFixed(bps % 100 == 0 ? 0 : 1)}%';
    TextField field(TextEditingController c, String label, {String? prefix}) => TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label, prefixText: prefix),
        );
    final e = price == null || tickets == null ? null : estimatePayout(pricePaise: price, tickets: tickets, rates: rates);
    final even = price == null || cost == null || cost == 0 ? null : breakEvenTickets(costPaise: cost, pricePaise: price, rates: rates);
    return _ToolPage(title: words.hostToolsPayoutEstimator, children: [
      field(_price, words.hostToolsTicketPrice, prefix: '₹ '),
      field(_count, words.hostToolsTicketsSold),
      if (e == null)
        Text(words.hostToolsEnterAPriceAndA)
      else
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Column(children: [
              _Sum(words.hostToolsTicketSales, money(e.gross)),
              _Sum(words.hostToolsBigshorFee(percent(rates.commissionBps)), '−${money(e.commission)}'),
              if (e.tds > 0) _Sum(words.hostToolsTaxDeductedAtSource(percent(rates.tdsBps)), '−${money(e.tds)}'),
              const Divider(),
              _Sum(words.hostToolsYouReceive, money(e.net), strong: true),
              const SizedBox(height: BsSpace.sm),
              _Sum(words.hostToolsEachBuyerPaysWithThe, money(e.buyerPays)),
            ]),
          ),
        ),
      field(_cost, words.hostToolsWhatTheEventCostsYou, prefix: '₹ '),
      if (cost != null && cost > 0)
        Semantics(
          liveRegion: true,
          child: Text(
            even == null ? words.hostToolsFreeTicketsCantCoverCosts : words.hostToolsTicketsAtThisPriceCover(even, formatCount(even)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      Text(words.hostToolsThisIsAnEstimateRefunds),
    ]);
  }
}

/// Works out how many people should be scanning at the door.
class DoorPlannerScreen extends StatefulWidget {
  const DoorPlannerScreen({super.key});

  @override
  State<DoorPlannerScreen> createState() => _DoorPlannerScreenState();
}

class _DoorPlannerScreenState extends State<DoorPlannerScreen> {
  final _guests = TextEditingController(text: '200');
  double _minutes = 30;

  @override
  void dispose() {
    _guests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guests = int.tryParse(_guests.text) ?? 0;
    final phones = scannersNeeded(guests: guests, minutes: _minutes.round());
    return _ToolPage(title: words.hostToolsDoorPlanner, children: [
      TextField(
        controller: _guests,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: words.hostToolsGuestsYouExpect),
      ),
      Text(words.hostToolsMostOfThemArriveWithin(_minutes.round())),
      Slider(value: _minutes, min: 10, max: 120, divisions: 11, label: words.hostToolsMin(_minutes.round()), onChanged: (v) => setState(() => _minutes = v)),
      if (guests > 0) ...[
        Semantics(liveRegion: true, child: Text(words.hostToolsUsePhonesToScan(phones, formatCount(phones)), style: AppTheme.display(28))),
        Text(words.hostToolsTheQueueClearsInAbout(minutesToClear(guests: guests, scanners: phones), phones < 2 ? '' : words.hostToolsWithOnePhoneFewerIt(minutesToClear(guests: guests, scanners: phones - 1)))),
      ],
      Text(words.hostToolsThisCountsOnTenPeople),
    ]);
  }
}

/// The planning checklist, on its own or with real dates for one event. Ticks are kept on this phone.
class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key, this.eventId, this.startsAt, this.title});
  final String? eventId;
  final DateTime? startsAt;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = eventId ?? 'any';
    final all = ref.watch(checklistDoneProvider);
    final done = {for (final d in all) if (d.startsWith('$key:')) d.substring(key.length + 1)};
    final plan = startsAt == null ? null : {for (final t in planFor(startsAt!, done)) t.id: t};
    final late = plan?.values.where((t) => t.late).length ?? 0;
    String when(int days) => days > 1 ? words.hostToolsDaysBefore(days) : days == 1 ? words.hostToolsTheDayBefore : days == 0 ? words.hostToolsOnTheDay : words.hostToolsDaysAfter(-days, formatCount(-days));
    int? last;
    return Scaffold(
      appBar: AppBar(
        title: Text(words.hostToolsPlanningChecklist),
        actions: [
          IconButton(
            tooltip: words.hostToolsShareTheList,
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () => shareTextFrom(
              context,
              [title ?? words.hostToolsEventChecklist, for (final t in BsContent.checklist) '${done.contains(t.id) ? '✓' : '○'} ${t.task} (${plan == null ? when(t.daysBefore).toLowerCase() : formatDay(plan[t.id]!.due)})'].join('\n'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: BsSpace.xxl),
        children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.all(BsSpace.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
                  if (title != null) Text(title!, style: AppTheme.display(24)),
                  Text([words.hostToolsOfDone(done.length, BsContent.checklist.length), if (late > 0) words.hostToolsLate(late)].join(' · ')),
                  LinearProgressIndicator(value: done.length / BsContent.checklist.length, minHeight: 8, borderRadius: BorderRadius.circular(4), semanticsLabel: words.hostToolsChecklistProgress),
                ]),
              ),
              for (final t in BsContent.checklist) ...[
                if (t.daysBefore != last)
                  () {
                    last = t.daysBefore;
                    return SectionTitle(plan == null ? when(t.daysBefore) : '${when(t.daysBefore)} · ${formatDay(plan[t.id]!.due)}', padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, 0));
                  }(),
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: done.contains(t.id),
                  onChanged: (_) => ref.read(checklistDoneProvider.notifier).toggle('$key:${t.id}'),
                  title: Text(t.task, style: done.contains(t.id) ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
                  subtitle: plan?[t.id]?.late ?? false ? Text(words.hostToolsLate2, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)) : null,
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}
