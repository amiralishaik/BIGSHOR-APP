import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/note_sheet.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_localization/words.dart';
import 'package:bigshor_shared_models/event_models.dart';
import '../events/comments_sheet.dart';
import '../events/community_repository.dart' hide Row;
import '../events/polls.dart';
import '../help/help_screens.dart';
import 'organizer_repository.dart';


const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
const _side = EdgeInsets.symmetric(horizontal: BsSpace.lg);

int _int(Object? v) => (v as num?)?.toInt() ?? 0;

/// Sales, visits and private feedback for one event.
class EventStatsScreen extends ConsumerWidget {
  const EventStatsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.hostPagesSalesAndVisits)),
        body: AsyncView(
          value: ref.watch(eventStatsProvider(eventId)),
          onRetry: () => ref.invalidate(eventStatsProvider(eventId)),
          isEmpty: (s) => s.isEmpty,
          empty: EmptyState(icon: Icons.insights_rounded, title: words.hostPagesNoNumbersYet),
          builder: (s) {
            final views = _int(s['views']), sold = _int(s['sold']);
            final daily = ((s['daily'] as List?) ?? const []).cast<Map<String, dynamic>>();
            final tiers = ((s['tiers'] as List?) ?? const []).cast<Map<String, dynamic>>();
            final feedback = ((s['feedback'] as Map?) ?? const {}).cast<String, dynamic>();
            final comments = ((feedback['comments'] as List?) ?? const []).cast<Map<String, dynamic>>();
            return RefreshIndicator(
              onRefresh: () => ref.refresh(eventStatsProvider(eventId).future),
              child: ListView(padding: const EdgeInsets.only(bottom: BsSpace.xxl), children: [
                ContentWidth(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const SizedBox(height: BsSpace.lg),
                    RowGroup(children: [
                      for (final (label, value) in [
                        (words.hostPagesPageVisits, formatCount(views)),
                        (words.hostPagesSavedBy, formatCount(_int(s['saves']))),
                        (words.hostPagesOnTheWaitingList, formatCount(_int(s['waitlist']))),
                        (words.hostPagesTicketsBooked, formatCount(sold)),
                        (words.hostPagesCheckedIn, formatCount(_int(s['checked_in']))),
                        (words.hostPagesCancelled, formatCount(_int(s['cancelled']))),
                        (words.hostPagesTicketSales, formatPaise(_int(s['sales_paise']), freeLabel: false)),
                        (words.hostPagesGivenAsDiscounts, formatPaise(_int(s['discounts_paise']), freeLabel: false)),
                        if (views > 0) (words.hostPagesTicketsPer100Visits, (sold * 100 / views).toStringAsFixed(1)),
                      ])
                        ListTile(title: Text(label), trailing: Text(value, style: AppTheme.display(20))),
                    ]),
                    if (daily.isNotEmpty) ...[
                      SectionTitle(words.hostPagesTicketsLastDays(daily.length), padding: _pad),
                      Padding(padding: _side, child: DailyBars(daily: daily)),
                    ],
                    if (tiers.isNotEmpty) ...[
                      SectionTitle(words.hostPagesByTicketType, padding: _pad),
                      RowGroup(children: [
                        for (final t in tiers)
                          ListTile(
                            title: Text(t['name'] as String),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: BsSpace.sm),
                              child: LinearProgressIndicator(value: _int(t['quantity']) == 0 ? 0 : _int(t['sold']) / _int(t['quantity']), semanticsLabel: words.hostPagesTicketsBooked),
                            ),
                            trailing: Text(words.hostPagesOf(formatCount(_int(t['sold'])), formatCount(_int(t['quantity'])))),
                          ),
                      ]),
                    ],
                    if (_int(feedback['count']) > 0) ...[
                      SectionTitle(words.hostPagesPrivateFeedback, count: _int(feedback['count']), padding: _pad),
                      RowGroup(children: [
                        ListTile(leading: const Icon(Icons.favorite_outline_rounded), title: Text(words.hostPagesWouldTellAFriendOutOf((feedback['average'] as num).toStringAsFixed(1)))),
                        for (final c in comments)
                          ListTile(
                            title: Text([if (c['best'] != null) words.hostPagesBest(c['best']), if (c['improve'] != null) words.hostPagesToChange(c['improve'])].join('\n')),
                          ),
                      ]),
                    ],
                  ]),
                ),
              ]),
            );
          },
        ),
      );
}

