import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/note_sheet.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import '../events/community_repository.dart' hide Row;
import 'package:bigshor_shared_models/event_models.dart';
import '../events/event_repository.dart';
import '../profile/announce_sheet.dart';
import 'host_math.dart';
import 'host_screen.dart';
import 'host_tools_screens.dart';
import 'host_event_pages.dart';
import 'organizer_repository.dart';
import 'package:bigshor_localization/words.dart';

final _agendaProvider = FutureProvider.autoDispose.family<({List<Map<String, dynamic>> sessions, List<Map<String, dynamic>> speakers}), String>((ref, id) async {
  final repo = ref.watch(eventRepositoryProvider);
  final (sessions, speakers) = await (repo.sessions(id), repo.speakers(id)).wait;
  return (sessions: sessions, speakers: speakers);
});

/// Everything about one event for the people running it.
class HostEventScreen extends ConsumerWidget {
  const HostEventScreen({super.key, required this.eventId});
  final String eventId;

  void _reload(WidgetRef ref) {
    ref.invalidate(hostedEventProvider(eventId));
    ref.invalidate(hostedEventsProvider);
    ref.invalidate(eventProvider(eventId));
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    String? status;
    final ok = await runWithFeedback(context, () async => status = await ref.read(organizerRepositoryProvider).submit(eventId));
    if (!ok) return;
    _reload(ref);
    messenger.showSnackBar(SnackBar(content: Text(status == 'published' ? words.hostEventYourEventIsLive : words.hostEventSentForReviewYoureTold)));
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, EventSummary e) async {
    final reason = await showModalBottomSheet<String>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _CancelSheet(title: e.title));
    if (reason == null || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).cancel(eventId, reason), done: words.hostEventEventCancelledTicketHoldersAre)) _reload(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref.watch(hostedEventProvider(eventId));
    final org = ref.watch(myOrganizersProvider).value?.where((o) => o.id == row.value?['organizer_id']).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(words.hostEventManageEvent)),
      body: AsyncView(
        value: row,
        onRetry: () => ref.invalidate(hostedEventProvider(eventId)),
        builder: (r) {
          final e = EventSummary.fromRow(r);
          final tiers = ((r['ticket_tiers'] as List?) ?? const []).cast<Map<String, dynamic>>().toList()..sort((a, b) => ((a['sort'] as int?) ?? 0).compareTo((b['sort'] as int?) ?? 0));
          final sales = salesOf(tiers);
          final draft = e.status == 'draft';
          final open = !e.isPast && !e.isCancelled;
          final edits = org == null || org.role != 'scanner';
          final missing = missingBeforeReview(e, verified: org?.verified ?? false);
          final tips = listingTips(e);
          final done = ref.watch(checklistDoneProvider).where((d) => d.startsWith('$eventId:')).length;
          return ListView(
            padding: const EdgeInsets.only(bottom: BsSpace.xxl),
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(BsSpace.lg),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: BsSpace.sm, children: [
                        HostStatusPill(status: e.status, endsAt: e.endsAt),
                        Text(e.title, style: AppTheme.display(BsFontSize.headline)),
                        Text([formatEventDate(e.startsAt), if (e.placeLine.isNotEmpty) e.placeLine].join(' · ')),
                        if (e.status == 'in_review') NoticeBox(icon: Icons.hourglass_top_rounded, text: words.hostEventOurTeamIsLookingAt),
                        if (e.isCancelled) NoticeBox(icon: Icons.event_busy_rounded, text: words.hostEventCancelled(e.cancelledReason ?? '').trim()),
                      ]),
                    ),
                    if (draft && edits)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(BsSpace.lg),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
                              Text(missing.isEmpty ? words.hostEventReadyToSendForReview : words.hostEventBeforeYouCanPublish, style: Theme.of(context).textTheme.titleMedium),
                              for (final m in missing) Row(children: [const Icon(Icons.radio_button_unchecked_rounded, size: 18), const SizedBox(width: BsSpace.sm), Expanded(child: Text(m))]),
                              FilledButton(onPressed: missing.isEmpty ? () => _submit(context, ref) : null, child: Text(words.hostEventSendForReview)),
                            ]),
                          ),
                        ),
                      ),
                    if (sales.capacity > 0) _Sales(sales: sales, live: e.status == 'published'),
                    if (open && edits && tips.isNotEmpty) ...[
                      SectionTitle(words.hostEventMakeItBetter, count: tips.length, padding: hostTitlePad),
                      RowGroup(children: [for (final t in tips) ListTile(leading: const Icon(Icons.lightbulb_outline_rounded), title: Text(t), onTap: () => context.push('/host/edit/$eventId'))]),
                    ],
                    SectionTitle(words.hostEventManage, padding: hostTitlePad),
                    RowGroup(children: [
                      if (open && edits) ListTile(leading: const Icon(Icons.edit_outlined), title: Text(words.hostEventEditDetails), onTap: () => context.push('/host/edit/$eventId')),
                      if (!draft) ListTile(leading: const Icon(Icons.visibility_outlined), title: Text(words.hostEventSeeTheEventPage), onTap: () => context.push('/e/$eventId')),
                      if (e.status == 'published') ListTile(leading: const Icon(Icons.ios_share_rounded), title: Text(words.hostEventShare), onTap: () => shareEvent(context, e)),
                      if (e.status == 'published' && open) ListTile(leading: const Icon(Icons.qr_code_scanner_rounded), title: Text(words.hostEventScanTickets), onTap: () => context.push('/scan/$eventId')),
                      if (e.status == 'published' && edits)
                        ListTile(leading: const Icon(Icons.campaign_outlined), title: Text(words.hostEventMessageTicketHolders), onTap: () => showAnnounceSheet(context, {'id': e.id, 'title': e.title})),
                      ListTile(
                        leading: const Icon(Icons.checklist_rounded),
                        title: Text(words.hostEventPlanningChecklist),
                        subtitle: Text(words.hostEventOfDone(done, BsContent.checklist.length)),
                        onTap: () => context.push('/host/checklist?event=$eventId'),
                      ),
                      if (edits) ListTile(leading: const Icon(Icons.copy_all_rounded), title: Text(words.hostEventMakeACopy), subtitle: Text(words.hostEventKeepsTheWordsAndSettings), onTap: () => context.push('/host/new?copy=$eventId')),
                    ]),
                    if (edits) ...[
                      SectionTitle(words.hostEventGuestsAndNumbers, padding: hostTitlePad),
                      RowGroup(children: [
                        for (final (icon, title, path) in [
                          if (!draft) (Icons.insights_rounded, words.hostEventSalesAndVisits, 'stats'),
                          if (!draft) (Icons.group_outlined, words.hostEventGuestList, 'guests'),
                          (Icons.info_outline_rounded, words.hostEventGoodToKnow, 'details'),
                          (Icons.quiz_outlined, words.hostEventCommonQuestions, 'faqs'),
                          if (!draft) (Icons.poll_outlined, words.hostEventPolls, 'polls'),
                          if (!draft) (Icons.dynamic_feed_outlined, words.hostEventPosts, 'posts'),
                          if (e.isPast) (Icons.reviews_outlined, words.hostEventReviewsAndReplies, 'reviews'),
                          (Icons.qr_code_2_rounded, words.hostEventPoster, 'poster'),
                          (Icons.health_and_safety_outlined, words.hostEventSafetyAccessAndWelcome, 'checks'),
                        ])
                          ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/host/event/$eventId/$path')),
                        ListTile(leading: const Icon(Icons.event_repeat_rounded), title: Text(words.hostEventCopyToANewDate), subtitle: Text(words.hostEventTicketsAndAgendaComeAlong), onTap: () => copyToNewDate(context, ref, e)),
                      ]),
                    ],
                    SectionTitle(words.hostEventTickets, padding: hostTitlePad, count: tiers.isEmpty ? null : tiers.length),
                    RowGroup(children: [
                      for (final t in tiers)
                        ListTile(
                          title: Text(t['name'] as String),
                          subtitle: Text(words.hostEventOfBooked(formatPaise(t['price_paise'] as int), t['sold'], t['quantity'])),
                          trailing: open && edits ? const Icon(Icons.edit_outlined, size: 20) : null,
                          onTap: open && edits ? () => _tier(context, ref, t, tiers.length) : null,
                        ),
                      if (open && edits) ListTile(leading: const Icon(Icons.add_rounded), title: Text(words.hostEventAddATicketType), onTap: () => _tier(context, ref, null, tiers.length)),
                    ]),
                    if (edits) _Questions(eventId: eventId),
                    if (edits) _Promos(eventId: eventId, open: open),
                    if (edits) _Programme(event: e, open: open),
                    if (open && edits && !draft)
                      Padding(
                        padding: const EdgeInsets.all(BsSpace.lg),
                        child: TextButton(
                          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                          onPressed: () => _cancel(context, ref, e),
                          child: Text(words.hostEventCancelThisEvent),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _tier(BuildContext context, WidgetRef ref, Map<String, dynamic>? tier, int sort) async {
    final values = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _TierSheet(tier: tier));
    if (values == null || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).saveTier(eventId, tier == null ? {...values, 'sort': sort} : values, id: tier?['id'] as String?), done: words.hostEventTicketSaved)) _reload(ref);
  }
}

