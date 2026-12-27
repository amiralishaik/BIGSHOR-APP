part of 'event_screen.dart';

class _PeopleTab extends ConsumerStatefulWidget {
  const _PeopleTab({required this.event});
  final EventSummary event;

  @override
  ConsumerState<_PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends ConsumerState<_PeopleTab> {
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    if (!event.attendeeListEnabled) {
      return EmptyState(icon: Icons.visibility_off_outlined, title: words.eventCommunityTabsTheOrganizerTurnedOffThe);
    }
    final me = ref.watch(currentUserIdProvider);
    final going = ref.watch(myTicketsForEventProvider(event.id)).isNotEmpty;
    return AsyncView(
      value: ref.watch(attendeesProvider(event.id)),
      onRetry: () => ref.invalidate(attendeesProvider(event.id)),
      builder: (all) {
        final others = all.where((r) => r['profile_id'] != me).toList();
        final list = [for (final r in others) if (matchesPerson((r['profiles'] as Map).cast<String, dynamic>(), _find)) r];
        return RefreshIndicator(
          onRefresh: () => ref.refresh(attendeesProvider(event.id).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
            children: [
              ContentWidth(
                child: Column(
                  children: [
                    if (me != null) _VisibilityToggle(eventId: event.id, userId: me),
                    if (others.length > 5)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, BsSpace.sm),
                        child: TextField(
                          onChanged: (v) => setState(() => _find = v),
                          decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.eventCommunityTabsNameOrWhatTheyDo(others.length, formatCount(others.length))),
                        ),
                      ),
                    if (others.isNotEmpty && list.isEmpty) EmptyState(icon: Icons.person_search_rounded, title: words.eventCommunityTabsNobodyMatchesThat),
                    if (others.isEmpty)
                      going
                          ? EmptyState(icon: Icons.groups_outlined, title: words.eventCommunityTabsNobodyElseIsVisibleYet, message: words.eventCommunityTabsPeopleWhoChooseToBe)
                          : EmptyState(
                              icon: Icons.groups_outlined,
                              title: words.eventCommunityTabsBookATicketToMeet,
                              message: words.eventCommunityTabsOnceYouHaveATicket,
                            ),
                    for (final row in list)
                      PersonRow(
                        person: (row['profiles'] as Map).cast<String, dynamic>(),
                        onTap: () => context.push('/p/${row['profile_id']}?event=${event.id}'),
                        trailing: ConnectButton(person: (row['profiles'] as Map).cast<String, dynamic>(), eventId: event.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VisibilityToggle extends ConsumerStatefulWidget {
  const _VisibilityToggle({required this.eventId, required this.userId});
  final String eventId;
  final String userId;

  @override
  ConsumerState<_VisibilityToggle> createState() => _VisibilityToggleState();
}

class _VisibilityToggleState extends ConsumerState<_VisibilityToggle> {
  bool? _visible;
  List<String> _sections = const ['personal'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final row = await ref.read(eventRepositoryProvider).myAttendance(widget.eventId, widget.userId);
      if (!mounted) return;
      setState(() {
        _visible = row?['visible_in_directory'] as bool?;
        _sections = (row?['show_sections'] as List?)?.cast<String>() ?? _sections;
      });
    } catch (_) {
      // The attendee list above already says what went wrong.
    }
  }

  Future<void> _set(bool v) async {
    setState(() => _visible = v);
    final ok = await runWithFeedback(context, () => ref.read(eventRepositoryProvider).setVisibility(widget.eventId, v, _sections));
    if (!mounted) return;
    if (!ok) return setState(() => _visible = !v); // still what it was
    ref.invalidate(attendeesProvider(widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    if (_visible == null) return const SizedBox.shrink(); // no ticket yet
    return SwitchListTile(
      title: Text(words.eventCommunityTabsShowMeInTheAttendee),
      subtitle: Text(words.eventCommunityTabsOthersSeeYourNamePhoto),
      value: _visible!,
      onChanged: _set,
    );
  }
}

final _postsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(eventRepositoryProvider).posts(id));
final _announcementsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).announcements(id),
);

class _FeedTab extends ConsumerWidget {
  const _FeedTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = ref.watch(_announcementsProvider(event.id)).value ?? const [];
    final me = ref.watch(currentUserIdProvider);
    final going = ref.watch(myTicketsForEventProvider(event.id)).isNotEmpty;
    final polls = ref.watch(eventPollsProvider(event.id)).value ?? const [];
    // Likes, comments and pins, by post. Empty on servers that don't have them.
    final extras = {for (final x in ref.watch(eventFeedProvider(event.id)).value ?? const <Map<String, dynamic>>[]) x['id'] as String: x};
    return AsyncView(
      value: ref.watch(_postsProvider(event.id)).whenData((l) => [...l.where((p) => extras[p['id']]?['pinned'] == true), ...l.where((p) => extras[p['id']]?['pinned'] != true)]),
      onRetry: () => ref.invalidate(_postsProvider(event.id)),
      builder: (list) => RefreshIndicator(
        onRefresh: () {
          ref.invalidate(_announcementsProvider(event.id));
          ref.invalidate(eventPollsProvider(event.id));
          ref.invalidate(eventFeedProvider(event.id));
          return ref.refresh(_postsProvider(event.id).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (going && me != null) _PostComposer(event: event, me: me),
                  for (final p in polls) Padding(padding: const EdgeInsets.only(bottom: BsSpace.sm), child: PollCard(poll: p, eventId: event.id, canVote: going)),
                  for (final a in announcements)
                    Padding(
                      padding: const EdgeInsets.only(bottom: BsSpace.sm),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.campaign_outlined),
                          title: Text(a['title'] as String),
                          subtitle: Text('${a['body']}\n${timeAgo(DateTime.parse(a['created_at'] as String))}'),
                        ),
                      ),
                    ),
                  if (list.isEmpty && announcements.isEmpty && polls.isEmpty)
                    EmptyState(
                      icon: Icons.dynamic_feed_outlined,
                      title: words.eventCommunityTabsNoPostsYet,
                      message: going ? words.eventCommunityTabsSayHelloOrAskWho : words.eventCommunityTabsTicketHoldersCanPostUpdates,
                    ),
                  for (final p in list) _PostRow(post: p, mine: p['author_id'] == me, eventId: event.id, extra: extras[p['id']]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostRow extends ConsumerWidget {
  const _PostRow({required this.post, required this.mine, required this.eventId, this.extra});
  final Map<String, dynamic>? extra;
  final Map<String, dynamic> post;
  final bool mine;
  final String eventId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await confirm(context, icon: Icons.delete_outline_rounded, title: words.eventCommunityTabsDeleteThisPost, message: words.eventCommunityTabsItDisappearsForEveryone, action: words.eventCommunityTabsDelete, cancel: words.eventCommunityTabsKeepIt);
    if (!ok || !context.mounted) return;
    if (await runWithFeedback(context, () => ref.read(eventRepositoryProvider).deletePost(post['id'] as String))) ref.invalidate(_postsProvider(eventId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = (post['profiles'] as Map?)?.cast<String, dynamic>() ?? {'id': post['author_id'], 'full_name': words.eventCommunityTabsAttendee};
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ShapeAvatar.of(author),
      title: Text.rich(TextSpan(children: [
        TextSpan(text: author['full_name'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
        TextSpan(
          text: '  ${timeAgo(DateTime.parse(post['created_at'] as String))}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ])),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (extra?['pinned'] == true || extra?['is_organizer'] == true)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
            child: Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
              if (extra?['pinned'] == true) StatusPill(label: words.eventCommunityTabsPinned, icon: Icons.push_pin_rounded, background: Theme.of(context).colorScheme.secondaryContainer, foreground: Theme.of(context).colorScheme.onSecondaryContainer),
              if (extra?['is_organizer'] == true) StatusPill(label: words.eventCommunityTabsOrganizer, background: Theme.of(context).colorScheme.primaryContainer, foreground: Theme.of(context).colorScheme.onPrimaryContainer),
            ]),
          ),
        LinkedText((post['body'] as String?) ?? '', style: Theme.of(context).textTheme.bodyMedium, foldAfter: 10),
        if (extra != null) _PostActions(extra: extra!, eventId: eventId),
      ]),
      trailing: PopupMenuButton<String>(
        tooltip: words.eventCommunityTabsMore,
        onSelected: (_) => mine ? _delete(context, ref) : showReportSheet(context, type: 'post', id: post['id'] as String, title: words.eventCommunityTabsReportThisPost),
        itemBuilder: (_) => [PopupMenuItem(value: 'x', child: Text(mine ? words.eventCommunityTabsDelete : words.eventCommunityTabsReport))],
      ),
    );
  }
}

class _PostComposer extends ConsumerStatefulWidget {
  const _PostComposer({required this.event, required this.me});
  final EventSummary event;
  String get eventId => event.id;
  final String me;

  @override
  ConsumerState<_PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends ConsumerState<_PostComposer> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final body = _text.text.trim();
    if (body.isEmpty || _busy) return;
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(eventRepositoryProvider).addPost(widget.eventId, widget.me, body));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return; // the text stays, so nothing is lost
    _text.clear();
    ref.invalidate(_postsProvider(widget.eventId));
    ref.invalidate(eventFeedProvider(widget.eventId));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
          StarterChips(
            moment: starterMoment(widget.event),
            more: BsContent.postIdeas,
            onPick: (s) => _text.value = TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length)),
          ),
          TextField(
          controller: _text,
          minLines: 1,
          maxLines: 5,
          maxLength: 3000,
          buildCounter: (_, {required currentLength, required isFocused, maxLength}) => currentLength > 2800 ? Text('$currentLength/$maxLength') : null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: words.eventCommunityTabsShareSomethingWithEveryoneGoing,
            suffixIcon: IconButton(tooltip: words.eventCommunityTabsPost, onPressed: _busy ? null : _post, icon: const Icon(Icons.send_rounded)),
          ),
        ),
        ]),
      );
}

final _eventChatIdProvider = FutureProvider.family<String?, String>((ref, eventId) async {
  ref.watch(myTicketsProvider); // booking or cancelling opens and closes the chat
  final row = await ref.watch(supabaseProvider).from('conversations').select('id').eq('event_id', eventId).eq('kind', 'event_group').maybeSingle();
  return row?['id'] as String?;
});

class _ChatTab extends ConsumerWidget {
  const _ChatTab({required this.event});
  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
        value: ref.watch(_eventChatIdProvider(event.id)),
        onRetry: () => ref.invalidate(_eventChatIdProvider(event.id)),
        builder: (id) => id == null
            ? EmptyState(icon: Icons.forum_outlined, title: words.eventCommunityTabsBookATicketToJoin)
            : ChatView(conversationId: id, readOnly: !event.chatOpen, group: true),
      );
}