/// One bar per day, with the number on top and the date below.
class DailyBars extends StatelessWidget {
  const DailyBars({super.key, required this.daily});
  final List<Map<String, dynamic>> daily;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final most = daily.fold(1, (m, d) => math.max(m, _int(d['tickets'])));
    DateTime day(Map<String, dynamic> d) => DateTime.parse(d['day'] as String);
    return Semantics(
      label: [for (final d in daily) if (_int(d['tickets']) > 0) '${formatDay(day(d))}: ${formatCount(_int(d['tickets']))}'].join(', '),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: SizedBox(
          height: 170,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final d in daily)
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  if (_int(d['tickets']) > 0) FittedBox(fit: BoxFit.scaleDown, child: Text(formatCount(_int(d['tickets'])), style: const TextStyle(fontSize: BsFontSize.caption))),
                  Container(
                    height: 4 + 96 * _int(d['tickets']) / most,
                    margin: const EdgeInsets.symmetric(horizontal: 2, vertical: BsSpace.xs),
                    decoration: BoxDecoration(color: _int(d['tickets']) == 0 ? scheme.surfaceContainerHighest : scheme.primary, borderRadius: BorderRadius.circular(3)),
                  ),
                  FittedBox(fit: BoxFit.scaleDown, child: Text('${day(d).day}', style: const TextStyle(fontSize: BsFontSize.caption))),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

/// A spreadsheet-ready guest list. Cells that a spreadsheet would run as a formula are defused.
String guestCsv(List<Map<String, dynamic>> guests) {
  String cell(Object? v) {
    var t = '${v ?? ''}';
    if (RegExp(r'^[=+\-@\t\r]').hasMatch(t)) t = "'$t";
    return '"${t.replaceAll('"', '""')}"';
  }

  return [
    'Name,Ticket type,Status,Checked in at,Ticket code',
    for (final g in guests) [g['holder'], g['tier'], g['status'], g['checked_in_at'], (g['ticket_id'] as String).substring(0, 8).toUpperCase()].map(cell).join(','),
  ].join('\r\n');
}

class GuestListScreen extends ConsumerStatefulWidget {
  const GuestListScreen({super.key, required this.eventId});
  final String eventId;

  @override
  ConsumerState<GuestListScreen> createState() => _GuestListScreenState();
}

class _GuestListScreenState extends ConsumerState<GuestListScreen> {
  String _find = '';
  bool? _in;

  @override
  Widget build(BuildContext context) {
    final guests = ref.watch(guestListProvider(widget.eventId));
    final all = guests.value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(words.hostPagesGuestList), actions: [
        if (all.isNotEmpty)
          IconButton(
            tooltip: words.hostPagesShareAsAFile,
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () async {
              final box = context.findRenderObject() as RenderBox?;
              final sure = await confirm(context, icon: Icons.lock_outline_rounded, title: words.hostPagesShareTheGuestList, message: words.hostPagesItHasTheNamesOfYour, action: words.hostPagesShare);
              if (!sure) return;
              await SharePlus.instance.share(ShareParams(
                files: [XFile.fromData(utf8.encode(guestCsv(all)), mimeType: 'text/csv')],
                fileNameOverrides: const ['guests.csv'],
                sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
              ));
            },
          ),
      ]),
      body: AsyncView(
        value: guests,
        onRetry: () => ref.invalidate(guestListProvider(widget.eventId)),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(icon: Icons.group_outlined, title: words.hostPagesNoGuestsYet, message: words.hostPagesNamesShowUpHereAsPeople),
        builder: (list) {
          bool arrived(Map<String, dynamic> g) => g['checked_in_at'] != null;
          final shown = [for (final g in list) if ((_in == null || arrived(g) == _in) && (_find.isEmpty || matchesPerson({'full_name': g['holder']}, _find))) g];
          return RefreshIndicator(
            onRefresh: () => ref.refresh(guestListProvider(widget.eventId).future),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: BsSpace.xxl),
              itemCount: shown.length + 1,
              itemBuilder: (_, i) {
                if (i > 0) {
                  final g = shown[i - 1];
                  return ContentWidth(
                    child: ListTile(
                      leading: Icon(arrived(g) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: arrived(g) ? Theme.of(context).colorScheme.primary : null, semanticLabel: arrived(g) ? words.hostPagesArrived : words.hostPagesNotHereYet),
                      title: Text((g['holder'] as String?) ?? words.hostPagesGuest),
                      subtitle: Text([g['tier'], if (arrived(g)) words.hostPagesInAt(formatClock(DateTime.parse(g['checked_in_at'] as String)))].join(' · ')),
                    ),
                  );
                }
                final here = list.where(arrived).length;
                return ContentWidth(
                  child: Padding(
                    padding: const EdgeInsets.all(BsSpace.lg),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
                      Text(words.hostPagesOfAreHere(formatCount(here), formatCount(list.length)), style: AppTheme.display(22)),
                      TextField(onChanged: (v) => setState(() => _find = v.trim()), decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.hostPagesFindAName)),
                      Wrap(spacing: BsSpace.sm, children: [
                        for (final (label, value) in [(words.hostPagesEveryone, null), (words.hostPagesArrived, true), (words.hostPagesNotHereYet, false)]) ChoiceChip(label: Text(label), selected: _in == value, onSelected: (_) => setState(() => _in = value)),
                      ]),
                      if (shown.isEmpty) Text(words.hostPagesNobodyMatchesThat),
                    ]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Asks for a new date and time, then copies the event there as a draft.
Future<void> copyToNewDate(BuildContext context, WidgetRef ref, EventSummary e) async {
  final router = GoRouter.of(context);
  final start = e.startsAt.toLocal(), now = DateTime.now();
  final next = start.isAfter(now) ? start.add(const Duration(days: 7)) : now.add(const Duration(days: 14));
  final d = await showDatePicker(context: context, firstDate: now.add(const Duration(days: 1)), lastDate: DateTime(now.year + 3), initialDate: next, helpText: words.hostPagesNewDate);
  if (d == null || !context.mounted) return;
  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start), helpText: words.hostPagesNewStart);
  if (t == null || !context.mounted) return;
  String? id;
  final ok = await runWithFeedback(context, () async => id = await ref.read(organizerRepositoryProvider).duplicate(e.id, DateTime(d.year, d.month, d.day, t.hour, t.minute)), done: words.hostPagesCopiedAsADraftCheckIt);
  if (!ok) return;
  ref.invalidate(hostedEventsProvider);
  router.push('/host/event/$id');
}

/// What guests want to know before they come: doors, age, parking, access and house rules.
class GoodToKnowScreen extends ConsumerWidget {
  const GoodToKnowScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.hostPagesGoodToKnow)),
        body: AsyncView(value: ref.watch(eventDetailsProvider(eventId)), onRetry: () => ref.invalidate(eventDetailsProvider(eventId)), builder: (d) => _DetailsForm(eventId: eventId, saved: d)),
      );
}

class _DetailsForm extends ConsumerStatefulWidget {
  const _DetailsForm({required this.eventId, required this.saved});
  final String eventId;
  final Map<String, dynamic> saved;

