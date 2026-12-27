import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_api_client/supabase.dart';
import '../notifications/notifications_screen.dart';
import '../events/community_repository.dart' show silencedChatsProvider;
import 'connect_screen.dart';

/// One row per chat I'm in, newest first, with the last message and how many I haven't read.
/// Older servers don't have this function; the list is just empty there.
final inboxProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  if (ref.watch(currentUserIdProvider) == null) return const [];
  try {
    return (await ref.watch(supabaseProvider).rpc('my_conversations') as List).cast<Map<String, dynamic>>();
  } catch (e) {
    if (isMissingOnServer(e)) return const [];
    rethrow;
  }
});

/// What the Connect tab's badge counts: unread messages plus requests waiting for an answer.
final connectBadgeProvider = Provider<int>((ref) {
  final me = ref.watch(currentUserIdProvider);
  final quiet = ref.watch(silencedChatsProvider).value ?? const <String>{};
  final unread = (ref.watch(inboxProvider).value ?? const []).where((c) => !quiet.contains(c['conversation_id'])).fold<int>(0, (n, c) => n + ((c['unread'] as int?) ?? 0));
  final waiting = (ref.watch(connectionsProvider).value ?? const []).where((r) => r['status'] == 'pending' && r['addressee_id'] == me).length;
  return unread + waiting;
});

/// Listens for new messages and notifications while the app is open, and refreshes what shows them.
/// Row-level security applies, so only my own rows arrive.
final liveUpdatesProvider = Provider<void>((ref) {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return;
  final db = ref.watch(supabaseProvider);
  final channel = db.channel('live:$me')
    ..onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      callback: (_) => ref.invalidate(inboxProvider),
    )
    ..onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'notifications',
      filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'recipient_id', value: me),
      callback: (change) {
        ref.invalidate(notificationsProvider);
        if ((change.newRecord['kind'] as String?)?.startsWith('connection_') ?? false) ref.invalidate(connectionsProvider);
      },
    )
    ..subscribe();
  ref.onDispose(() => db.removeChannel(channel));
});
