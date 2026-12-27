import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_localization/words.dart';
import '../events/event_repository.dart';
import '../events/home_screen.dart' show nextTicket;
import '../help/help_screens.dart';
import '../tickets/tickets_screen.dart';
import 'tools_math.dart';
import 'tools_prefs.dart';


const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
const _side = EdgeInsets.symmetric(horizontal: BsSpace.lg);
const _go = Icon(Icons.chevron_right_rounded);

/// Small tools for a good evening. None of them send anything anywhere.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: words.toolsToolsForGoingOut,
        children: [
          RowGroup(children: [
            for (final (icon, title, about, path) in [
              (Icons.calendar_month_outlined, words.toolsMyCalendar, words.toolsYourTicketsAndSavedEventsBy, '/tools/calendar'),
              (Icons.backpack_outlined, words.toolsPackingLists, words.toolsWhatToBringForEachKind, '/tools/packing'),
              (Icons.directions_transit_rounded, words.toolsWhenToLeave, words.toolsBeThereOnTimeTrafficIncluded, '/tools/leave'),
              (Icons.savings_outlined, words.toolsEveningBudget, words.toolsAddUpTheNightBeforeYou, '/tools/budget'),
              (Icons.call_split_rounded, words.toolsSplitTheCost, words.toolsWhoOwesWhomAfterANight, '/tools/split'),
              (Icons.style_outlined, words.toolsConversationCards, words.toolsQuestionsToGetPeopleTalking, '/tools/cards'),
              (Icons.medical_information_outlined, words.toolsEmergencyCard, words.toolsWhoToCallAndWhatTo, '/tools/emergency'),
            ])
              ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(about), trailing: _go, onTap: () => context.push(path)),
          ]),
          Padding(padding: const EdgeInsets.all(BsSpace.lg), child: Text(words.toolsWhatYouEnterStaysOnThis, style: Theme.of(context).textTheme.bodySmall)),
        ],
      );
}

class PackingScreen extends ConsumerWidget {
  const PackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticked = ref.watch(packedProvider);
    return ReadingPage(title: words.toolsPackingLists, children: [
      RowGroup(children: [
        for (final l in BsContent.packingLists)
          ListTile(
            title: Text(l.name),
            subtitle: Text(switch (ticked.where((t) => t.startsWith('${l.slug}:')).length) {
              0 => words.toolsThingsToBring(l.items.length, formatCount(l.items.length)),
              final n => words.toolsThingsPacked(n, formatCount(n)),
            }),
            trailing: _go,
            onTap: () => context.push('/tools/packing/${l.slug}'),
          ),
      ]),
    ]);
  }
}

class PackingListScreen extends ConsumerWidget {
  const PackingListScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = BsContent.packingLists.where((l) => l.slug == slug).firstOrNull;
    if (list == null) return ReadingPage(title: words.toolsPackingLists, children: [EmptyState(icon: Icons.backpack_outlined, title: words.toolsThatListIsntHere)]);
    final own = (ref.watch(ownPackingProvider)[slug] ?? '').split('\n').where((l) => l.isNotEmpty).toList();
    final ticked = ref.watch(packedProvider);
    final items = [...list.items, ...own];
    final done = items.where((i) => ticked.contains('$slug:$i')).length;
    void saveOwn(List<String> v) => ref.read(ownPackingProvider.notifier).put(slug, v.join('\n'));
    return Scaffold(
      appBar: AppBar(title: Text(list.name), actions: [
        IconButton(tooltip: words.toolsShareThisList, icon: const Icon(Icons.ios_share_rounded), onPressed: () => shareTextFrom(context, [list.name, for (final i in items) '- $i'].join('\n'))),
      ]),
      body: ListView(padding: const EdgeInsets.only(bottom: BsSpace.xxl), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.all(BsSpace.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: BsSpace.sm, children: [
                Text(done == items.length ? words.toolsAllPackedHaveAGoodTime : words.toolsOfPacked(done, items.length)),
                LinearProgressIndicator(value: done / items.length),
              ]),
            ),
            RowGroup(children: [
              for (final i in items)
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: ticked.contains('$slug:$i'),
                  title: Text(i),
                  secondary: own.contains(i)
                      ? IconButton(
                          tooltip: words.toolsRemove2(i),
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            ref.read(packedProvider.notifier).remove('$slug:$i');
                            saveOwn([...own]..remove(i));
                          },
                        )
                      : null,
                  onChanged: (_) {
                    BsHaptics.tick();
                    ref.read(packedProvider.notifier).toggle('$slug:$i');
                  },
                ),
            ]),
            Padding(padding: const EdgeInsets.all(BsSpace.lg), child: _AddLine(label: words.toolsAddYourOwn, onAdd: (t) => items.contains(t) ? null : saveOwn([...own, t]))),
            if (done > 0)
              Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: Text(words.toolsStartAgain),
                  onPressed: () => ref.read(packedProvider.notifier).save([for (final t in ticked) if (!t.startsWith('$slug:')) t]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// A field with an add button that empties itself.
class _AddLine extends StatefulWidget {
  const _AddLine({required this.label, required this.onAdd});
  final String label;
  final ValueChanged<String> onAdd;

  @override
  State<_AddLine> createState() => _AddLineState();
}

class _AddLineState extends State<_AddLine> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    widget.onAdd(t);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _text,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _add(),
        decoration: InputDecoration(labelText: widget.label, counterText: '', suffixIcon: IconButton(tooltip: words.toolsAdd, icon: const Icon(Icons.add_rounded), onPressed: _add)),
      );
}