  @override
  ConsumerState<_DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends ConsumerState<_DetailsForm> {
  static List<(String, String, int, String)> get _long => [
        ('what_to_bring', words.hostPagesWhatToBring, 500, words.hostPagesAPhotoIDAndALight),
        ('dress_code', words.hostPagesDressCode, 200, words.hostPagesComeAsYouAre),
        ('food', words.hostPagesFoodAndDrink, 300, words.hostPagesFoodTrucksFrom6PmVegetarian),
        ('parking', words.hostPagesParking, 300, words.hostPagesFreeForTwoWheelers100For),
        ('getting_there', words.hostPagesGettingThere, 500, words.hostPagesFiveMinutesOnFootFromIndiranagar),
        ('accessibility', words.hostPagesAccess, 500, words.hostPagesStepFreeEntranceOnTheLeft),
        ('house_rules', words.hostPagesHouseRules, 1000, words.hostPagesNoReEntryAfter9Pm),
      ];
  late final _text = {for (final f in _long) f.$1: TextEditingController(text: widget.saved[f.$1] as String?)};
  late final _age = TextEditingController(text: '${widget.saved['min_age'] ?? ''}');
  late final _doors = TextEditingController(text: '${widget.saved['doors_open_minutes'] ?? ''}');
  late final _languages = TextEditingController(text: ((widget.saved['languages'] as List?) ?? const []).join(', '));
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [..._text.values, _age, _doors, _languages]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(organizerRepositoryProvider).saveDetails(widget.eventId, {
        for (final e in _text.entries) e.key: e.value.text.trim().isEmpty ? null : e.value.text.trim(),
        'min_age': int.tryParse(_age.text),
        'doors_open_minutes': int.tryParse(_doors.text),
        'languages': [for (final l in _languages.text.split(',')) if (l.trim().isNotEmpty) l.trim()],
      }),
      done: words.hostPagesSavedGuestsSeeItOnThe,
    );
    if (ok) {
      ref.invalidate(eventDetailsProvider(widget.eventId));
      return nav.pop();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final doors = int.tryParse(_doors.text);
    final tooEarly = doors != null && doors > 600;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return ListView(padding: const EdgeInsets.all(BsSpace.lg), children: [
      ContentWidth(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.hostPagesFillInWhatAppliesWhatYou),
          TextField(controller: _doors, keyboardType: TextInputType.number, inputFormatters: [...digits, LengthLimitingTextInputFormatter(3)], onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.hostPagesDoorsOpenMinutesBeforeTheStart, errorText: tooEarly ? words.hostPagesAtMost600 : null)),
          TextField(controller: _age, keyboardType: TextInputType.number, inputFormatters: [...digits, LengthLimitingTextInputFormatter(2)], decoration: InputDecoration(labelText: words.hostPagesYoungestAge)),
          TextField(controller: _languages, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: words.hostPagesLanguagesOnStage, hintText: words.hostPagesHindiEnglish)),
          for (final (id, label, max, hint) in _long) TextField(controller: _text[id], maxLength: max, minLines: 1, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: label, hintText: hint, hintMaxLines: 2)),
          FilledButton(onPressed: _busy || tooEarly ? null : _save, child: Text(words.hostPagesSave)),
        ]),
      ),
    ]);
  }
}

