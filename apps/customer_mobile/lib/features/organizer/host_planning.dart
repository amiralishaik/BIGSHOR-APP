import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_localization/words.dart';
import '../help/help_screens.dart';
import '../tools/going_out_tools.dart' show MoneyRows;
import '../tools/tools_math.dart';
import '../tools/tools_prefs.dart';
import 'organizer_repository.dart';


const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
const _side = EdgeInsets.symmetric(horizontal: BsSpace.lg);

/// Pick a kind of event and a start, and get the whole evening with clock times.
class RunSheetScreen extends StatefulWidget {
  const RunSheetScreen({super.key});

  @override
  State<RunSheetScreen> createState() => _RunSheetScreenState();
}

class _RunSheetScreenState extends State<RunSheetScreen> {
  var _sheet = BsContent.runSheets.first;
  TimeOfDay _start = const TimeOfDay(hour: 19, minute: 0);

  @override
  Widget build(BuildContext context) {
    final times = runTimes(DateTime(2026, 1, 15, _start.hour, _start.minute), _sheet.minutes);
    return ReadingPage(title: words.planningRunSheet, children: [
      Padding(
        padding: _side,
        child: Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [for (final s in BsContent.runSheets) ChoiceChip(label: Text(s.name), selected: s.id == _sheet.id, onSelected: (_) => setState(() => _sheet = s))]),
      ),
      const SizedBox(height: BsSpace.lg),
      RowGroup(children: [
        ListTile(
          leading: const Icon(Icons.schedule_rounded),
          title: Text(words.planningStartsAt(formatClock(DateTime(2026, 1, 15, _start.hour, _start.minute)))),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () async {
            final t = await showTimePicker(context: context, initialTime: _start);
            if (t != null) setState(() => _start = t);
          },
        ),
      ]),
      SectionTitle(words.planningThePlan, padding: _pad),
      RowGroup(children: [
        for (final (i, s) in _sheet.steps.indexed) ListTile(leading: SizedBox(width: 76, child: Text(formatClock(times[i]), style: const TextStyle(fontWeight: FontWeight.w700))), title: Text(s)),
      ]),
      Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.ios_share_rounded),
          label: Text(words.planningSendToTheTeam),
          onPressed: () => shareTextFrom(context, [_sheet.name, for (final (i, s) in _sheet.steps.indexed) '${formatClock(times[i])}  $s'].join('\n')),
        ),
      ),
    ]);
  }
}

/// Costs against income, with how many tickets it takes to cover them.
class EventBudgetScreen extends ConsumerStatefulWidget {
  const EventBudgetScreen({super.key});

  @override
  ConsumerState<EventBudgetScreen> createState() => _EventBudgetScreenState();
}

class _EventBudgetScreenState extends ConsumerState<EventBudgetScreen> {
  late final _guests = TextEditingController(text: ref.read(eventBudgetProvider)['guests'] ?? '100');
  int _round = 0;

  static List<({String id, String label, String? hint})> get _fixed => [
        (id: 'venue', label: words.planningVenue, hint: null),
        (id: 'sound', label: words.planningSoundLightAndScreen, hint: null),
        (id: 'artists', label: words.planningArtistsOrSpeakers, hint: null),
        (id: 'staff', label: words.planningStaffAndSecurity, hint: null),
        (id: 'permits', label: words.planningPermitsAndInsurance, hint: null),
        (id: 'marketing', label: words.planningPostersAndAdvertising, hint: null),
        (id: 'other', label: words.planningAnythingElse, hint: words.planningKeepATenthOfTheTotal),
      ];
  static List<({String id, String label, String? hint})> get _perGuest => [(id: 'food', label: words.planningFoodAndDrinkPerGuest, hint: null), (id: 'gift', label: words.planningBadgePrintOrGiftPerGuest, hint: null)];
  static List<({String id, String label, String? hint})> get _income => [(id: 'ticket', label: words.planningTicketPrice, hint: words.planningWhatReachesYouAfterFeesFrom), (id: 'sponsors', label: words.planningSponsors, hint: null), (id: 'stalls', label: words.planningStallsAndSales, hint: null)];