class _Sales extends StatelessWidget {
  const _Sales({required this.sales, required this.live});
  final ({int sold, int capacity, int soldPaise}) sales;
  final bool live;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
          Text(words.hostEventOfBooked2(formatCount(sales.sold), formatCount(sales.capacity)), style: AppTheme.display(24)),
          LinearProgressIndicator(value: sales.sold / sales.capacity, minHeight: 10, borderRadius: BorderRadius.circular(5), semanticsLabel: words.hostEventTicketsBooked),
          Text(sales.soldPaise == 0 ? (live ? words.hostEventShareThePageToGet : words.hostEventBookingOpensWhenTheEvent) : words.hostEventInTicketPricesBeforePromo(formatPaise(sales.soldPaise))),
        ]),
      );
}

class _TierSheet extends StatefulWidget {
  const _TierSheet({this.tier});
  final Map<String, dynamic>? tier;

  @override
  State<_TierSheet> createState() => _TierSheetState();
}

class _TierSheetState extends State<_TierSheet> {
  late final _name = TextEditingController(text: (widget.tier?['name'] as String?) ?? '');
  late final _description = TextEditingController(text: widget.tier?['description'] as String?);
  late final _price = TextEditingController(text: widget.tier == null ? '' : _rupees(widget.tier!['price_paise'] as int));
  late final _quantity = TextEditingController(text: '${widget.tier?['quantity'] ?? ''}');
  late final _max = TextEditingController(text: '${widget.tier?['max_per_order'] ?? 6}');
  late DateTime? _salesEnd = DateTime.tryParse((widget.tier?['sales_end'] as String?) ?? '')?.toLocal();

