import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/report_sheet.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/shape_chip.dart';
import '../events/event_repository.dart';
import 'chat_view.dart';
import 'inbox.dart';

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

class ConnectScreen extends ConsumerWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    final chats = (ref.watch(inboxProvider).value ?? const []).where((c) => c['last_at'] != null).toList();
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
                        const ScreenHeader(title: 'Connect', subtitle: 'People you\'ve met at events.'),
                        if (rows.isEmpty)
                          const EmptyState(
                            icon: Icons.people_outline,
                            title: 'Meet people at events',
                            message: 'Open an event you\'re going to, then tap People to connect with other attendees.',
                          ),
                        if (incoming.isNotEmpty) ...[
                          SectionTitle('Requests', count: incoming.length, padding: _titlePad),
                          for (final r in incoming) _RequestCard(row: r),
                        ],
                        if (chats.isNotEmpty) ...[
                          const SectionTitle('Chats', padding: _titlePad),
                          for (final c in chats) _ChatRow(chat: c, person: rows.map((r) => _other(r, me)).where((p) => p['id'] == c['other_id']).firstOrNull),
                        ],
                        if (rows.isNotEmpty) ...[
                          SectionTitle('Connections', count: accepted.isEmpty ? null : accepted.length, padding: _titlePad),
                          if (accepted.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                              child: Text(
                                'No connections yet. Accepted requests show up here.',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                            ),
                          for (final r in accepted) _ConnectionTile(connectionId: r['id'] as String, other: _other(r, me)),
                        ],
                        if (sent.isNotEmpty) ...[
                          SectionTitle('Sent', padding: _titlePad),
                          for (final r in sent)
                            PersonRow(
                              person: _other(r, me),
                              onTap: () => context.push('/p/${_other(r, me)['id']}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const StatusPill(label: 'Pending', background: BsLightColors.highlight, foreground: BsLightColors.onHighlight),
                                  IconButton(
                                    tooltip: 'Withdraw request',
                                    icon: const Icon(Icons.close_rounded, size: 20),
                                    onPressed: () => removeConnection(context, ref, r['id'] as String, done: 'Request withdrawn.'),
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
    final name = (person['full_name'] as String?) ?? 'Someone';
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
      if (accept) HapticFeedback.mediumImpact();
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
                    Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _respond(false), child: const Text('Decline'))),
                    const SizedBox(width: BsSpace.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(40)),
                        onPressed: _busy ? null : () => _respond(true),
                        child: const Text('Accept'),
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
    title: 'Block ${person['full_name'] ?? 'this person'}?',
    message: 'They won\'t be able to see you at events or message you. They aren\'t told. You can unblock them in Settings.',
    action: 'Block',
    cancel: 'Cancel',
  );
  if (!sure || !context.mounted) return false;
  final ok = await runWithFeedback(context, () => ref.read(supabaseProvider).rpc('block_user', params: {'p_target': person['id']}), done: 'Blocked.');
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
    final title = (chat['title'] as String?) ?? 'Chat';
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
  const _ConnectionTile({required this.connectionId, required this.other});
  final String connectionId;
  final Map<String, dynamic> other;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final sure = await confirm(
      context,
      icon: Icons.person_remove_outlined,
      title: 'Remove ${other['full_name'] ?? 'this connection'}?',
      message: 'You won\'t be able to message each other unless you connect again. They aren\'t told.',
      action: 'Remove',
      cancel: 'Cancel',
    );
    if (sure && context.mounted) await removeConnection(context, ref, connectionId, done: 'Connection removed.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return PersonRow(
      person: other,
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
            child: const Text('Message'),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) => v == 'block' ? blockPerson(context, ref, other) : _remove(context, ref),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'remove', child: Text('Remove connection')),
              PopupMenuItem(value: 'block', child: Text('Block')),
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
          if (eventId != null) IconButton(tooltip: 'Event page', icon: const Icon(Icons.event_rounded), onPressed: () => context.push('/e/$eventId')),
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
    final name = (person['full_name'] as String?) ?? 'Chat';
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) async {
              final nav = Navigator.of(context);
              switch (v) {
                case 'profile':
                  context.push('/p/${person['id']}');
                case 'report':
                  await showReportSheet(context, type: 'profile', id: person['id'] as String, title: 'Report $name');
                case 'block':
                  if (await blockPerson(context, ref, person)) nav.pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'profile', child: Text('View profile')),
              PopupMenuItem(value: 'report', child: Text('Report')),
              PopupMenuItem(value: 'block', child: Text('Block')),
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