/// Works back from the start to when you should leave home.
class LeaveScreen extends ConsumerStatefulWidget {
  const LeaveScreen({super.key});

  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen> {
  DateTime? _start;
  double _travel = 45, _early = 20;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final next = nextTicket(ref.watch(myTicketsProvider).value ?? const [], DateTime.now());
    final event = (next?['events'] as Map?)?.cast<String, dynamic>();
    final now = DateTime.now();
    final start = _start ?? DateTime.tryParse((event?['starts_at'] as String?) ?? '')?.toLocal() ?? DateTime(now.year, now.month, now.day, 19);
    final plan = leavePlan(start: start, travel: _travel.round(), early: _early.round(), busy: _busy);
    return ReadingPage(title: words.toolsWhenToLeave, children: [
      Padding(
        padding: _side,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.xl),
            child: Column(spacing: BsSpace.xs, children: [
              Text(words.toolsLeaveAt),
              Text(formatClock(plan.leave), style: AppTheme.display(BsFontSize.display)),
              Text(words.toolsYouArriveAtMinutesBeforeIt(formatClock(plan.arrive), _early.round()), textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
      const SizedBox(height: BsSpace.lg),
      RowGroup(children: [
        ListTile(
          leading: const Icon(Icons.schedule_rounded),
          title: Text(words.toolsStartsAt(formatClock(start))),
          subtitle: _start == null && event != null ? Text(event['title'] as String) : null,
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () async {
            final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
            if (t != null) setState(() => _start = DateTime(start.year, start.month, start.day, t.hour, t.minute));
          },
        ),
        _Slide(label: words.toolsTheTripTakesMinutes(_travel.round()), value: _travel, min: 5, max: 180, step: 5, onChanged: (v) => setState(() => _travel = v)),
        _Slide(label: words.toolsBeThereMinutesEarly(_early.round()), value: _early, min: 0, max: 90, step: 5, onChanged: (v) => setState(() => _early = v)),
        SwitchListTile(title: Text(words.toolsBusyRoads), subtitle: Text(words.toolsRainAWeekdayEveningOrA), value: _busy, onChanged: (v) => setState(() => _busy = v)),
      ]),
      Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.toolsThisDoesntLookAtLiveTraffic, style: Theme.of(context).textTheme.bodySmall),
          OutlinedButton.icon(
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(words.toolsTellAFriend),
            onPressed: () => shareTextFrom(context, words.toolsImLeavingAtAndGetThere(formatClock(plan.leave), formatClock(plan.arrive))),
          ),
        ]),
      ),
    ]);
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.label, required this.value, required this.min, required this.max, required this.step, required this.onChanged});
  final String label;
  final double value, min, max, step;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Slider(value: value, min: min, max: max, divisions: ((max - min) / step).round(), label: '${value.round()}', semanticFormatterCallback: (_) => label, onChanged: onChanged),
        ]),
      );
}

