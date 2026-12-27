part of 'event_screen.dart';

/// Small labels under the title: on now, how soon, how full, just added.
class _FactPills extends StatelessWidget {
  const _FactPills({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (event.isPast || event.isCancelled) return const SizedBox.shrink();
    final soon = countdown(event.startsAt);
    Widget pill(String label, {IconData? icon, bool urgent = false}) => StatusPill(
          label: label,
          icon: icon,
          background: urgent ? scheme.secondaryContainer : scheme.primaryContainer,
          foreground: urgent ? scheme.onSecondaryContainer : scheme.onPrimaryContainer,
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: BsSpace.sm),
      child: Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
        if (soon == null) pill(words.eventExtrasHappeningNow, icon: Icons.sensors_rounded, urgent: true) else pill(words.eventExtrasStarts(soon), icon: Icons.schedule_rounded),
        if (event.saleState == SaleState.onSale && event.ticketsLeft <= 20) pill(words.eventExtrasTicketsLeft(event.ticketsLeft, formatCount(event.ticketsLeft)), icon: Icons.local_fire_department_rounded, urgent: true),
        if (event.isNew) pill(words.eventExtrasNew),
        if (event.isFeatured) pill(words.eventExtrasPickedByBigshor, icon: Icons.auto_awesome_rounded),
      ]),
    );
  }
}

/// Opens the cover photo full screen, where it can be zoomed. Drawn artwork stays as it is.
class _TapToEnlarge extends ConsumerWidget {
  const _TapToEnlarge({required this.event, required this.child});
  final EventSummary event;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (event.coverUrl == null || ref.watch(dataSaverProvider)) return child;
    return Semantics(
      button: true,
      label: words.eventExtrasEnlargeTheCoverPhoto,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
            body: InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Image.network(
                  event.coverUrl!,
                  semanticLabel: words.eventExtrasCoverPhotoOf(event.title),
                  errorBuilder: (_, _, _) => Text(words.eventExtrasThisPhotoCouldntBeLoaded, style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
        )),
        child: child,
      ),
    );
  }
}

Future<void> _editNote(BuildContext context, WidgetRef ref, EventSummary e) async {
  final note = await showNoteSheet(context, initial: ref.read(eventNotesProvider)[e.id] ?? '', hint: words.eventExtrasMeetingAshaAtTheMetro);
  if (note != null) ref.read(eventNotesProvider.notifier).put(e.id, note);
}

class _MyNote extends ConsumerWidget {
  const _MyNote({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = ref.watch(eventNotesProvider)[event.id];
    if (note == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: BsSpace.lg),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.sticky_note_2_outlined),
          title: Text(words.eventExtrasYourNote),
          subtitle: Text(note),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () => _editNote(context, ref, event),
        ),
      ),
    );
  }
}

/// The agenda, with a switch to see only the sessions you starred once there are some.
class _Agenda extends ConsumerStatefulWidget {
  const _Agenda({required this.sessions, required this.speakers});
  final List<Map<String, dynamic>> sessions;
  final List<Map<String, dynamic>> speakers;

  @override
  ConsumerState<_Agenda> createState() => _AgendaState();
}

class _AgendaState extends ConsumerState<_Agenda> {
  bool _mine = false;

  @override
  Widget build(BuildContext context) {
    final starred = ref.watch(starredSessionsProvider);
    final mine = widget.sessions.where((s) => starred.contains(s['id'])).toList();
    final shown = _mine && mine.isNotEmpty ? mine : widget.sessions;
    DateTime at(Map<String, dynamic> s) => DateTime.parse(s['starts_at'] as String);
    final days = shown.isEmpty ? 0 : calendarDaysBetween(at(widget.sessions.first), at(widget.sessions.last));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mine.isNotEmpty)
          Wrap(spacing: BsSpace.sm, children: [
            ChoiceChip(label: Text(words.eventExtrasEverything), selected: !_mine, onSelected: (_) => setState(() => _mine = false)),
            ChoiceChip(label: Text(words.eventExtrasMyPlan(mine.length)), selected: _mine, onSelected: (_) => setState(() => _mine = true)),
          ]),
        for (final (i, s) in shown.indexed) ...[
          // Events over several days get a heading for each day.
          if (days > 0 && (i == 0 || calendarDaysBetween(at(shown[i - 1]), at(s)) != 0))
            Padding(padding: const EdgeInsets.only(top: BsSpace.md), child: Text(dayLabel(at(s)), style: Theme.of(context).textTheme.titleMedium)),
          _SessionRow(session: s, speakers: widget.speakers),
        ],
      ],
    );
  }
}

void _showSpeaker(BuildContext context, Map<String, dynamic> speaker) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, BsSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShapeAvatar(
                seed: speaker['id'] as String,
                initials: ShapeAvatar.initialsOf(speaker['name'] as String),
                photoUrl: speaker['photo_url'] as String?,
                size: 96,
              ),
            ),
            const SizedBox(height: BsSpace.md),
            Text(speaker['name'] as String, style: AppTheme.display(24)),
            if (speaker['title'] != null) Text(speaker['title'] as String),
            if (speaker['bio'] != null) ...[const SizedBox(height: BsSpace.lg), LinkedText(speaker['bio'] as String)],
          ],
        ),
      ),
    );

