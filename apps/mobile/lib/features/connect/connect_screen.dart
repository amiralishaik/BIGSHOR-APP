import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/shape_chip.dart';
import 'chat_view.dart';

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
              onRefresh: () => ref.refresh(connectionsProvider.future),
              child: ListView(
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
                          for (final r in accepted) _ConnectionTile(other: _other(r, me)),
                        ],
                        if (sent.isNotEmpty) ...[
                          SectionTitle('Sent', padding: _titlePad),
                          for (final r in sent)
                            PersonRow(
                              person: _other(r, me),
                              trailing: const StatusPill(label: 'Pending', background: BsLightColors.highlight, foreground: BsLightColors.onHighlight),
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
            ShapeAvatar(seed: (person['id'] as String?) ?? name, initials: ShapeAvatar.initialsOf(name), size: 48),
            const SizedBox(width: BsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    subtitle ?? (person['headline'] as String?) ?? '@${person['username']}',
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
              PersonRow(person: p, subtitle: note == null ? null : '“$note”'),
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

class _ConnectionTile extends ConsumerWidget {
  const _ConnectionTile({required this.other});
  final Map<String, dynamic> other;

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final id = await ref.read(supabaseProvider).rpc('start_direct_conversation', params: {'p_with': other['id']}) as String;
      nav.push(MaterialPageRoute<void>(builder: (_) => DirectChatScreen(person: other, conversationId: id)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.block_rounded),
        title: Text('Block ${other['full_name']}?'),
        content: const Text('They won\'t be able to see you at events or message you. They aren\'t told.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Block')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(supabaseProvider).rpc('block_user', params: {'p_target': other['id']});
      ref.invalidate(connectionsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return PersonRow(
      person: other,
      onTap: () => _openChat(context, ref),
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
            onPressed: () => _openChat(context, ref),
            child: const Text('Message'),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (_) => _block(context, ref),
            itemBuilder: (_) => const [PopupMenuItem(value: 'block', child: Text('Block'))],
          ),
        ],
      ),
    );
  }
}

/// A one-to-one chat, with the other person's avatar and name in the bar.
class DirectChatScreen extends StatelessWidget {
  const DirectChatScreen({super.key, required this.person, required this.conversationId});
  final Map<String, dynamic> person;
  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = (person['full_name'] as String?) ?? 'Chat';
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            ShapeAvatar(seed: (person['id'] as String?) ?? name, initials: ShapeAvatar.initialsOf(name), size: 36),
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