  int get _sold => (widget.tier?['sold'] as int?) ?? 0;

  static String _rupees(int paise) => paise % 100 == 0 ? '${paise ~/ 100}' : (paise / 100).toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [_name, _description, _price, _quantity, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _problem {
    final quantity = int.tryParse(_quantity.text), max = int.tryParse(_max.text);
    if (_name.text.trim().isEmpty) return words.hostEventGiveItAName;
    if (_price.text.trim().isNotEmpty && parseRupees(_price.text) == null) return words.hostEventEnterThePriceInRupees;
    if (quantity == null || quantity < 1) return words.hostEventSayHowManyThereAre;
    if (quantity < _sold) return words.hostEventAreAlreadyBookedSoIt(_sold);
    if (max == null || max < 1 || max > 50) return words.hostEventOneOrderCanHave1;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: ListenableBuilder(
        listenable: Listenable.merge([_name, _price, _quantity, _max]),
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.md,
          children: [
            Text(widget.tier == null ? words.hostEventNewTicketType : words.hostEventEditTicketType, style: AppTheme.display(24)),
            if (widget.tier == null)
              Wrap(spacing: BsSpace.sm, children: [for (final n in [words.hostEventGeneral, words.hostEventEarlyBird, words.hostEventVip, words.hostEventStudent, words.hostEventFreeEntry]) ActionChip(label: Text(n), onPressed: () => _name.text = n)]),
            TextField(controller: _name, maxLength: 60, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventName, counterText: '')),
            TextField(controller: _description, maxLength: 200, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventWhatItIncludesOptional, counterText: '')),
            TextField(
              controller: _price,
              enabled: _sold == 0,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: words.hostEventPrice, prefixText: '₹ ', helperText: _sold == 0 ? words.hostEventLeaveEmptyForAFree : words.hostEventThePriceCantChangeOnce),
            ),
            Row(spacing: BsSpace.md, children: [
              Expanded(child: TextField(controller: _quantity, keyboardType: TextInputType.number, inputFormatters: digits, decoration: InputDecoration(labelText: words.hostEventHowMany))),
              Expanded(child: TextField(controller: _max, keyboardType: TextInputType.number, inputFormatters: digits, decoration: InputDecoration(labelText: words.hostEventMostPerOrder))),
            ]),
            Row(children: [
              Expanded(child: Text(_salesEnd == null ? words.hostEventOnSaleUntilTheEvent : words.hostEventOnSaleUntil(formatEventDate(_salesEnd!)))),
              TextButton(
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(context: context, firstDate: now, lastDate: DateTime(now.year + 3), initialDate: _salesEnd != null && _salesEnd!.isAfter(now) ? _salesEnd : now, helpText: words.hostEventLastDayOnSale);
                  if (d != null && mounted) setState(() => _salesEnd = DateTime(d.year, d.month, d.day, 23, 59));
                },
                child: Text(words.hostEventChange),
              ),
              if (_salesEnd != null) IconButton(tooltip: words.hostEventRemoveTheEndDate, onPressed: () => setState(() => _salesEnd = null), icon: const Icon(Icons.close_rounded)),
            ]),
            if (_problem != null && _quantity.text.isNotEmpty) Text(_problem!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            FilledButton(
              onPressed: _problem != null
                  ? null
                  : () => Navigator.pop(context, <String, dynamic>{
                        'name': _name.text.trim(),
                        'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
                        if (_sold == 0) 'price_paise': _price.text.trim().isEmpty ? 0 : parseRupees(_price.text),
                        'quantity': int.parse(_quantity.text),
                        'max_per_order': int.parse(_max.text),
                        'sales_end': _salesEnd?.toUtc().toIso8601String(),
                      }),
              child: Text(words.hostEventSave),
            ),
          ],
        ),
      ),
    );
  }
}