/// How many reviews gave each number of stars, from 5 down to 1.
List<int> ratingCounts(List<Map<String, dynamic>> reviews) => [for (var s = 5; s >= 1; s--) reviews.where((r) => r['rating'] == s).length];

class _RatingBars extends StatelessWidget {
  const _RatingBars({required this.counts});
  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.fold(0, (a, b) => a + b);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
      child: Column(children: [
        for (final (i, n) in counts.indexed)
          Semantics(
            label: words.eventExtrasStarsReviews(5 - i, n, formatCount(n)),
            excludeSemantics: true,
            child: Row(children: [
              SizedBox(width: 16, child: Text('${5 - i}')),
              const Icon(Icons.star_rounded, size: 14, color: Color(0xFFC77A00)),
              const SizedBox(width: BsSpace.sm),
              Expanded(child: LinearProgressIndicator(value: n / total, minHeight: 6, borderRadius: BorderRadius.circular(3), backgroundColor: scheme.outlineVariant)),
              SizedBox(width: 32, child: Text('$n', textAlign: TextAlign.end)),
            ]),
          ),
      ]),
    );
  }
}

/// Things the organizer filled in: languages, age, food, parking, getting there. Empty ones are left out.
class _Details extends ConsumerWidget {
  const _Details({required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(eventDetailsProvider(eventId)).value ?? const {};
    final faqs = ref.watch(eventFaqsProvider(eventId)).value ?? const [];
    final languages = (d['languages'] as List?)?.join(', ') ?? '';
    final rows = <(IconData, String, String?)>[
      (Icons.translate_rounded, words.eventExtrasLanguage, languages),
      (Icons.badge_outlined, words.eventExtrasAge, d['min_age'] == null ? null : words.eventExtrasAndOver(d['min_age'])),
      (Icons.meeting_room_outlined, words.eventExtrasDoors, d['doors_open_minutes'] == null ? null : words.eventExtrasMinBeforeTheStart(d['doors_open_minutes'])),
      (Icons.backpack_outlined, words.eventExtrasBring, d['what_to_bring'] as String?),
      (Icons.checkroom_rounded, words.eventExtrasWear, d['dress_code'] as String?),
      (Icons.restaurant_rounded, words.eventExtrasFoodAndDrink, d['food'] as String?),
      (Icons.local_parking_rounded, words.eventExtrasParking, d['parking'] as String?),
      (Icons.directions_transit_rounded, words.eventExtrasGettingThere, d['getting_there'] as String?),
      (Icons.accessible_rounded, words.eventExtrasAccessibility, d['accessibility'] as String?),
      (Icons.gavel_rounded, words.eventExtrasHouseRules, d['house_rules'] as String?),
    ].where((r) => (r.$3 ?? '').isNotEmpty).toList();
    if (rows.isEmpty && faqs.isEmpty) return const SizedBox.shrink();
    const heading = EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) ...[
          SectionTitle(words.eventExtrasGoodToKnow, padding: heading),
          for (final (icon, label, text) in rows) ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(label), subtitle: Text(text!)),
        ],
        if (faqs.isNotEmpty) ...[
          SectionTitle(words.eventExtrasCommonQuestions, padding: heading),
          for (final f in faqs)
            ExpansionTile(
              shape: const Border(),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: BsSpace.md),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: Text(f['question'] as String),
              children: [LinkedText(f['answer'] as String)],
            ),
        ],
      ],
    );
  }
}

/// Who runs it, their other events, and Follow where the server supports it.
class _HostCard extends ConsumerWidget {
  const _HostCard({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = event.organizerId, name = event.organizerName;
    if (id == null || name == null) return const SizedBox.shrink();
    final social = ref.watch(eventSocialProvider(event.id)).value ?? const {};
    final me = ref.watch(currentUserIdProvider);
    final following = social['following'] == true;
    final others = (ref.watch(upcomingEventsProvider).value ?? const <EventSummary>[]).where((e) => e.organizerId == id && e.id != event.id).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(words.eventExtrasHostedBy, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: social.isEmpty ? null : () => context.push('/o/$id'),
            leading: ShapeAvatar(seed: id, initials: ShapeAvatar.initialsOf(name)),
            title: Text(name),
            subtitle: Text([
              if (social['organizer_rating'] != null) words.eventExtrasOutOf5(social['organizer_rating']),
              if (((social['followers'] as num?) ?? 0) > 0) words.eventExtrasFollowers((social['followers'] as num).toInt(), formatCount((social['followers'] as num).toInt())),
              others.isEmpty ? words.eventExtrasNoOtherEventsRightNow : words.eventExtrasMoreEventsComingUp(others.length, formatCount(others.length)),
            ].join(' · ')),
            trailing: social['following'] == null || me == null
                ? null
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    onPressed: () async {
                      final ok = await runWithFeedback(context, () => ref.read(communityProvider).setFollowing(id, me, !following), done: following ? words.eventExtrasYouDontFollowAnyMore(name) : words.eventExtrasYouHearAboutNewEvents(name));
                      if (ok) ref.invalidate(eventSocialProvider(event.id));
                    },
                    child: Text(following ? words.eventExtrasFollowing : words.eventExtrasFollow),
                  ),
          ),
        ),
        for (final e in others.take(3)) EventRow(event: e, showSave: false),
      ],
    );
  }
}