/// Answers written once, so they aren't asked twenty times.
class FaqEditorScreen extends ConsumerWidget {
  const FaqEditorScreen({super.key, required this.eventId});
  final String eventId;

  Future<void> _edit(BuildContext context, WidgetRef ref, {String? id, String question = '', String answer = '', int sort = 0}) async {
    final v = await showModalBottomSheet<(String, String)>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _FaqSheet(question: question, answer: answer));
    if (v == null || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).saveFaq(eventId, v.$1, v.$2, id: id, sort: sort), done: words.hostPagesSaved)) ref.invalidate(eventFaqsProvider(eventId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faqs = ref.watch(eventFaqsProvider(eventId));
    final list = faqs.value ?? const [];
    final asked = {for (final f in list) f['question'] as String};
    return ReadingPage(title: words.hostPagesCommonQuestions, children: [
      AsyncView(
        value: faqs,
        onRetry: () => ref.invalidate(eventFaqsProvider(eventId)),
        builder: (l) => RowGroup(children: [
          for (final f in l)
            ListTile(
              title: Text(f['question'] as String),
              subtitle: Text(f['answer'] as String),
              onTap: () => _edit(context, ref, id: f['id'] as String, question: f['question'] as String, answer: f['answer'] as String),
              trailing: IconButton(
                tooltip: words.hostPagesRemoveThisQuestion2,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final sure = await confirm(context, icon: Icons.delete_outline_rounded, title: words.hostPagesRemoveThisQuestion, message: f['question'] as String, action: words.hostPagesRemove, cancel: words.hostPagesKeepIt);
                  if (!sure || !context.mounted) return;
                  if (await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).removeFaq(f['id'] as String))) ref.invalidate(eventFaqsProvider(eventId));
                },
              ),
            ),
          ListTile(leading: const Icon(Icons.add_rounded), title: Text(words.hostPagesWriteAQuestion), onTap: () => _edit(context, ref, sort: l.length)),
        ]),
      ),
      SectionTitle(words.hostPagesIdeas, padding: _pad),
      RowGroup(children: [
        for (final i in BsContent.faqIdeas)
          if (!asked.contains(i.question)) ListTile(title: Text(i.question), trailing: const Icon(Icons.add_rounded), onTap: () => _edit(context, ref, question: i.question, answer: i.answer, sort: list.length)),
      ]),
    ]);
  }
}

