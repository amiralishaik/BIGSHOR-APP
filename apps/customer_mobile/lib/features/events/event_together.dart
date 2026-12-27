part of 'event_screen.dart';

/// Likes and comments for a post. Left out while the server doesn't have them.
class _PostActions extends ConsumerStatefulWidget {
  const _PostActions({required this.extra, required this.eventId});
  final Map<String, dynamic> extra;
  final String eventId;

  @override
  ConsumerState<_PostActions> createState() => _PostActionsState();
}

class _PostActionsState extends ConsumerState<_PostActions> {
  /// What I just tapped, until the server's answer is loaded.
  bool? _liked;

  @override
  void didUpdateWidget(_PostActions old) {
    super.didUpdateWidget(old);
    if (widget.extra['liked'] == _liked) _liked = null;
  }

  Future<void> _like() async {
    if (_liked != null) return;
    setState(() => _liked = widget.extra['liked'] != true);
    BsHaptics.tick();
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).toggleLike(widget.extra['id'] as String));
    if (!mounted) return;
    if (!ok) return setState(() => _liked = null);
    ref.invalidate(eventFeedProvider(widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    final x = widget.extra;
    final before = x['liked'] == true, liked = _liked ?? before;
    final likes = ((x['likes'] as num?)?.toInt() ?? 0) + (liked == before ? 0 : liked ? 1 : -1);
    final comments = (x['comments'] as num?)?.toInt() ?? 0;
    return Wrap(children: [
      TextButton.icon(
        icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 18),
        label: Text(formatCount(likes), semanticsLabel: liked ? words.eventTogetherLikesYouLikeThis(likes, formatCount(likes)) : words.eventTogetherLikesTapToLike(likes, formatCount(likes))),
        onPressed: _like,
      ),
      TextButton.icon(
        icon: const Icon(Icons.mode_comment_outlined, size: 18),
        label: Text(comments == 0 ? words.eventTogetherComment : words.eventTogetherComments(comments, formatCount(comments))),
        onPressed: () => showCommentsSheet(context, postId: x['id'] as String, eventId: widget.eventId),
      ),
    ]);
  }
}

/// How many people are going, saved it or follow the organizer. Zeroes are left out.
class _SocialLine extends ConsumerWidget {
  const _SocialLine({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(eventSocialProvider(event.id)).value ?? const {};
    int n(String key) => (s[key] as num?)?.toInt() ?? 0;
    final parts = [
      if (n('going') > 0) event.isPast ? words.eventTogetherPeopleWent(n('going'), formatCount(n('going'))) : words.eventTogetherPeopleGoing(n('going'), formatCount(n('going'))),
      if (n('saved') > 0) words.eventTogetherPeopleSavedThis(n('saved'), formatCount(n('saved'))),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: BsSpace.sm),
      child: Row(children: [
        Icon(Icons.groups_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: BsSpace.sm),
        Expanded(child: Text(parts.join(' · '))),
      ]),
    );
  }
}

/// Join or leave the waiting list of a sold-out event.
class _WaitlistCard extends ConsumerStatefulWidget {
  const _WaitlistCard({required this.event});
  final EventSummary event;

  @override
  ConsumerState<_WaitlistCard> createState() => _WaitlistCardState();
}

class _WaitlistCardState extends ConsumerState<_WaitlistCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final me = ref.watch(currentUserIdProvider);
    final waiting = ref.watch(eventSocialProvider(e.id)).value?['waitlisted'];
    if (e.saleState != SaleState.soldOut || me == null || waiting is! bool) return const SizedBox.shrink();
    final repo = ref.read(communityProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
          Text(waiting ? words.eventTogetherYoureOnTheWaitingList : words.eventTogetherWantToKnowWhenATicket, style: Theme.of(context).textTheme.titleMedium),
          Text(waiting ? words.eventTogetherWeTellYouWhenATicket : words.eventTogetherJoinTheWaitingListItsFree),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: Icon(waiting ? Icons.notifications_off_outlined : Icons.notifications_active_outlined),
              label: Text(waiting ? words.eventTogetherLeaveTheWaitingList : words.eventTogetherJoinTheWaitingList),
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      final ok = await runWithFeedback(context, () => waiting ? repo.leaveWaitlist(e.id, me) : repo.joinWaitlist(e.id), done: waiting ? words.eventTogetherYoureOffTheWaitingList : words.eventTogetherYoureOnTheListWellTell);
                      if (!mounted) return;
                      setState(() => _busy = false);
                      if (ok) ref.invalidate(eventSocialProvider(e.id));
                    },
            ),
          ),
        ]),
      ),
    );
  }
}

