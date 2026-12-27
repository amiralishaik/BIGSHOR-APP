import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import '../../core/widgets/report_sheet.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import '../events/event_repository.dart';
import '../events/community_repository.dart' hide Row;
import 'chat_view.dart';
import 'inbox.dart';
import 'package:bigshor_localization/words.dart';

/// Opens (or starts) the one-to-one chat with a connection.
Future<void> openDirectChat(BuildContext context, WidgetRef ref, Map<String, dynamic> person) async {
  final nav = Navigator.of(context);
  String? id;
  final ok = await runWithFeedback(context, () async => id = await ref.read(supabaseProvider).rpc('start_direct_conversation', params: {'p_with': person['id']}) as String);
  if (ok) nav.push(MaterialPageRoute<void>(builder: (_) => DirectChatScreen(person: person, conversationId: id!)));
}

const _profileCols = 'id, full_name, username, headline, avatar_url';

/// Every connection row that involves me, with both people's profiles.
final connectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref
      .watch(supabaseProvider)
      .from('connections')
      .select('id, status, note, requester_id, addressee_id, '
          'requester:profiles!connections_requester_id_fkey($_profileCols), '
          'addressee:profiles!connections_addressee_id_fkey($_profileCols)')
      .or('requester_id.eq.$me,addressee_id.eq.$me')
      .neq('status', 'declined')
      .order('created_at', ascending: false);
});