/// True while a template still has a "[place]" to fill in.
bool hasBlanks(String text) => RegExp(r'\[[^\]\n]{1,80}\]').hasMatch(text);

class _FaqSheet extends StatefulWidget {
  const _FaqSheet({required this.question, required this.answer});
  final String question, answer;

  @override
  State<_FaqSheet> createState() => _FaqSheetState();
}

class _FaqSheetState extends State<_FaqSheet> {
  late final _q = TextEditingController(text: widget.question), _a = TextEditingController(text: widget.answer);

  @override
  void dispose() {
    _q.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blanks = hasBlanks(_a.text);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
        Text(words.hostPagesQuestionAndAnswer, style: AppTheme.display(24)),
        TextField(controller: _q, maxLength: 200, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.hostPagesQuestion)),
        TextField(controller: _a, maxLength: 1000, minLines: 3, maxLines: 8, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.hostPagesAnswer2, alignLabelWithHint: true)),
        if (blanks) Text(words.hostPagesFillInThePartsInBrackets, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        FilledButton(onPressed: blanks || _q.text.trim().length < 3 || _a.text.trim().isEmpty ? null : () => Navigator.pop(context, (_q.text.trim(), _a.text.trim())), child: Text(words.hostPagesSave)),
      ]),
    );
  }
}

class HostPollsScreen extends ConsumerWidget {
  const HostPollsScreen({super.key, required this.eventId});
  final String eventId;

  Future<void> _create(BuildContext context, WidgetRef ref, {String question = '', List<String> options = const ['', '']}) async {
    final v = await showModalBottomSheet<({String question, List<String> options, DateTime? closes})>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _PollSheet(question: question, options: options));
    if (v == null || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(communityProvider).createPoll(eventId, v.question, v.options, v.closes), done: words.hostPagesYourPollIsOpen)) ref.invalidate(eventPollsProvider(eventId));
  }

  Future<void> _close(BuildContext context, WidgetRef ref, String id) async {
    final sure = await confirm(context, icon: Icons.lock_clock_outlined, title: words.hostPagesCloseThisPoll, message: words.hostPagesNobodyCanVoteAfterThisAnd, action: words.hostPagesCloseIt, cancel: words.hostPagesKeepItOpen);
    if (!sure || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(communityProvider).closePoll(id), done: words.hostPagesPollClosed)) ref.invalidate(eventPollsProvider(eventId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final polls = ref.watch(eventPollsProvider(eventId));
    return ReadingPage(title: words.hostPagesPolls, children: [
      Padding(padding: _side, child: Text(words.hostPagesAskYourGuestsBeforeYouDecide)),
      Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          FilledButton.icon(onPressed: () => _create(context, ref), icon: const Icon(Icons.add_rounded), label: Text(words.hostPagesNewPoll)),
          for (final p in polls.value ?? const <Map<String, dynamic>>[]) PollCard(poll: p, eventId: eventId, canVote: false, onClose: () => _close(context, ref, p['id'] as String)),
        ]),
      ),
      SectionTitle(words.hostPagesIdeas, padding: _pad),
      RowGroup(children: [
        for (final i in BsContent.pollIdeas) ListTile(title: Text(i.question), subtitle: Text(i.options.join(' · ')), trailing: const Icon(Icons.add_rounded), onTap: () => _create(context, ref, question: i.question, options: i.options)),
      ]),
    ]);
  }
}

class _PollSheet extends StatefulWidget {
  const _PollSheet({required this.question, required this.options});
  final String question;
  final List<String> options;

  @override
  State<_PollSheet> createState() => _PollSheetState();
}