/// Rows of rupee amounts that add up. Kept on the phone as typed.
class MoneyRows extends ConsumerStatefulWidget {
  const MoneyRows({super.key, required this.store, required this.rows, required this.onChanged});
  final TextMapPrefProvider store;
  final List<({String id, String label, String? hint})> rows;
  final VoidCallback onChanged;

  @override
  ConsumerState<MoneyRows> createState() => _MoneyRowsState();
}

class _MoneyRowsState extends ConsumerState<MoneyRows> {
  late final _text = {for (final r in widget.rows) r.id: TextEditingController(text: ref.read(widget.store)[r.id])};

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(spacing: BsSpace.md, children: [
        for (final r in widget.rows)
          TextField(
            controller: _text[r.id],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (v) {
              ref.read(widget.store.notifier).put(r.id, v);
              widget.onChanged();
            },
            decoration: InputDecoration(
              labelText: r.label,
              helperText: r.hint,
              prefixText: '₹ ',
              errorText: _text[r.id]!.text.trim().isNotEmpty && parseRupees(_text[r.id]!.text) == null ? words.toolsUseNumbersSuchAs250 : null,
            ),
          ),
      ]);
}

class EveningBudgetScreen extends ConsumerStatefulWidget {
  const EveningBudgetScreen({super.key});

  @override
  ConsumerState<EveningBudgetScreen> createState() => _EveningBudgetScreenState();
}

class _EveningBudgetScreenState extends ConsumerState<EveningBudgetScreen> {
  int _people = 1;
  int _round = 0;

  static List<({String id, String label, String? hint})> get _rows => [
        (id: 'ticket', label: words.toolsTicket, hint: null),
        (id: 'there', label: words.toolsGettingThere, hint: null),
        (id: 'back', label: words.toolsGettingHome, hint: words.toolsLateRidesOftenCostMore),
        (id: 'food', label: words.toolsFood, hint: null),
        (id: 'drinks', label: words.toolsDrinks, hint: null),
        (id: 'extra', label: words.toolsAnythingElse, hint: words.toolsParkingATShirtAGift),
      ];

  @override
  Widget build(BuildContext context) {
    final typed = ref.watch(eveningBudgetProvider);
    final each = _rows.fold(0, (sum, r) => sum + (parseRupees(typed[r.id] ?? '') ?? 0));
    final total = each * _people;
    return ReadingPage(title: words.toolsEveningBudget, children: [
      Padding(padding: _side, child: Text(words.toolsPutInWhatYouExpectTo)),
      Padding(padding: const EdgeInsets.all(BsSpace.lg), child: MoneyRows(key: ValueKey(_round), store: eveningBudgetProvider, rows: _rows, onChanged: () {})),
      RowGroup(children: [
        ListTile(
          title: Text(words.toolsPeople(_people, formatCount(_people))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(tooltip: words.toolsOneFewer, icon: const Icon(Icons.remove_circle_outline), onPressed: _people == 1 ? null : () => setState(() => _people--)),
            IconButton(tooltip: words.toolsOneMore, icon: const Icon(Icons.add_circle_outline), onPressed: _people == 20 ? null : () => setState(() => _people++)),
          ]),
        ),
        ListTile(title: Text(words.toolsTheEveningCosts), trailing: Text(formatPaise(total, freeLabel: false), style: AppTheme.display(24))),
        if (_people > 1) ListTile(title: Text(words.toolsPerPerson), trailing: Text(formatPaise(each, freeLabel: false))),
      ]),
      if (typed.isNotEmpty)
        Center(
          child: TextButton(
            onPressed: () {
              ref.read(eveningBudgetProvider.notifier).clear();
              setState(() => _round++);
            },
            child: Text(words.toolsEmptyAllFields),
          ),
        ),
    ]);
  }
}

/// Costs are kept as "payer|paise|what", one per line.
List<Cost> readCosts(String stored) => [
      for (final line in stored.split('\n'))
        if (line.split('|') case [final payer, final paise, final what] when int.tryParse(paise) != null) (payer: payer, paise: int.parse(paise), what: what),
    ];
