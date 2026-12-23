part of 'event_screen.dart';

final _sessionsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(eventRepositoryProvider).sessions(id));
final _speakersProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(eventRepositoryProvider).speakers(id));
final _reviewsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(eventRepositoryProvider).reviews(id));

class _AboutTab extends ConsumerWidget {
  const _AboutTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final e = event;
    final sessions = ref.watch(_sessionsProvider(e.id)).value ?? const [];
    final speakers = ref.watch(_speakersProvider(e.id)).value ?? const [];
    final going = ref.watch(myTicketsForEventProvider(e.id)).isNotEmpty;
    final maps = directionsLink(e);
    const heading = EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm);
    return ListView(
      padding: const EdgeInsets.all(BsSpace.lg),
      children: [
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (e.isCancelled) ...[
                NoticeBox(
                  urgent: true,
                  icon: Icons.event_busy_rounded,
                  text: 'This event was cancelled. ${(e.cancelledReason ?? '').isEmpty ? '' : '${e.cancelledReason} '}Everyone who booked gets a full refund automatically.',
                ),
                const SizedBox(height: BsSpace.lg),
              ],
              if (e.isOnline && going && !e.isCancelled && !e.isPast) ...[_JoinOnline(event: e), const SizedBox(height: BsSpace.lg)],
              _Line(icon: Icons.schedule_rounded, text: formatEventRange(e.startsAt, e.endsAt)),
              _Line(
                icon: e.isOnline ? Icons.videocam_outlined : Icons.place_outlined,
                text: e.isOnline ? 'Online event' : [?e.venueName, ?e.venueAddress, ?e.city].join(', '),
              ),
              if (e.category != null) _Line(icon: Icons.sell_outlined, text: e.category!),
              _Line(icon: Icons.timelapse_rounded, text: 'Lasts ${durationLabel(e.startsAt, e.endsAt)}'),
              if (DateTime.now().timeZoneOffset != const Duration(hours: 5, minutes: 30))
                const _Line(icon: Icons.public_rounded, text: 'Times are shown in your phone\'s time zone.'),
              const SizedBox(height: BsSpace.sm),
              if (!e.isCancelled && !e.isPast)
                Wrap(
                  spacing: BsSpace.sm,
                  children: [
                    ActionChip(avatar: const Icon(Icons.edit_calendar_outlined, size: 18), label: const Text('Add to calendar'), onPressed: () => showCalendarSheet(context, CalendarEntry.of(e), googleLink: calendarLink(e))),
                    if (maps != null) ActionChip(avatar: const Icon(Icons.directions_outlined, size: 18), label: const Text('Directions'), onPressed: () => openLink(context, maps)),
                    if (!e.isOnline && (e.venueAddress ?? '').isNotEmpty)
                      ActionChip(
                        avatar: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy address'),
                        onPressed: () => copyText(context, [?e.venueName, ?e.venueAddress, ?e.city].join(', '), 'Address copied.'),
                      ),
                  ],
                ),
              const SizedBox(height: BsSpace.md),
              if (e.summary != null) Text(e.summary!, style: theme.textTheme.bodyLarge),
              if (e.description != null) ...[const SizedBox(height: BsSpace.md), LinkedText(e.description!, foldAfter: 8)],
              _MyNote(event: e),
              _Details(eventId: e.id),
              if (sessions.isNotEmpty) ...[
                const SectionTitle('Agenda', padding: heading),
                _Agenda(sessions: sessions, speakers: speakers),
              ],
              if (speakers.isNotEmpty) ...[
                const SectionTitle('Speakers', padding: heading),
                for (final s in speakers) _SpeakerRow(speaker: s),
              ],
              if (e.tiers.any((t) => t.pricePaise > 0)) ...[
                const SectionTitle('Refunds', padding: heading),
                if (nextRefundDeadline(e.refundPolicy, e.startsAt) case final d? when !e.isCancelled && !e.isPast)
                  Padding(
                    padding: const EdgeInsets.only(bottom: BsSpace.sm),
                    child: Text('Cancel by ${formatEventDate(d.by)} to get ${d.percent >= 100 ? 'the full ticket price' : '${d.percent}%'} back.', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                for (final line in refundPolicyLines(e.refundPolicy)) Padding(padding: const EdgeInsets.only(bottom: BsSpace.xs), child: Text('• $line')),
              ],
              _HostCard(event: e),
              _Questions(event: e),
              _Reviews(event: e),
              if (!e.isPast && !e.isCancelled) _BeforeYouGo(event: e),
              EventRail(title: 'You may also like', padding: EdgeInsets.zero, events: similarEvents(e, ref.watch(upcomingEventsProvider).value ?? const [])),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fetches the join link when tapped, because the server only gives it out from 30 minutes before the start.
class _JoinOnline extends ConsumerWidget {
  const _JoinOnline({required this.event});
  final EventSummary event;

  Future<void> _join(BuildContext context, WidgetRef ref) async {
    String? link;
    final ok = await runWithFeedback(context, () async => link = await ref.read(eventRepositoryProvider).onlineLink(event.id));
    if (!ok || !context.mounted) return;
    if (link == null || link!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('The link opens 30 minutes before the start, at ${formatClock(event.startsAt.subtract(const Duration(minutes: 30)))}.')));
      return;
    }
    await openLink(context, link!);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => NoticeBox(
        icon: Icons.videocam_rounded,
        text: 'You\'re going. Join from here when it starts.',
        action: TextButton(onPressed: () => _join(context, ref), child: const Text('Join')),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: BsSpace.sm),
            Expanded(child: Text(text)),
          ],
        ),
      );
}