  @override
  void dispose() {
    _guests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(eventBudgetProvider);
    int sum(List<({String id, String label, String? hint})> rows) => rows.fold(0, (n, r) => n + (parseRupees(v[r.id] ?? '') ?? 0));
    int one(String id) => parseRupees(v[id] ?? '') ?? 0;
    final guests = int.tryParse(_guests.text) ?? 0;
    final r = eventResult(fixed: sum(_fixed), perGuest: sum(_perGuest), income: one('sponsors') + one('stalls'), ticket: one('ticket'), guests: guests);
    Widget rows(String title, List<({String id, String label, String? hint})> list) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(title, padding: _pad),
          Padding(padding: _side, child: MoneyRows(key: ValueKey('$title$_round'), store: eventBudgetProvider, rows: list, onChanged: () {})),
        ]);
    return ReadingPage(title: words.planningEventBudget, children: [
      Padding(
        padding: _side,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(BsSpace.xl),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: BsSpace.xs, children: [
              Text(r.profit < 0 ? words.planningYouLose : words.planningYouKeep),
              Text(formatPaise(r.profit.abs(), freeLabel: false), style: AppTheme.display(BsFontSize.display)),
              Text(switch (r.breakEven) {
                null => words.planningEachGuestCostsAsMuchAs,
                0 => words.planningYourCostsAreCoveredBeforeThe,
                final n => words.planningTicketsCoverYourCosts(n, formatCount(n)),
              }),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, 0),
        child: TextField(
          controller: _guests,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          onChanged: (t) => ref.read(eventBudgetProvider.notifier).put('guests', t),
          decoration: InputDecoration(labelText: words.planningGuestsWhoPay),
        ),
      ),
      rows(words.planningCostsThatStayTheSame, _fixed),
      rows(words.planningCostsForEveryGuest, _perGuest),
      rows(words.planningMoneyComingIn, _income),
      const SizedBox(height: BsSpace.lg),
      if (v.isNotEmpty)
        Center(
          child: TextButton(
            onPressed: () {
              ref.read(eventBudgetProvider.notifier).clear();
              setState(() => _round++);
            },
            child: Text(words.planningEmptyAllFields),
          ),
        ),
      Padding(padding: const EdgeInsets.all(BsSpace.lg), child: Text(words.planningAPlanNotAccountsItStays, style: Theme.of(context).textTheme.bodySmall)),
    ]);
  }
}

/// How many people fit in a room, for each way of setting it up.
class RoomSizeScreen extends StatefulWidget {
  const RoomSizeScreen({super.key});

  @override
  State<RoomSizeScreen> createState() => _RoomSizeScreenState();
}

class _RoomSizeScreenState extends State<RoomSizeScreen> {
  final _length = TextEditingController(text: '12'), _width = TextEditingController(text: '8');
  double _usable = 80;
  bool _feet = false;

  @override
  void dispose() {
    _length.dispose();
    _width.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = _feet ? 0.3048 : 1.0;
    final l = (double.tryParse(_length.text) ?? 0) * unit, w = (double.tryParse(_width.text) ?? 0) * unit;
    Widget side(TextEditingController c, String label) => Expanded(child: TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: label)));
    return ReadingPage(title: words.planningRoomSize, children: [
      Padding(
        padding: _side,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          SegmentedButton<bool>(showSelectedIcon: false, segments: [ButtonSegment(value: false, label: Text(words.planningMetres)), ButtonSegment(value: true, label: Text(words.planningFeet))], selected: {_feet}, onSelectionChanged: (s) => setState(() => _feet = s.first)),
          Row(spacing: BsSpace.md, children: [side(_length, words.planningLength), side(_width, words.planningWidth)]),
          Text(words.planningOfTheFloorIsFreeFor(_usable.round())),
          Slider(value: _usable, min: 40, max: 100, divisions: 12, label: '${_usable.round()}%', onChanged: (v) => setState(() => _usable = v)),
        ]),
      ),
      RowGroup(children: [
        for (final r in BsContent.roomLayouts) ListTile(title: Text(r.name), trailing: Text(formatCount(roomCapacity(l, w, r.metres.toDouble(), usable: _usable / 100)), style: AppTheme.display(22))),
      ]),
      Padding(padding: const EdgeInsets.all(BsSpace.lg), child: NoticeBox(icon: Icons.warning_amber_rounded, urgent: true, text: words.planningAFirstGuessOnlyTheNumber)),
    ]);
  }
}

/// Safety, access, waste and welcome checks. Ticks stay on this phone.
class HostChecksScreen extends ConsumerWidget {
  const HostChecksScreen({super.key, this.eventId});
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = eventId ?? 'any';
    final ticked = ref.watch(hostChecksProvider);
    final mine = ticked.where((t) => t.startsWith('$key:')).length;
    return ReadingPage(title: words.planningSafetyAccessAndWelcome, children: [
      for (final MapEntry(key: group, value: lines) in BsContent.hostChecks.entries) ...[
        SectionTitle(words.planningOf(group, lines.where((l) => ticked.contains('$key:$l')).length, lines.length), padding: _pad),
        RowGroup(children: [
          for (final l in lines) CheckboxListTile(controlAffinity: ListTileControlAffinity.leading, value: ticked.contains('$key:$l'), title: Text(l), onChanged: (_) => ref.read(hostChecksProvider.notifier).toggle('$key:$l')),
        ]),
      ],
      if (mine > 0)
        Center(child: TextButton.icon(icon: const Icon(Icons.restart_alt_rounded), label: Text(words.planningStartAgain), onPressed: () => ref.read(hostChecksProvider.notifier).save([for (final t in ticked) if (!t.startsWith('$key:')) t]))),
    ]);
  }
}

