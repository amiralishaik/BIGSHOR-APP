import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import 'chat_view.dart';

const _profileCols = 'id, full_name, username, headline, avatar_url';

/// Every connection row that involves me, with both people's profiles.
final _connectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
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
      appBar: AppBar(title: const Text('Connect')),
      body: AsyncView(
        value: ref.watch(_connectionsProvider),
        onRetry: () => ref.invalidate(_connectionsProvider),
        builder: (rows) {
          final incoming = rows.where((r) => r['status'] == 'pending' && r['addressee_id'] == me).toList();
          final sent = rows.where((r) => r['status'] == 'pending' && r['requester_id'] == me).toList();
          final accepted = rows.where((r) => r['status'] == 'accepted').toList();
          if (rows.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline,
              title: 'Meet people at events',
              message: 'Open an event you\'re going to, then tap People to connect with other attendees.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(_connectionsProvider.future),
            child: ListView(
              children: [
                if (incoming.isNotEmpty) ...[
                  const _Header('Requests'),
                  for (final r in incoming) _RequestTile(row: r),
                ],
                const _Header('Connections'),
                if (accepted.isEmpty)
                  const Padding(padding: EdgeInsets.symmetric(horizontal: BsSpace.lg), child: Text('No connections yet.')),
                for (final r in accepted) _ConnectionTile(other: _other(r, me)),
                if (sent.isNotEmpty) ...[
                  const _Header('Sent'),
                  for (final r in sent)
                    ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(_other(r, me)['full_name'] as String),
                      subtitle: const Text('Waiting for a reply'),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static Map<String, dynamic> _other(Map<String, dynamic> row, String? me) =>
      ((row['requester_id'] == me ? row['addressee'] : row['requester']) as Map).cast<String, dynamic>();
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.xs),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _RequestTile extends ConsumerWidget {
  const _RequestTile({required this.row});
  final Map<String, dynamic> row;

  Future<void> _respond(BuildContext context, WidgetRef ref, bool accept) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(supabaseProvider).rpc('respond_to_connection', params: {'p_connection': row['id'], 'p_accept': accept});
      ref.invalidate(_connectionsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = (row['requester'] as Map).cast<String, dynamic>();
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text(p['full_name'] as String),
      subtitle: Text((row['note'] as String?) ?? (p['headline'] as String?) ?? '@${p['username']}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(tooltip: 'Decline', onPressed: () => _respond(context, ref, false), icon: const Icon(Icons.close)),
          IconButton.filled(tooltip: 'Accept', onPressed: () => _respond(context, ref, true), icon: const Icon(Icons.check)),
        ],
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
      nav.push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(appBar: AppBar(title: Text(other['full_name'] as String)), body: ChatView(conversationId: id)),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Block ${other['full_name']}?'),
        content: const Text('They won\'t be able to see you at events or message you. They aren\'t told.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Block')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(supabaseProvider).rpc('block_user', params: {'p_target': other['id']});
    ref.invalidate(_connectionsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text(other['full_name'] as String),
      subtitle: Text((other['headline'] as String?) ?? '@${other['username']}'),
      onTap: () => _openChat(context, ref),
      trailing: PopupMenuButton<String>(
        tooltip: 'More',
        onSelected: (_) => _block(context, ref),
        itemBuilder: (_) => const [PopupMenuItem(value: 'block', child: Text('Block'))],
      ),
    );
  }
}