class _PollSheetState extends State<_PollSheet> {
  late final _q = TextEditingController(text: widget.question);
  late final _o = [for (final o in widget.options) TextEditingController(text: o)];
  int? _days = 3;

  @override
  void dispose() {
    for (final c in [_q, ..._o]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = [for (final c in _o) if (c.text.trim().isNotEmpty) c.text.trim()];
    final ready = _q.text.trim().length >= 3 && options.length >= 2 && options.toSet().length == options.length;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
        Text(words.hostPagesNewPoll, style: AppTheme.display(24)),
        TextField(controller: _q, maxLength: 200, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.hostPagesQuestion)),
        for (final (i, c) in _o.indexed) TextField(controller: c, maxLength: 80, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: words.hostPagesAnswer(i + 1), counterText: '')),
        if (_o.length < 6) TextButton.icon(onPressed: () => setState(() => _o.add(TextEditingController())), icon: const Icon(Icons.add_rounded), label: Text(words.hostPagesAnotherAnswer)),
        Text(words.hostPagesCloses),
        Wrap(spacing: BsSpace.sm, children: [
          for (final (label, days) in [(words.hostPagesIn1Day, 1), (words.hostPagesIn3Days, 3), (words.hostPagesInAWeek, 7), (words.hostPagesWhenICloseIt, null)]) ChoiceChip(label: Text(label), selected: _days == days, onSelected: (_) => setState(() => _days = days)),
        ]),
        FilledButton(onPressed: !ready ? null : () => Navigator.pop(context, (question: _q.text.trim(), options: options, closes: _days == null ? null : DateTime.now().add(Duration(days: _days!)))), child: Text(words.hostPagesOpenThePoll)),
      ]),
    );
  }
}

/// The feed as the organizer sees it: pin what matters, read the comments.
class HostPostsScreen extends ConsumerWidget {
  const HostPostsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.hostPagesPosts)),
        body: AsyncView(
          value: ref.watch(eventFeedProvider(eventId)),
          onRetry: () => ref.invalidate(eventFeedProvider(eventId)),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(icon: Icons.dynamic_feed_outlined, title: words.hostPagesNoPostsYet, message: words.hostPagesPostFirstOnTheEventPage, actionLabel: words.hostPagesOpenTheEventPage, onAction: () => context.push('/e/$eventId')),
          builder: (list) => ListView(padding: const EdgeInsets.symmetric(vertical: BsSpace.lg), children: [
            ContentWidth(
              child: RowGroup(children: [
                for (final p in list)
                  ListTile(
                    title: Text(p['body'] as String, maxLines: 4, overflow: TextOverflow.ellipsis),
                    subtitle: Text([p['author_name'], words.hostPagesLikes(_int(p['likes']), formatCount(_int(p['likes']))), words.hostPagesComments(_int(p['comments']), formatCount(_int(p['comments'])))].join(' · ')),
                    onTap: () => showCommentsSheet(context, postId: p['id'] as String, eventId: eventId),
                    trailing: IconButton(
                      isSelected: p['pinned'] == true,
                      tooltip: p['pinned'] == true ? words.hostPagesUnpin : words.hostPagesPinToTheTop,
                      icon: const Icon(Icons.push_pin_outlined),
                      selectedIcon: const Icon(Icons.push_pin_rounded),
                      onPressed: () async {
                        if (await runWithFeedback(context, () => ref.read(communityProvider).pin(p['id'] as String, p['pinned'] != true))) ref.invalidate(eventFeedProvider(eventId));
                      },
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      );
}

final _hostReviewsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) async => await ref.watch(communityProvider).reviews(id) ?? const []);

/// Every review with one public reply each, lowest rating first among those without a reply.
class HostReviewsScreen extends ConsumerWidget {
  const HostReviewsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.hostPagesReviewsAndReplies)),
        body: AsyncView(
          value: ref.watch(_hostReviewsProvider(eventId)),
          onRetry: () => ref.invalidate(_hostReviewsProvider(eventId)),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(icon: Icons.star_outline_rounded, title: words.hostPagesNoReviewsYet, message: words.hostPagesPeopleCanWriteOneOnceThe),
          builder: (l) {
            final list = [...l]..sort((a, b) => a['reply'] == null && b['reply'] == null ? _int(a['rating']) - _int(b['rating']) : (a['reply'] == null ? -1 : 0) - (b['reply'] == null ? -1 : 0));
            return ListView(padding: const EdgeInsets.symmetric(vertical: BsSpace.lg), children: [
              ContentWidth(
                child: RowGroup(children: [
                  for (final r in list)
                    ListTile(
                      title: Text(words.hostPagesOutOf5(r['name'], _int(r['rating']))),
                      subtitle: Text([(r['body'] as String?) ?? words.hostPagesNoWordsJustStars, if (r['reply'] != null) words.hostPagesYourReply2(r['reply'])].join('\n')),
                      trailing: Icon(r['reply'] == null ? Icons.reply_rounded : Icons.edit_outlined, size: 20),
                      onTap: () => _reply(context, ref, r),
                    ),
                ]),
              ),
            ]);
          },
        ),
      );

  Future<void> _reply(BuildContext context, WidgetRef ref, Map<String, dynamic> r) async {
    var start = r['reply'] as String?;
    if (start == null) {
      start = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (c) => ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.xl), children: [
          Text(words.hostPagesStartFrom, style: AppTheme.display(24)),
          ListTile(title: Text(words.hostPagesAnEmptyPage), onTap: () => Navigator.pop(c, '')),
          for (final t in BsContent.replyTemplates) ListTile(title: Text(t.name), subtitle: Text(t.body, maxLines: 2, overflow: TextOverflow.ellipsis), onTap: () => Navigator.pop(c, t.body.replaceAll('[name]', r['name'] as String))),
        ]),
      );
      if (start == null || !context.mounted) return;
    }
    final text = await showNoteSheet(context, initial: start, hint: words.hostPagesThankYouForComing, title: words.hostPagesYourReply, about: words.hostPagesEveryoneWhoReadsTheReviewSees, action: words.hostPagesPublishReply, canDelete: false);
    if (text == null || text.isEmpty || !context.mounted) return;
    if (hasBlanks(text)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words.hostPagesFillInThePartsInBrackets)));
      return;
    }
    if (await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).replyToReview(r['id'] as String, ref.read(currentUserIdProvider)!, text), done: words.hostPagesReplyPublished)) ref.invalidate(_hostReviewsProvider(eventId));
  }
}