String writeCosts(List<Cost> costs) => costs.map((c) => '${c.payer}|${c.paise}|${c.what.replaceAll(RegExp(r'[|\n]'), ' ')}').join('\n');

class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key});

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  final _what = TextEditingController(), _amount = TextEditingController();
  String? _payer;

  @override
  void dispose() {
    _what.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(splitProvider);
    final store = ref.read(splitProvider.notifier);
    final people = (stored['people'] ?? '').split('\n').where((p) => p.isNotEmpty).toList();
    final costs = readCosts(stored['costs'] ?? '');
    final payments = settleUp(people, costs);
    final total = costs.fold(0, (n, c) => n + c.paise);
    final paise = parseRupees(_amount.text);
    final payer = people.contains(_payer) ? _payer : people.firstOrNull;
    String line(Payment p) => words.toolsPays(p.from, p.to, formatPaise(p.paise));
    return ReadingPage(title: words.toolsSplitTheCost, children: [
      SectionTitle(words.toolsWhoWasThere, padding: _pad),
      Padding(
        padding: _side,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
          if (people.isNotEmpty)
            Wrap(spacing: BsSpace.sm, children: [
              for (final p in people)
                InputChip(
                  label: Text(p),
                  deleteButtonTooltipMessage: words.toolsRemove(p),
                  onDeleted: () {
                    store.put('people', ([...people]..remove(p)).join('\n'));
                    store.put('costs', writeCosts([for (final c in costs) if (c.payer != p) c]));
                  },
                ),
            ]),
          _AddLine(
            label: words.toolsAddAName,
            onAdd: (n) {
              final name = n.replaceAll('|', ' ');
              if (!people.contains(name) && people.length < 20) store.put('people', [...people, name].join('\n'));
            },
          ),
        ]),
      ),
      if (people.length > 1) ...[
        SectionTitle(words.toolsWhoPaidWhat, padding: _pad),
        Padding(
          padding: _side,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
            Wrap(spacing: BsSpace.sm, children: [for (final p in people) ChoiceChip(label: Text(p), selected: payer == p, onSelected: (_) => setState(() => _payer = p))]),
            TextField(controller: _what, maxLength: 40, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.toolsWhatFor, hintText: words.toolsDinner, counterText: '')),
            TextField(
              controller: _amount,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: words.toolsAmount, prefixText: '₹ '),
            ),
            FilledButton(
              onPressed: paise == null || paise == 0
                  ? null
                  : () {
                      store.put('costs', writeCosts([...costs, (payer: payer!, paise: paise, what: _what.text.trim())]));
                      _what.clear();
                      setState(_amount.clear);
                    },
              child: Text(words.toolsAddThisCost),
            ),
          ]),
        ),
        if (costs.isNotEmpty) ...[
          const SizedBox(height: BsSpace.lg),
          RowGroup(children: [
            for (final (i, c) in costs.indexed)
              ListTile(
                title: Text(c.what.isEmpty ? words.toolsCost : c.what),
                subtitle: Text(words.toolsPaid(c.payer, formatPaise(c.paise))),
                trailing: IconButton(tooltip: words.toolsRemoveThisCost, icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => store.put('costs', writeCosts([...costs]..removeAt(i)))),
              ),
          ]),
          SectionTitle(words.toolsToSettleUp, padding: _pad),
          RowGroup(children: [
            if (payments.isEmpty) ListTile(leading: const Icon(Icons.check_circle_outline_rounded), title: Text(words.toolsYoureAllEven)),
            for (final p in payments) ListTile(leading: const Icon(Icons.arrow_forward_rounded), title: Text(line(p))),
          ]),
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
              Text(words.toolsInAllSharedEquallyBIGSHOROnly(formatPaise(total)), style: Theme.of(context).textTheme.bodySmall),
              OutlinedButton.icon(
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(words.toolsShareWithTheGroup),
                onPressed: () => shareTextFrom(context, [for (final c in costs) '${c.what.isEmpty ? words.toolsCost : c.what}: ${words.toolsPaid(c.payer, formatPaise(c.paise))}', '', for (final p in payments) line(p)].join('\n')),
              ),
              TextButton(onPressed: store.clear, child: Text(words.toolsStartANewSplit)),
            ]),
          ),
        ],
      ],
    ]);
  }
}