/// Connections in name order, keeping the first letter's case out of it.
List<Map<String, dynamic>> byName(List<Map<String, dynamic>> people) =>
    [...people]..sort((a, b) => ((a['full_name'] as String?) ?? '').toLowerCase().compareTo(((b['full_name'] as String?) ?? '').toLowerCase()));

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  String _find = '';
  bool _az = false;
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserIdProvider);
    final allChats = (ref.watch(inboxProvider).value ?? const []).where((c) => c['last_at'] != null).toList();
    final unread = allChats.where((c) => ((c['unread'] as int?) ?? 0) > 0).length;
    final chats = _unreadOnly && unread > 0 ? allChats.where((c) => ((c['unread'] as int?) ?? 0) > 0).toList() : allChats;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AsyncView(
          value: ref.watch(connectionsProvider),
          onRetry: () => ref.invalidate(connectionsProvider),
          builder: (rows) {
            final incoming = rows.where((r) => r['status'] == 'pending' && r['addressee_id'] == me).toList();
            final sent = rows.where((r) => r['status'] == 'pending' && r['requester_id'] == me).toList();
            final accepted = rows.where((r) => r['status'] == 'accepted').toList();
            final ids = {for (final r in accepted) _other(r, me)['id']: r['id'] as String};
            final notes = ref.watch(personNotesProvider);
            var people = [for (final r in accepted) _other(r, me)];
            if (_az) people = byName(people);
            if (_find.isNotEmpty) {
              people = [for (final p in people) if (matchesPerson(p, _find) || matchesPerson({'headline': notes[p['id']]}, _find)) p];
            }
            return RefreshIndicator(
              onRefresh: () {
                ref.invalidate(inboxProvider);
                return ref.refresh(connectionsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  ContentWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ScreenHeader(
                          title: words.connectConnect,
                          subtitle: words.connectPeopleYouveMetAtEvents,
                          trailing: IconButton(tooltip: words.connectMyCode, onPressed: () => context.push('/my-code'), icon: const Icon(Icons.qr_code_2_rounded)),
                        ),
                        if (rows.isEmpty)
                          EmptyState(
                            icon: Icons.people_outline,
                            title: words.connectMeetPeopleAtEvents,
                            message: words.connectOpenAnEventYoureGoing,
                            actionLabel: words.connectScanACode,
                            onAction: () => context.push('/scan-code'),
                          ),
                        if (incoming.isNotEmpty) ...[
                          SectionTitle(words.connectRequests, count: incoming.length, padding: _titlePad),
                          for (final r in incoming) _RequestCard(row: r),
                        ],
                        if (chats.isNotEmpty) ...[
                          SectionTitle(words.connectChats, padding: _titlePad),
                          if (unread > 0 && unread < allChats.length)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FilterChip(label: Text(words.connectUnread(unread)), selected: _unreadOnly, onSelected: (v) => setState(() => _unreadOnly = v)),
                              ),
                            ),
                          for (final c in chats) _ChatRow(chat: c, person: rows.map((r) => _other(r, me)).where((p) => p['id'] == c['other_id']).firstOrNull),
                        ],
                        if (rows.isNotEmpty) ...[
                          SectionTitle(words.connectConnections, count: accepted.isEmpty ? null : accepted.length, padding: _titlePad),
                          if (accepted.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                              child: Text(
                                words.connectNoConnectionsYetAcceptedRequests,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                            ),
                          if (accepted.length > 5)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.sm),
                              child: TextField(
                                onChanged: (v) => setState(() => _find = v),
                                decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.connectNameHeadlineOrYourNote),
                              ),
                            ),
                          if (accepted.length > 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                              child: Wrap(spacing: BsSpace.sm, children: [
                                ChoiceChip(label: Text(words.connectNewest), selected: !_az, onSelected: (_) => setState(() => _az = false)),
                                ChoiceChip(label: Text(words.connectAToZ), selected: _az, onSelected: (_) => setState(() => _az = true)),
                              ]),
                            ),
                          if (accepted.isNotEmpty && people.isEmpty) EmptyState(icon: Icons.person_search_rounded, title: words.connectNobodyMatchesThat),
                          for (final p in people) _ConnectionTile(connectionId: ids[p['id']]!, other: p, note: notes[p['id']]),
                        ],
                        if (sent.isNotEmpty) ...[
                          SectionTitle(words.connectSent, padding: _titlePad),
                          for (final r in sent)
                            PersonRow(
                              person: _other(r, me),
                              onTap: () => context.push('/p/${_other(r, me)['id']}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StatusPill(label: words.connectPending, background: BsLightColors.highlight, foreground: BsLightColors.onHighlight),
                                  IconButton(
                                    tooltip: words.connectWithdrawRequest,
                                    icon: const Icon(Icons.close_rounded, size: 20),
                                    onPressed: () => removeConnection(context, ref, r['id'] as String, done: words.connectRequestWithdrawn),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static Map<String, dynamic> _other(Map<String, dynamic> row, String? me) =>
      ((row['requester_id'] == me ? row['addressee'] : row['requester']) as Map).cast<String, dynamic>();
}

const _titlePad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);

/// One person: their shape avatar, name and headline, with an action on the right.
class PersonRow extends StatelessWidget {
  const PersonRow({super.key, required this.person, this.subtitle, this.trailing, this.onTap});

  final Map<String, dynamic> person;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = (person['full_name'] as String?) ?? words.connectSomeone;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(BsRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.sm),
        child: Row(
          children: [
            ShapeAvatar.of(person, size: 48),
            const SizedBox(width: BsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    subtitle ?? (person['headline'] as String?) ?? (person['username'] == null ? '' : '@${person['username']}'),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: BsSpace.sm), trailing!],
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends ConsumerStatefulWidget {
  const _RequestCard({required this.row});
  final Map<String, dynamic> row;

  @override
  ConsumerState<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends ConsumerState<_RequestCard> {
  bool _busy = false;

  Future<void> _respond(bool accept) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(supabaseProvider).rpc('respond_to_connection', params: {'p_connection': widget.row['id'], 'p_accept': accept});
      if (accept) BsHaptics.medium();
      ref.invalidate(connectionsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = (widget.row['requester'] as Map).cast<String, dynamic>();
    final note = widget.row['note'] as String?;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.xs),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.only(bottom: BsSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PersonRow(person: p, subtitle: note == null ? null : '“$note”', onTap: () => context.push('/p/${p['id']}')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                child: Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _respond(false), child: Text(words.connectDecline))),
                    const SizedBox(width: BsSpace.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(40)),
                        onPressed: _busy ? null : () => _respond(true),
                        child: Text(words.connectAccept),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ends a connection, or takes back a request I sent.
Future<bool> removeConnection(BuildContext context, WidgetRef ref, String id, {String? done}) async {
  final ok = await runWithFeedback(context, () => ref.read(supabaseProvider).rpc('remove_connection', params: {'p_connection': id}), done: done);
  if (ok) ref.invalidate(connectionsProvider);
  return ok;
}

/// Asks first, then blocks. Resolves to true when they are blocked.
Future<bool> blockPerson(BuildContext context, WidgetRef ref, Map<String, dynamic> person) async {
  final sure = await confirm(
    context,
    icon: Icons.block_rounded,
    title: words.connectBlock(person['full_name'] ?? words.connectThisPerson),
    message: words.connectTheyWontBeAbleTo,
    action: words.connectBlock2,
    cancel: words.connectCancel,
  );
  if (!sure || !context.mounted) return false;
  final ok = await runWithFeedback(context, () => ref.read(supabaseProvider).rpc('block_user', params: {'p_target': person['id']}), done: words.connectBlocked);
  if (ok) {
    ref.invalidate(connectionsProvider);
    ref.invalidate(inboxProvider);
  }
  return ok;
}

/// One conversation: name, the last message, when, and how many are unread.
class _ChatRow extends ConsumerWidget {
  const _ChatRow({required this.chat, this.person});
  final Map<String, dynamic> chat;
  final Map<String, dynamic>? person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unread = (chat['unread'] as int?) ?? 0;
    final direct = chat['kind'] == 'direct';
    final title = (chat['title'] as String?) ?? words.connectChat;
    final other = person ?? {'id': chat['other_id'], 'full_name': title};
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
      leading: direct
          ? ShapeAvatar.of(other, size: 48)
          : CircleAvatar(radius: 24, backgroundColor: theme.colorScheme.primaryContainer, child: Icon(Icons.forum_rounded, color: theme.colorScheme.onPrimaryContainer)),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
      subtitle: Text(
        (chat['last_body'] as String?) ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: unread == 0 ? null : TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w700),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(timeAgo(DateTime.parse(chat['last_at'] as String)), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          if (unread > 0) ...[const SizedBox(height: BsSpace.xs), Badge.count(count: unread)],
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => direct
              ? DirectChatScreen(person: other, conversationId: chat['conversation_id'] as String)
              : GroupChatScreen(title: title, eventId: chat['event_id'] as String?, conversationId: chat['conversation_id'] as String),
        ),
      ),
    );
  }
}

class _ConnectionTile extends ConsumerWidget {
  const _ConnectionTile({required this.connectionId, required this.other, this.note});
  final String? note;
  final String connectionId;
  final Map<String, dynamic> other;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final sure = await confirm(
      context,
      icon: Icons.person_remove_outlined,
      title: words.connectRemove(other['full_name'] ?? words.connectThisConnection),
      message: words.connectYouWontBeAbleTo,
      action: words.connectRemove2,
      cancel: words.connectCancel,
    );
    if (sure && context.mounted) await removeConnection(context, ref, connectionId, done: words.connectConnectionRemoved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return PersonRow(
      person: other,
      subtitle: note == null ? null : words.connectNote(note),
      onTap: () => context.push('/p/${other['id']}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
            ),
            onPressed: () => openDirectChat(context, ref, other),
            child: Text(words.connectMessage),
          ),
          PopupMenuButton<String>(
            tooltip: words.connectMore,
            onSelected: (v) => v == 'block' ? blockPerson(context, ref, other) : _remove(context, ref),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'remove', child: Text(words.connectRemoveConnection)),
              PopupMenuItem(value: 'block', child: Text(words.connectBlock2)),
            ],
          ),
        ],
      ),
    );
  }
}