/// "20% off", "₹100 off", how often it was used, and whether it still works.
String promoSummary(Map<String, dynamic> p, {DateTime? now}) {
  final until = DateTime.tryParse((p['valid_until'] as String?) ?? '');
  final over = until != null && !until.isAfter(now ?? DateTime.now());
  final max = p['max_uses'] as int?, used = (p['used'] as int?) ?? 0;
  return [
    p['kind'] == 'percent' ? words.hostEventPercentDiscount(p['value']) : words.hostEventOff(formatPaise(p['value'] as int)),
    max == null ? words.hostEventUsedTimes(used, formatCount(used)) : words.hostEventUsedOf(used, max),
    if (over) 'ended' else if (max != null && used >= max) words.hostEventAllUsed else if (until != null) words.hostEventUntil(formatDay(until)),
  ].join(' · ');
}

/// Questions guests asked, unanswered first. Left out while there are none, or the server doesn't have them.
class _Questions extends ConsumerWidget {
  const _Questions({required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = [...ref.watch(eventQuestionsProvider(eventId)).value ?? const <Map<String, dynamic>>[]];
    if (list.isEmpty) return const SizedBox.shrink();
    final waiting = [for (final q in list) if (q['answer'] == null) q];
    final repo = ref.read(communityProvider);
    Future<void> run(Future<void> Function() action, String done) async {
      if (await runWithFeedback(context, action, done: done)) ref.invalidate(eventQuestionsProvider(eventId));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(words.hostEventQuestionsFromGuests, count: waiting.isEmpty ? null : waiting.length, padding: hostTitlePad),
      RowGroup(children: [
        for (final q in [...waiting, for (final q in list) if (q['answer'] != null) q])
          ListTile(
            title: Text(q['body'] as String),
            subtitle: Text(q['answer'] == null ? words.hostEventFromTapToAnswer(q['asked_by']) : words.hostEventAnswered(q['answer'])),
            trailing: IconButton(
              tooltip: words.hostEventHideThisQuestion,
              icon: const Icon(Icons.visibility_off_outlined),
              onPressed: () async {
                final sure = await confirm(context, icon: Icons.visibility_off_outlined, title: words.hostEventHideThisQuestion2, message: words.hostEventNobodyWillSeeItOn, action: words.hostEventHide, cancel: words.hostEventKeepIt);
                if (sure && context.mounted) await run(() => repo.hideQuestion(q['id'] as String), words.hostEventQuestionHidden);
              },
            ),
            onTap: () async {
              final text = await showNoteSheet(
                context,
                initial: (q['answer'] as String?) ?? '',
                hint: words.hostEventYesThereIsParkingBehind,
                title: words.hostEventYourAnswer,
                about: words.hostEventEveryoneLookingAtTheEvent,
                action: words.hostEventSendAnswer,
                canDelete: false,
              );
              if (text == null || text.isEmpty || !context.mounted) return;
              await run(() => repo.answer(q['id'] as String, text), words.hostEventAnswerSent);
            },
          ),
      ]),
    ]);
  }
}