/// A poster with a code that opens the event page. Made to be shown on a screen or screenshotted.
class PosterScreen extends ConsumerWidget {
  const PosterScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.hostPagesPoster), actions: [
          IconButton(tooltip: words.hostPagesCopyTheLink, icon: const Icon(Icons.link_rounded), onPressed: () => copyText(context, BigshorLinks.event(eventId), words.hostPagesLinkCopied)),
        ]),
        body: AsyncView(
          value: ref.watch(hostedEventProvider(eventId)),
          onRetry: () => ref.invalidate(hostedEventProvider(eventId)),
          builder: (row) {
            final e = EventSummary.fromRow(row);
            return ListView(padding: const EdgeInsets.all(BsSpace.lg), children: [
              ContentWidth(
                maxWidth: 420,
                child: Column(spacing: BsSpace.lg, children: [
                  if (e.status != 'published') NoticeBox(icon: Icons.info_outline_rounded, text: words.hostPagesTheCodeWorksOnceTheEvent),
                  // White in dark mode too, so any phone can read the code.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(BsSpace.xl),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(BsRadius.sheet), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)),
                    child: Column(spacing: BsSpace.md, children: [
                      Text(e.title, textAlign: TextAlign.center, style: AppTheme.display(BsFontSize.headline, color: Colors.black)),
                      Text([formatEventDate(e.startsAt), if (e.placeLine.isNotEmpty) e.placeLine].join('\n'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black)),
                      Semantics(image: true, label: words.hostPagesCodeThatOpensTheEventPage, child: QrImageView(data: BigshorLinks.event(eventId), size: 220, backgroundColor: Colors.white)),
                      Text(words.hostPagesScanToBookOnBIGSHOR, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  Text(words.hostPagesTakeAScreenshotToPrintIt, textAlign: TextAlign.center),
                ]),
              ),
            ]);
          },
        ),
      );
}