class _SessionRow extends ConsumerWidget {
  const _SessionRow({required this.session, required this.speakers});
  final Map<String, dynamic> session;
  final List<Map<String, dynamic>> speakers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final id = session['id'] as String?;
    final starred = ref.watch(starredSessionsProvider).contains(id);
    final ids = (session['speaker_ids'] as List?) ?? const [];
    final names = [for (final s in speakers) if (ids.contains(s['id'])) s['name'] as String];
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(formatClock(DateTime.parse(session['starts_at'] as String)), style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session['title'] as String, style: theme.textTheme.titleMedium),
                if (names.isNotEmpty || session['location'] != null) Text([...names, ?session['location'] as String?].join(' · '), style: muted),
                if (session['description'] != null) Text(session['description'] as String),
              ],
            ),
          ),
          if (id != null)
            IconButton(
              tooltip: starred ? 'Remove from my plan' : 'Add to my plan',
              isSelected: starred,
              icon: Icon(starred ? Icons.star_rounded : Icons.star_outline_rounded),
              onPressed: () => ref.read(starredSessionsProvider.notifier).toggle(id),
            ),
        ],
      ),
    );
  }
}

class _SpeakerRow extends StatelessWidget {
  const _SpeakerRow({required this.speaker});
  final Map<String, dynamic> speaker;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: ShapeAvatar(
          seed: speaker['id'] as String,
          initials: ShapeAvatar.initialsOf(speaker['name'] as String),
          photoUrl: speaker['photo_url'] as String?,
          size: 48,
        ),
        title: Text(speaker['name'] as String),
        subtitle: (speaker['title'] ?? speaker['bio']) == null ? null : Text([?speaker['title'] as String?, ?speaker['bio'] as String?].join('\n'), maxLines: 3, overflow: TextOverflow.ellipsis),
        onTap: () => _showSpeaker(context, speaker),
      );
}

/// Average, list, and a way to write one. Only people who were checked in can, once the event is over (server rule).
class _Reviews extends ConsumerStatefulWidget {
  const _Reviews({required this.event});
  final EventSummary event;