class _Promos extends ConsumerWidget {
  const _Promos({required this.eventId, required this.open});
  final String eventId;
  final bool open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codes = ref.watch(promoCodesProvider(eventId)).value ?? const [];
    final repo = ref.read(organizerRepositoryProvider);
    if (codes.isEmpty && !open) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(words.hostEventPromoCodes, padding: hostTitlePad),
      RowGroup(children: [
        for (final p in codes)
          ListTile(
            title: Text(p['code'] as String),
            subtitle: Text(promoSummary(p)),
            onTap: () => copyText(context, p['code'] as String, words.hostEventCodeCopied),
            trailing: open && !promoSummary(p).endsWith('ended')
                ? TextButton(
                    onPressed: () async {
                      if (await runWithFeedback(context, () => repo.endPromo(p['id'] as String), done: words.hostEventCodeStopped)) ref.invalidate(promoCodesProvider(eventId));
                    },
                    child: Text(words.hostEventStop),
                  )
                : null,
          ),
        if (open)
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: Text(words.hostEventAddAPromoCode),
            onTap: () async {
              final values = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _PromoSheet());
              if (values == null || !context.mounted) return;
              if (await runWithFeedback(context, () => repo.addPromo(eventId, values), done: words.hostEventCodeAdded)) ref.invalidate(promoCodesProvider(eventId));
            },
          ),
      ]),
    ]);
  }
}

class _PromoSheet extends StatefulWidget {
  const _PromoSheet();

  @override
  State<_PromoSheet> createState() => _PromoSheetState();
}