/// Questions to the organizer. Left out while the server doesn't have them.
class _Questions extends ConsumerWidget {
  const _Questions({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(eventQuestionsProvider(event.id)).value ?? const [];
    final supported = ref.watch(eventSocialProvider(event.id)).value?.isNotEmpty ?? false;
    if (!supported || (event.isPast && list.isEmpty)) return const SizedBox.shrink();
    final repo = ref.read(communityProvider);
    void reload() => ref.invalidate(eventQuestionsProvider(event.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(words.eventExtrasQuestions, count: list.isEmpty ? null : list.length, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
        if (list.isEmpty) Text(words.eventExtrasNobodyHasAskedAnythingYet),
        for (final q in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(q['body'] as String),
            subtitle: Text(q['answer'] == null ? words.eventExtrasAskedByWaitingForAn(q['asked_by']) : words.eventExtrasAnswer(q['answer'])),
            trailing: q['is_mine'] == true
                ? null
                : TextButton.icon(
                    icon: Icon(q['voted'] == true ? Icons.thumb_up_rounded : Icons.thumb_up_outlined, size: 18),
                    label: Text('${q['votes'] ?? 0}', semanticsLabel: words.eventExtrasWantToKnowThisToo(q['votes'] ?? 0)),
                    onPressed: () async {
                      if (await runWithFeedback(context, () => repo.toggleQuestionVote(q['id'] as String))) reload();
                    },
                  ),
          ),
        if (!event.isPast)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.help_outline_rounded),
              label: Text(words.eventExtrasAskTheOrganizer),
              onPressed: () async {
                final text = await showModalBottomSheet<String>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _AskSheet());
                if (text == null || !context.mounted) return;
                if (await runWithFeedback(context, () => repo.ask(event.id, text), done: words.eventExtrasQuestionSentYoureToldWhen)) reload();
              },
            ),
          ),
      ],
    );
  }
}

class _AskSheet extends StatefulWidget {
  const _AskSheet();

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.md,
          children: [
            Text(words.eventExtrasAskTheOrganizer, style: AppTheme.display(24)),
            Text(words.eventExtrasEveryoneLookingAtThisEvent),
            TextField(controller: _text, autofocus: true, minLines: 2, maxLines: 5, maxLength: 500, onChanged: (_) => setState(() {}), textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: words.eventExtrasIsThereStepFreeEntry)),
            FilledButton(onPressed: _text.text.trim().length < 3 ? null : () => Navigator.pop(context, _text.text.trim()), child: Text(words.eventExtrasSendQuestion)),
          ],
        ),
      );
}

/// What to expect, how to get around and how to stay safe, from the guides that ship with the app.
class _BeforeYouGo extends StatelessWidget {
  const _BeforeYouGo({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context) {
    final kind = categoryGuide(slug: event.categorySlug, name: event.category);
    final city = event.isOnline ? null : cityGuide(event.city);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(words.eventExtrasBeforeYouGo, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
        if (kind != null) ...[
          _Line(icon: Icons.lightbulb_outline_rounded, text: kind.expect),
          if (!event.isOnline) _Line(icon: Icons.backpack_outlined, text: words.eventExtrasHandyToBring(kind.bring.join(', ').toLowerCase())),
          _Line(icon: Icons.waving_hand_outlined, text: words.eventExtrasFirstTime(kind.firstTime)),
        ],
        if (city != null) ...[
          _Line(icon: Icons.directions_transit_rounded, text: city.gettingAround),
          _Line(icon: Icons.umbrella_rounded, text: city.weather),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(onPressed: () => context.push('/safety'), icon: const Icon(Icons.health_and_safety_outlined, size: 18), label: Text(words.eventExtrasSafetyTips)),
        ),
      ],
    );
  }
}

/// Which set of openers fits: before, during or after the event.
String starterMoment(EventSummary e) => e.isPast ? 'after' : e.isLive ? 'during' : 'before';

/// Openers to tap when you don't know what to write. Tapping fills the box, so it can still be changed.
class StarterChips extends StatelessWidget {
  const StarterChips({super.key, required this.moment, required this.onPick, this.more = const []});
  final String moment;
  final ValueChanged<String> onPick;
  final List<String> more;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: BsSpace.sm, children: [
          for (final s in {...?BsContent.starters[moment], ...more}) ActionChip(label: Text(s), onPressed: () => onPick(s)),
        ]),
      );
}