/// One question at a time, from the deck you pick.
class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  String _deck = BsContent.conversationCards.keys.first;
  late List<String> _order = _shuffled();
  int _at = 0;

  List<String> _shuffled() => [...BsContent.conversationCards[_deck]!]..shuffle();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kept = ref.watch(keptCardsProvider);
    final card = _order[_at];
    return ReadingPage(title: words.toolsConversationCards, children: [
      Padding(
        padding: _side,
        child: Wrap(spacing: BsSpace.sm, children: [
          for (final d in BsContent.conversationCards.keys)
            ChoiceChip(
              label: Text(d),
              selected: _deck == d,
              onSelected: (_) => setState(() {
                _deck = d;
                _order = _shuffled();
                _at = 0;
              }),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Container(
          constraints: const BoxConstraints(minHeight: 220),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(BsSpace.xl),
          decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(BsRadius.sheet)),
          child: Semantics(liveRegion: true, child: Text(card, textAlign: TextAlign.center, style: AppTheme.display(24, color: scheme.onPrimaryContainer))),
        ),
      ),
      Padding(
        padding: _side,
        child: Wrap(alignment: WrapAlignment.center, spacing: BsSpace.md, runSpacing: BsSpace.sm, children: [
          OutlinedButton.icon(
            onPressed: () => ref.read(keptCardsProvider.notifier).toggle(card),
            icon: Icon(kept.contains(card) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            label: Text(kept.contains(card) ? words.toolsKept : words.toolsKeep),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: BsSpace.xl)),
            onPressed: () {
              BsHaptics.tick();
              setState(() {
                if (_at + 1 == _order.length) {
                  _order = _shuffled();
                  _at = 0;
                } else {
                  _at++;
                }
              });
            },
            icon: const Icon(Icons.navigate_next_rounded),
            label: Text(words.toolsNextQuestion),
          ),
        ]),
      ),
      if (kept.isNotEmpty) ...[
        SectionTitle(words.toolsYourFavourites, count: kept.length, padding: _pad),
        RowGroup(children: [
          for (final k in kept)
            ListTile(title: Text(k), trailing: IconButton(tooltip: words.toolsRemoveFromFavourites, icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => ref.read(keptCardsProvider.notifier).remove(k))),
        ]),
      ],
    ]);
  }
}

/// Tickets and saved events in date order, with clashes pointed out.
class MyCalendarScreen extends ConsumerWidget {
  const MyCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedEventsProvider).value ?? const <String>{};
    final days = calendarEntries(ref.watch(myTicketsProvider).value ?? const [], [for (final e in ref.watch(upcomingEventsProvider).value ?? const []) if (saved.contains(e.id)) (id: e.id, title: e.title, start: e.startsAt, end: e.endsAt)], DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(words.toolsMyCalendar)),
      body: days.isEmpty
          ? EmptyState(icon: Icons.calendar_month_outlined, title: words.toolsNothingPlannedYet, message: words.toolsEventsYouBookOrSaveShow, actionLabel: words.toolsFindEvents, onAction: () => context.go('/explore'))
          : ListView(padding: const EdgeInsets.only(bottom: BsSpace.xxl), children: [
              for (final (i, e) in days.indexed)
                ContentWidth(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (i == 0 || calendarDaysBetween(days[i - 1].start, e.start) != 0) SectionTitle(dayLabel(e.start), padding: _pad),
                    RowGroup(children: [
                      ListTile(
                        leading: Icon(e.booked ? Icons.confirmation_number_rounded : Icons.favorite_border_rounded, semanticLabel: e.booked ? words.toolsBooked : words.toolsSaved),
                        title: Text(e.title),
                        subtitle: Text([formatEventRange(e.start, e.end), if (e.clash) words.toolsAtTheSameTimeAsAnother].join('\n')),
                        trailing: _go,
                        onTap: () => context.push('/e/${e.id}'),
                      ),
                    ]),
                    const SizedBox(height: BsSpace.sm),
                  ]),
                ),
            ]),
    );
  }
}

typedef PlannedEvent = ({String id, String title, DateTime start, DateTime end});