class _PromoSheetState extends State<_PromoSheet> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _uses = TextEditingController();
  bool _percent = true;

  @override
  void dispose() {
    for (final c in [_code, _value, _uses]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: ListenableBuilder(
          listenable: Listenable.merge([_code, _value]),
          builder: (_, _) {
            final value = _percent ? int.tryParse(_value.text) : parseRupees(_value.text);
            final ready = _code.text.trim().length >= 3 && value != null && value > 0 && (!_percent || value <= 100);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BsSpace.md,
              children: [
                Text(words.hostEventNewPromoCode, style: AppTheme.display(24)),
                TextField(
                  controller: _code,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')), LengthLimitingTextInputFormatter(20)],
                  decoration: InputDecoration(labelText: words.hostEventCode, hintText: 'FRIENDS20', helperText: words.hostEventLettersAndNumbersCapitalsDont),
                ),
                SegmentedButton<bool>(
                  segments: [ButtonSegment(value: true, label: Text(words.hostEventPercentOff)), ButtonSegment(value: false, label: Text(words.hostEventRupeesOff))],
                  selected: {_percent},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _percent = s.first),
                ),
                TextField(controller: _value, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: words.hostEventHowMuchOff, prefixText: _percent ? null : '₹ ', suffixText: _percent ? '%' : null)),
                TextField(controller: _uses, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: words.hostEventHowManyOrdersCanUse)),
                FilledButton(
                  onPressed: ready
                      ? () => Navigator.pop(context, <String, dynamic>{
                            'code': _code.text.trim().toUpperCase(),
                            'kind': _percent ? 'percent' : 'flat',
                            'value': value,
                            'max_uses': switch (int.tryParse(_uses.text)) { null || 0 => null, final n => n },
                          })
                      : null,
                  child: Text(words.hostEventAddCode),
                ),
              ],
            );
          },
        ),
      );
}

/// Speakers and the agenda, added and removed one at a time.
class _Programme extends ConsumerWidget {
  const _Programme({required this.event, required this.open});
  final EventSummary event;
  final bool open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_agendaProvider(event.id)).value;
    if (data == null || (!open && data.sessions.isEmpty && data.speakers.isEmpty)) return const SizedBox.shrink();
    final repo = ref.read(organizerRepositoryProvider);
    Future<void> run(Future<void> Function() action) async {
      if (await runWithFeedback(context, action)) ref.invalidate(_agendaProvider(event.id));
    }

    Widget? remove(String what, Future<void> Function() action) => open ? IconButton(tooltip: words.hostEventRemove(what), icon: const Icon(Icons.delete_outline_rounded), onPressed: () => run(action)) : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(words.hostEventSpeakersAndAgenda, padding: hostTitlePad),
      RowGroup(children: [
        for (final s in data.speakers)
          ListTile(leading: const Icon(Icons.record_voice_over_outlined), title: Text(s['name'] as String), subtitle: s['title'] == null ? null : Text(s['title'] as String), trailing: remove(s['name'] as String, () => repo.removeSpeaker(s['id'] as String))),
        for (final s in data.sessions)
          ListTile(leading: const Icon(Icons.schedule_rounded), title: Text(s['title'] as String), subtitle: Text(formatEventDate(DateTime.parse(s['starts_at'] as String))), trailing: remove(s['title'] as String, () => repo.removeSession(s['id'] as String))),
        if (open) ...[
          ListTile(
            leading: const Icon(Icons.person_add_alt_rounded),
            title: Text(words.hostEventAddASpeakerOrArtist),
            onTap: () async {
              final v = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _SpeakerSheet());
              if (v != null && context.mounted) await run(() => repo.addSpeaker(event.id, v));
            },
          ),
          ListTile(
            leading: const Icon(Icons.more_time_rounded),
            title: Text(words.hostEventAddToTheAgenda),
            onTap: () async {
              final v = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _SessionSheet(event: event, last: data.sessions.lastOrNull));
              if (v != null && context.mounted) await run(() => repo.addSession(event.id, v));
            },
          ),
        ],
      ]),
    ]);
  }
}

class _SpeakerSheet extends StatefulWidget {
  const _SpeakerSheet();

  @override
  State<_SpeakerSheet> createState() => _SpeakerSheetState();
}

class _SpeakerSheetState extends State<_SpeakerSheet> {
  final _name = TextEditingController();
  final _title = TextEditingController();
  final _bio = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _title, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.hostEventAddASpeakerOrArtist, style: AppTheme.display(24)),
          TextField(controller: _name, autofocus: true, maxLength: 80, onChanged: (_) => setState(() {}), textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: words.hostEventName, counterText: '')),
          TextField(controller: _title, maxLength: 100, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventWhatTheyDoOptional, counterText: '')),
          TextField(controller: _bio, maxLength: 600, minLines: 2, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventAboutThemOptional)),
          FilledButton(
            onPressed: _name.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, <String, dynamic>{'name': _name.text.trim(), if (_title.text.trim().isNotEmpty) 'title': _title.text.trim(), if (_bio.text.trim().isNotEmpty) 'bio': _bio.text.trim()}),
            child: Text(words.hostEventAdd),
          ),
        ]),
      );
}