/// Private feedback for the organizer, for people who were there. Shown once.
class _FeedbackCard extends ConsumerWidget {
  const _FeedbackCard({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attended = ref.watch(myTicketsForEventProvider(event.id)).any((t) => t['status'] == 'checked_in');
    if (!event.isPast || event.isCancelled || !attended) return const SizedBox.shrink();
    // "true" also while loading and on servers without it, so the card never flashes up.
    if (ref.watch(gaveFeedbackProvider(event.id)).value ?? true) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: BsSpace.xl),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.lock_outline_rounded),
          title: Text(words.eventTogetherTellTheOrganizerInPrivate),
          subtitle: Text(words.eventTogetherThreeQuickQuestionsYourNameIsnt),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => FeedbackSheet(eventId: event.id)),
        ),
      ),
    );
  }
}

class FeedbackSheet extends ConsumerStatefulWidget {
  const FeedbackSheet({super.key, required this.eventId});
  final String eventId;

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  int? _score;
  bool _busy = false;
  final _best = TextEditingController(), _improve = TextEditingController();

  @override
  void dispose() {
    _best.dispose();
    _improve.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(communityProvider).sendFeedback(widget.eventId, ref.read(currentUserIdProvider)!, score: _score!, best: _best.text, improve: _improve.text),
      done: words.eventTogetherThankYouTheOrganizerSeesThis,
    );
    if (ok) {
      ref.invalidate(gaveFeedbackProvider(widget.eventId));
      return nav.pop();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.eventTogetherPrivateFeedback, style: AppTheme.display(24)),
          Text(words.eventTogetherWouldYouTellAFriendTo),
          Wrap(spacing: BsSpace.xs, runSpacing: BsSpace.xs, children: [
            for (var i = 0; i <= 10; i++)
              ChoiceChip(showCheckmark: false, label: Text('$i', semanticsLabel: words.eventTogetherOutOf10(i)), selected: _score == i, onSelected: (_) => setState(() => _score = i)),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Flexible(child: Text(words.eventTogether0No)), Flexible(child: Text(words.eventTogether10Definitely))]),
          TextField(controller: _best, maxLength: 500, minLines: 1, maxLines: 4, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.eventTogetherWhatWasBest)),
          TextField(controller: _improve, maxLength: 500, minLines: 1, maxLines: 4, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.eventTogetherWhatShouldChange)),
          FilledButton(onPressed: _score == null || _busy ? null : _send, child: Text(words.eventTogetherSendInPrivate)),
        ]),
      );
}

/// The organizer's answer under a review.
class _ReviewReply extends StatelessWidget {
  const _ReviewReply({required this.name, required this.text});
  final String? name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: BsSpace.sm, bottom: BsSpace.sm),
      padding: const EdgeInsets.all(BsSpace.md),
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(BsRadius.field)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(words.eventTogetherReplyFrom(name ?? words.eventTogetherTheOrganizer), style: Theme.of(context).textTheme.labelLarge),
        LinkedText(text, foldAfter: 6),
      ]),
    );
  }
}

/// Replies by review id. Empty on servers that don't have them.
final _reviewRepliesProvider = FutureProvider.autoDispose.family<Map<String, String>, String>((ref, id) async => {
      for (final r in await ref.watch(communityProvider).reviews(id) ?? const <Map<String, dynamic>>[])
        if (r['reply'] case final String reply) r['id'] as String: reply,
    });