  @override
  ConsumerState<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends ConsumerState<_Reviews> {
  bool _lowestFirst = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    if (!event.isPast || event.isCancelled) return const SizedBox.shrink();
    final newest = ref.watch(_reviewsProvider(event.id)).value ?? const [];
    final list = _lowestFirst ? ([...newest]..sort((a, b) => (a['rating'] as int).compareTo(b['rating'] as int))) : newest;
    final me = ref.watch(currentUserIdProvider);
    final mine = list.where((r) => r['profile_id'] == me).firstOrNull;
    final attended = ref.watch(myTicketsForEventProvider(event.id)).any((t) => t['status'] == 'checked_in');
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Reviews', count: list.isEmpty ? null : list.length, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
        if (list.isEmpty) Text(attended ? 'You were there. How was it?' : 'No reviews yet.'),
        if (list.isNotEmpty)
          Row(children: [
            Text(averageRating(list).toStringAsFixed(1), style: AppTheme.display(32)),
            const SizedBox(width: BsSpace.md),
            _Stars(averageRating(list).round()),
          ]),
        if (list.length > 1) _RatingBars(counts: ratingCounts(list)),
        if (list.length > 2)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _lowestFirst = !_lowestFirst),
              icon: const Icon(Icons.swap_vert_rounded, size: 18),
              label: Text(_lowestFirst ? 'Lowest first' : 'Newest first'),
            ),
          ),
        if (attended)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.rate_review_outlined),
                label: Text(mine == null ? 'Write a review' : 'Edit your review'),
                onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ReviewSheet(event: event, existing: mine)),
              ),
            ),
          ),
        for (final r in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Row(children: [
              Flexible(child: Text(((r['profiles'] as Map?)?['full_name'] as String?) ?? 'Attendee', overflow: TextOverflow.ellipsis)),
              const SizedBox(width: BsSpace.sm),
              _Stars(r['rating'] as int, size: 16),
            ]),
            subtitle: Text([?r['body'] as String?, timeAgo(DateTime.parse(r['created_at'] as String))].join('\n'), style: theme.textTheme.bodyMedium),
            trailing: r['profile_id'] == me
                ? null
                : IconButton(
                    tooltip: 'Report review',
                    icon: const Icon(Icons.flag_outlined, size: 20),
                    onPressed: () => showReportSheet(context, type: 'review', id: r['id'] as String, title: 'Report this review'),
                  ),
          ),
      ],
    );
  }
}

/// Mean of the star ratings. 0 for an empty list.
double averageRating(List<Map<String, dynamic>> reviews) =>
    reviews.isEmpty ? 0 : reviews.fold<int>(0, (sum, r) => sum + (r['rating'] as int)) / reviews.length;

class _Stars extends StatelessWidget {
  const _Stars(this.rating, {this.size = 22});
  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$rating out of 5 stars',
        excludeSemantics: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 1; i <= 5; i++) Icon(i <= rating ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: const Color(0xFFC77A00)),
        ]),
      );
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.event, this.existing});
  final EventSummary event;
  final Map<String, dynamic>? existing;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  late int _rating = (widget.existing?['rating'] as int?) ?? 0;
  late final _body = TextEditingController(text: widget.existing?['body'] as String?);
  bool _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(eventRepositoryProvider).saveReview(widget.event.id, ref.read(currentUserIdProvider)!, rating: _rating, body: _body.text, existingId: widget.existing?['id'] as String?),
      done: 'Thanks for the review.',
    );
    if (ok) {
      ref.invalidate(_reviewsProvider(widget.event.id));
      return nav.pop();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('How was it?', style: AppTheme.display(24)),
            Text(widget.event.title, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: BsSpace.md),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: i == 1 ? '1 star' : '$i stars',
                  isSelected: i <= _rating,
                  iconSize: 36,
                  color: const Color(0xFFC77A00),
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded),
                ),
            ]),
            const SizedBox(height: BsSpace.md),
            TextField(controller: _body, minLines: 3, maxLines: 6, maxLength: 2000, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'What should others know? (optional)')),
            const SizedBox(height: BsSpace.md),
            FilledButton(onPressed: _rating == 0 || _busy ? null : _save, child: const Text('Post review')),
          ],
        ),
      );
}