/// Letters to copy: venues, speakers, sponsors, neighbours.
class LettersScreen extends StatelessWidget {
  const LettersScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(title: words.planningLettersAndMessages, children: [
        Padding(padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg), child: Text(words.planningCopyOneThenFillInThe)),
        RowGroup(children: [
          for (final l in BsContent.letters)
            ExpansionTile(
              title: Text(l.name),
              shape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectionArea(child: Text(l.body)),
                TextButton.icon(onPressed: () => copyText(context, l.body, words.planningCopied), icon: const Icon(Icons.copy_rounded, size: 18), label: Text(words.planningCopy)),
              ],
            ),
        ]),
      ]);
}

/// Who does what on the day.
class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(title: words.planningWhoDoesWhat, children: [
        for (final r in BsContent.teamRoles) ...[
          SectionTitle(r.name, padding: _pad),
          Padding(
            padding: _side,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(BsSpace.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Paragraphs([for (final d in r.duties) '- $d']),
                  TextButton.icon(onPressed: () => shareTextFrom(context, [r.name, for (final d in r.duties) '- $d'].join('\n')), icon: const Icon(Icons.ios_share_rounded, size: 18), label: Text(words.planningSendThisRole)),
                ]),
              ),
            ),
          ),
        ],
      ]);
}

String teamRoleLabel(String role) => switch (role) { 'owner' => words.planningOwner, 'manager' => words.planningManager, _ => words.planningTicketScanner };

/// The people who run an organizer page. Owners add and remove them.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key, required this.organizerId});
  final String organizerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    final owner = ref.watch(myOrganizersProvider).value?.any((o) => o.id == organizerId && o.role == 'owner') ?? false;
    final repo = ref.read(organizerRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(words.planningTeam)),
      floatingActionButton: !owner
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.person_add_alt_rounded),
              label: Text(words.planningAddSomeone),
              onPressed: () async {
                final v = await showModalBottomSheet<(String, String)>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _MemberSheet());
                if (v == null || !context.mounted) return;
                if (await runWithFeedback(context, () => repo.addTeamMember(organizerId, v.$1, v.$2), done: words.planningAddedTheyreToldRightAway)) ref.invalidate(teamProvider(organizerId));
              },
            ),
      body: AsyncView(
        value: ref.watch(teamProvider(organizerId)),
        onRetry: () => ref.invalidate(teamProvider(organizerId)),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(icon: Icons.groups_outlined, title: words.planningNoTeamToShow),
        builder: (list) => ListView(padding: const EdgeInsets.only(top: BsSpace.lg, bottom: 120), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              RowGroup(children: [
                for (final m in list)
                  ListTile(
                    title: Text(m['full_name'] as String),
                    subtitle: Text('@${m['username']} · ${teamRoleLabel(m['role'] as String)}'),
                    trailing: m['role'] == 'owner' || !(owner || m['profile_id'] == me)
                        ? null
                        : IconButton(
                            tooltip: m['profile_id'] == me ? words.planningLeaveThisTeam2 : words.planningRemove3(m['full_name']),
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: () async {
                              final self = m['profile_id'] == me;
                              final sure = await confirm(context, icon: Icons.person_remove_outlined, title: self ? words.planningLeaveThisTeam : words.planningRemove2(m['full_name']), message: words.planningTheyLoseAccessToItsEvents, action: self ? words.planningLeave : words.planningRemove, cancel: words.planningCancel);
                              if (!sure || !context.mounted) return;
                              if (await runWithFeedback(context, () => repo.removeTeamMember(organizerId, m['profile_id'] as String))) {
                                ref.invalidate(teamProvider(organizerId));
                                if (self) ref.invalidate(myOrganizersProvider);
                              }
                            },
                          ),
                  ),
              ]),
              Padding(padding: const EdgeInsets.all(BsSpace.lg), child: Text(words.planningManagersEditEventsSeeSalesAnd, style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _MemberSheet extends StatefulWidget {
  const _MemberSheet();

  @override
  State<_MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends State<_MemberSheet> {
  final _name = TextEditingController();
  String _role = 'scanner';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim().replaceFirst('@', '').toLowerCase();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
        Text(words.planningAddSomeone, style: AppTheme.display(24)),
        TextField(controller: _name, autocorrect: false, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.planningTheirBIGSHORUsername, prefixText: '@')),
        Wrap(spacing: BsSpace.sm, children: [for (final r in const ['scanner', 'manager']) ChoiceChip(label: Text(teamRoleLabel(r)), selected: _role == r, onSelected: (_) => setState(() => _role = r))]),
        FilledButton(onPressed: name.length < 3 ? null : () => Navigator.pop(context, (name, _role)), child: Text(words.planningAddToTheTeam)),
      ]),
    );
  }
}