class _SessionSheet extends StatefulWidget {
  const _SessionSheet({required this.event, this.last});
  final EventSummary event;
  final Map<String, dynamic>? last;

  @override
  State<_SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends State<_SessionSheet> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  // Starts where the last one ended.
  late DateTime _start = (DateTime.tryParse((widget.last?['ends_at'] as String?) ?? '') ?? widget.event.startsAt).toLocal();
  int _minutes = 45;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final e = widget.event;
    final first = DateUtils.dateOnly(e.startsAt.toLocal()), last = DateUtils.dateOnly(e.endsAt.toLocal());
    var day = DateUtils.dateOnly(_start);
    if (last.isAfter(first)) {
      final d = await showDatePicker(context: context, firstDate: first, lastDate: last, initialDate: day.isBefore(first) || day.isAfter(last) ? first : day);
      if (d == null || !mounted) return;
      day = d;
    }
    if (!mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start));
    if (t != null) setState(() => _start = DateTime(day.year, day.month, day.day, t.hour, t.minute));
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.hostEventAddToTheAgenda, style: AppTheme.display(24)),
          TextField(controller: _title, autofocus: true, maxLength: 120, onChanged: (_) => setState(() {}), textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventWhatHappens, counterText: '')),
          OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.schedule_rounded), label: Text(formatEventDate(_start))),
          Wrap(spacing: BsSpace.sm, children: [for (final m in const [15, 30, 45, 60, 90, 120]) ChoiceChip(label: Text(words.hostEventMin(m)), selected: _minutes == m, onSelected: (_) => setState(() => _minutes = m))]),
          TextField(controller: _place, maxLength: 80, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventWhereInTheVenueOptional, counterText: '')),
          FilledButton(
            onPressed: _title.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, <String, dynamic>{
                      'title': _title.text.trim(),
                      'starts_at': _start.toUtc().toIso8601String(),
                      'ends_at': _start.add(Duration(minutes: _minutes)).toUtc().toIso8601String(),
                      if (_place.text.trim().isNotEmpty) 'location': _place.text.trim(),
                    }),
            child: Text(words.hostEventAdd),
          ),
        ]),
      );
}

/// Cancelling an event can't be undone, so it asks for a reason and for the word itself.
class _CancelSheet extends StatefulWidget {
  const _CancelSheet({required this.title});
  final String title;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  final _reason = TextEditingController();
  bool _sure = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.hostEventCancel(widget.title), style: AppTheme.display(24)),
          Text(words.hostEventEveryTicketStopsWorkingAnd),
          TextField(controller: _reason, maxLength: 300, minLines: 2, maxLines: 4, onChanged: (_) => setState(() {}), textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.hostEventReason, helperText: words.hostEventTicketHoldersSeeThis)),
          CheckboxListTile(value: _sure, onChanged: (v) => setState(() => _sure = v ?? false), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero, title: Text(words.hostEventIUnderstandThisCantBe)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
            onPressed: _sure && _reason.text.trim().length > 2 ? () => Navigator.pop(context, _reason.text.trim()) : null,
            child: Text(words.hostEventCancelTheEvent),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(words.hostEventKeepIt)),
        ]),
      );
}

/// The checklist with this event's name and dates.
class EventChecklistScreen extends ConsumerWidget {
  const EventChecklistScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref.watch(hostedEventProvider(eventId)).value;
    return ChecklistScreen(eventId: eventId, title: row?['title'] as String?, startsAt: DateTime.tryParse((row?['starts_at'] as String?) ?? '')?.toLocal());
  }
}
