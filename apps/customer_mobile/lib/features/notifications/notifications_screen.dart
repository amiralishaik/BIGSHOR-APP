import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref.watch(supabaseProvider).from('notifications').select('id, kind, payload, read_at, created_at').order('created_at', ascending: false).limit(100);
});

final unreadNotificationsProvider = Provider<int>((ref) => ref.watch(notificationsProvider).value?.where((n) => n['read_at'] == null).length ?? 0);

/// What a notification says and where it leads. The kinds are the ones the database writes.
({IconData icon, String title, String? body, String? route}) describeNotification(String kind, Map<String, dynamic> p) {
  final event = p['event_id'] as String?;
  final eventRoute = event == null ? null : '/e/$event';
  final eventTitle = (p['title'] as String?) ?? 'your event';
  final name = (p['name'] as String?) ?? 'Someone';
  return switch (kind) {
    'booking_confirmed' => (icon: Icons.confirmation_number_rounded, title: 'Booking confirmed', body: 'Your tickets are ready.', route: '/tickets'),
    'event_cancelled' => (icon: Icons.event_busy_rounded, title: '$eventTitle was cancelled', body: 'You get a full refund automatically. ${p['reason'] ?? ''}'.trim(), route: '/orders'),
    'event_updated' => (
      icon: Icons.update_rounded,
      title: '$eventTitle has changed',
      body: [
        if (p['time_changed'] == true && p['starts_at'] != null) 'New time: ${formatEventDate(DateTime.parse(p['starts_at'] as String))}.',
        if (p['place_changed'] == true) 'The place has changed.',
      ].join(' '),
      route: eventRoute,
    ),
    'announcement' => (icon: Icons.campaign_rounded, title: eventTitle, body: p['body'] as String?, route: eventRoute),
    'refund_processed' => (
      icon: Icons.currency_rupee_rounded,
      title: 'Refund sent',
      body: '${formatPaise((p['amount_paise'] as int?) ?? 0, freeLabel: false)} is on its way to you.',
      route: '/orders',
    ),
    'connection_request' => (icon: Icons.person_add_alt_rounded, title: '$name wants to connect', body: null, route: '/connect'),
    'connection_accepted' => (icon: Icons.people_rounded, title: '$name accepted your request', body: 'You can message each other now.', route: '/connect'),
    'organizer_verified' => (icon: Icons.verified_rounded, title: 'Your organizer page is verified', body: 'Payouts are on.', route: '/host'),
    'organizer_rejected' => (icon: Icons.error_outline_rounded, title: 'Your organizer details need a fix', body: p['note'] as String?, route: '/host'),
    'event_approved' => (icon: Icons.check_circle_rounded, title: '$eventTitle is live', body: null, route: eventRoute),
    'event_changes_requested' => (
      icon: Icons.error_outline_rounded,
      title: '$eventTitle needs changes',
      body: (p['note'] ?? p['reason']) as String?,
      route: event == null ? '/host' : '/host/event/$event',
    ),
    'question_asked' => (icon: Icons.help_outline_rounded, title: 'New question about $eventTitle', body: p['body'] as String?, route: event == null ? '/host' : '/host/event/$event'),
    'question_answered' => (icon: Icons.question_answer_outlined, title: 'Your question about $eventTitle was answered', body: p['body'] as String?, route: eventRoute),
    'organizer_new_event' => (icon: Icons.celebration_rounded, title: 'New event: $eventTitle', body: 'From an organizer you follow.', route: eventRoute),
    _ => (icon: Icons.notifications_rounded, title: (p['title'] as String?) ?? 'News from BIGSHOR', body: p['body'] as String?, route: eventRoute),
  };
}

/// The groups people filter by. Everything that isn't about people or hosting is about their events.
String notificationGroup(String kind) => switch (kind) {
  'connection_request' || 'connection_accepted' => 'People',
  'organizer_verified' || 'organizer_rejected' || 'event_approved' || 'event_changes_requested' || 'question_asked' => 'Hosting',
  _ => 'Events',
};

/// The heading a notification sits under: Today, Yesterday, This week or Earlier.
String notificationDay(DateTime at, {DateTime? now}) {
  final n = now ?? DateTime.now(), local = at.toLocal();
  final days = DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  return days <= 0
      ? 'Today'
      : days == 1
      ? 'Yesterday'
      : days < 7
      ? 'This week'
      : 'Earlier';
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// What was unread when the screen opened stays highlighted while you look at it.
  final _fresh = <String>{};
  String? _group;

  Future<void> _markRead(List<Map<String, dynamic>> list) async {
    final unread = [
      for (final n in list)
        if (n['read_at'] == null) n['id'] as String,
    ];
    if (unread.isEmpty || _fresh.containsAll(unread)) return;
    _fresh.addAll(unread);
    try {
      await ref.read(supabaseProvider).from('notifications').update({'read_at': DateTime.now().toUtc().toIso8601String()}).inFilter('id', unread);
      if (mounted) ref.invalidate(notificationsProvider);
    } catch (_) {
      _fresh.removeAll(unread); // still unread; try again next time
    }
  }

  void _open(String route) {
    // Tabs are switched to; pages open on top.
    if (route == '/tickets' || route == '/connect') return context.go(route);
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(notificationsProvider);
    if (value.hasValue) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _markRead(value.value!) : null);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: AsyncView(
          value: value,
          onRetry: () => ref.invalidate(notificationsProvider),
          isEmpty: (l) => l.isEmpty,
          empty: const EmptyState(icon: Icons.notifications_none_rounded, title: 'You\'re all caught up', message: 'Bookings, event changes and connection requests show up here.'),
          builder: (all) {
            final groups = {for (final n in all) notificationGroup(n['kind'] as String)};
            final list = _group == null ? all : all.where((n) => notificationGroup(n['kind'] as String) == _group).toList();
            String day(int i) => notificationDay(DateTime.parse(list[i]['created_at'] as String));
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
              itemCount: list.length + 1,
              itemBuilder: (_, index) {
                if (index == 0) {
                  if (groups.length < 2) return const SizedBox.shrink();
                  return ContentWidth(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                      child: Wrap(
                        spacing: BsSpace.sm,
                        children: [for (final g in groups) FilterChip(label: Text(g), selected: _group == g, onSelected: (on) => setState(() => _group = on ? g : null))],
                      ),
                    ),
                  );
                }
                final i = index - 1;
                final n = list[i];
                final d = describeNotification(n['kind'] as String, (n['payload'] as Map?)?.cast<String, dynamic>() ?? const {});
                final fresh = n['read_at'] == null || _fresh.contains(n['id']);
                final when = timeAgo(DateTime.parse(n['created_at'] as String));
                final tile = ListTile(
                  tileColor: fresh ? scheme.primaryContainer.withValues(alpha: 0.5) : null,
                  leading: Icon(d.icon, color: scheme.primary),
                  title: Text(d.title),
                  subtitle: Text([if ((d.body ?? '').isNotEmpty) d.body!, when].join('\n')),
                  trailing: d.route == null ? null : const Icon(Icons.chevron_right_rounded),
                  onTap: d.route == null ? null : () => _open(d.route!),
                );
                return ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (i == 0 || day(i) != day(i - 1)) SectionTitle(day(i), padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.sm)),
                      tile,
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