/// An event's group chat, opened from the inbox.
class GroupChatScreen extends ConsumerWidget {
  const GroupChatScreen({super.key, required this.title, required this.conversationId, this.eventId});
  final String title;
  final String conversationId;
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = eventId == null ? null : ref.watch(eventProvider(eventId!)).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: [
          _SearchButton(conversationId: conversationId),
          _QuietButton(conversationId: conversationId),
          if (eventId != null) IconButton(tooltip: words.connectEventPage, icon: const Icon(Icons.event_rounded), onPressed: () => context.push('/e/$eventId')),
        ],
      ),
      body: ContentWidth(child: ChatView(conversationId: conversationId, group: true, readOnly: event != null && !event.chatOpen)),
    );
  }
}

/// A one-to-one chat, with the other person's avatar and name in the bar.
class DirectChatScreen extends ConsumerWidget {
  const DirectChatScreen({super.key, required this.person, required this.conversationId});
  final Map<String, dynamic> person;
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = (person['full_name'] as String?) ?? words.connectChat;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: [
          _SearchButton(conversationId: conversationId),
          _QuietButton(conversationId: conversationId),
          PopupMenuButton<String>(
            tooltip: words.connectMore,
            onSelected: (v) async {
              final nav = Navigator.of(context);
              switch (v) {
                case 'profile':
                  context.push('/p/${person['id']}');
                case 'report':
                  await showReportSheet(context, type: 'profile', id: person['id'] as String, title: words.connectReport(name));
                case 'block':
                  if (await blockPerson(context, ref, person)) nav.pop();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'profile', child: Text(words.connectViewProfile)),
              PopupMenuItem(value: 'report', child: Text(words.connectReport2)),
              PopupMenuItem(value: 'block', child: Text(words.connectBlock2)),
            ],
          ),
        ],
        title: Row(
          children: [
            ShapeAvatar.of(person, size: 36),
            const SizedBox(width: BsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
                  if (person['headline'] != null)
                    Text(person['headline'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ContentWidth(child: ChatView(conversationId: conversationId)),
    );
  }
}

/// Turns a chat's notifications off, or on again. Hidden on servers that don't have it.
class _QuietButton extends ConsumerWidget {
  const _QuietButton({required this.conversationId});
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quiet = ref.watch(silencedChatsProvider).value?.contains(conversationId);
    if (quiet == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: quiet ? words.connectUnquietenThisChat : words.connectQuietenThisChat,
      icon: Icon(quiet ? Icons.notifications_off_outlined : Icons.notifications_none_rounded),
      onPressed: () async {
        final ok = await runWithFeedback(
          context,
          () => ref.read(communityProvider).setSilenced(conversationId, !quiet),
          done: quiet ? words.connectYoureToldAboutNewMessagesAgain : words.connectQuietMessagesStillArriveWithoutA,
        );
        if (ok) ref.invalidate(silencedChatsProvider);
      },
    );
  }
}

class _SearchButton extends ConsumerWidget {
  const _SearchButton({required this.conversationId});
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
        tooltip: words.connectSearchThisChat,
        icon: const Icon(Icons.search_rounded),
        onPressed: () => showSearch<void>(context: context, delegate: ChatSearch(ref.read(messagesProvider(conversationId)).value ?? const [], ref.read(currentUserIdProvider))),
      );
}