/// What's still to come, soonest first. An event that is both booked and saved counts as booked.
List<({String id, String title, DateTime start, DateTime end, bool booked, bool clash})> calendarEntries(List<Map<String, dynamic>> tickets, List<PlannedEvent> saved, DateTime now) {
  final booked = <String, PlannedEvent>{};
  for (final t in tickets) {
    final e = t['events'] as Map?;
    final start = DateTime.tryParse('${e?['starts_at']}');
    if (e == null || start == null || t['status'] == 'cancelled') continue;
    booked[e['id'] as String] = (id: e['id'] as String, title: e['title'] as String, start: start, end: DateTime.tryParse('${e['ends_at']}') ?? start.add(const Duration(hours: 2)));
  }
  final all = [...booked.values, for (final s in saved) if (!booked.containsKey(s.id)) s].where((e) => e.end.isAfter(now)).toList()..sort((a, b) => a.start.compareTo(b.start));
  return [
    for (final e in all) (id: e.id, title: e.title, start: e.start, end: e.end, booked: booked.containsKey(e.id), clash: all.any((o) => o.id != e.id && o.start.isBefore(e.end) && e.start.isBefore(o.end))),
  ];
}

/// Who to call and what a helper should know. Stays on this phone.
class EmergencyCardScreen extends ConsumerStatefulWidget {
  const EmergencyCardScreen({super.key});

  @override
  ConsumerState<EmergencyCardScreen> createState() => _EmergencyCardScreenState();
}

class _EmergencyCardScreenState extends ConsumerState<EmergencyCardScreen> {
  late bool _edit = ref.read(emergencyCardProvider).isEmpty;
  late final _text = {for (final f in _fields) f.$1: TextEditingController(text: ref.read(emergencyCardProvider)[f.$1])};

  static List<(String, String, int)> get _fields => [
        ('contact', words.toolsWhoToCall, 60),
        ('phone', words.toolsTheirPhoneNumber, 20),
        ('contact2', words.toolsSecondPerson, 60),
        ('phone2', words.toolsSecondPhoneNumber, 20),
        ('blood', words.toolsBloodGroup, 10),
        ('allergies', words.toolsAllergies, 200),
        ('medicine', words.toolsMedicineYouTake, 200),
        ('conditions', words.toolsConditionsToKnowAbout, 200),
        ('notes', words.toolsAnythingElseThatHelps, 300),
      ];

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    for (final f in _fields) {
      ref.read(emergencyCardProvider.notifier).put(f.$1, _text[f.$1]!.text.trim());
    }
    setState(() => _edit = ref.read(emergencyCardProvider).isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(emergencyCardProvider);
    return ReadingPage(title: words.toolsEmergencyCard, children: [
      Padding(padding: _side, child: NoticeBox(icon: Icons.lock_outline_rounded, text: words.toolsOnlyOnThisPhoneBIGSHORNever)),
      const SizedBox(height: BsSpace.lg),
      if (_edit)
        Padding(
          padding: _side,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
            for (final (id, label, max) in _fields)
              TextField(
                controller: _text[id],
                maxLength: max,
                keyboardType: id.startsWith('phone') ? TextInputType.phone : null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: label, counterText: ''),
              ),
            FilledButton(onPressed: _save, child: Text(words.toolsSaveOnThisPhone)),
          ]),
        )
      else ...[
        RowGroup(children: [
          for (final (id, label, _) in _fields)
            if (card[id] case final value?)
              ListTile(
                title: Text(label, style: Theme.of(context).textTheme.labelLarge),
                subtitle: Text(value, style: Theme.of(context).textTheme.titleMedium),
                trailing: id.startsWith('phone') ? IconButton.filled(tooltip: words.toolsCall(value), icon: const Icon(Icons.call_rounded), onPressed: () => callNumber(context, value)) : null,
              ),
        ]),
        Padding(padding: const EdgeInsets.all(BsSpace.lg), child: OutlinedButton.icon(onPressed: () => setState(() => _edit = true), icon: const Icon(Icons.edit_outlined), label: Text(words.toolsChange))),
      ],
      Center(child: TextButton.icon(onPressed: () => context.push('/safety'), icon: const Icon(Icons.health_and_safety_outlined), label: Text(words.toolsHelplines))),
    ]);
  }
}
