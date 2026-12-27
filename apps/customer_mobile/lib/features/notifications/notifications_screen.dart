import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/words.dart';
import '../events/community_repository.dart' show communityProvider;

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
  final eventTitle = (p['title'] as String?) ?? words.notificationsYourEvent;
  final name = (p['name'] as String?) ?? words.notificationsSomeone;
  return switch (kind) {
    'booking_confirmed' => (icon: Icons.confirmation_number_rounded, title: words.notificationsBookingConfirmed, body: words.notificationsYourTicketsAreReady, route: '/tickets'),
    'event_cancelled' => (icon: Icons.event_busy_rounded, title: words.notificationsWasCancelled(eventTitle), body: words.notificationsYouGetAFullRefund(p['reason'] ?? '').trim(), route: '/orders'),
    'event_updated' => (
      icon: Icons.update_rounded,
      title: words.notificationsHasChanged(eventTitle),
      body: [
        if (p['time_changed'] == true && p['starts_at'] != null) words.notificationsNewTime(formatEventDate(DateTime.parse(p['starts_at'] as String))),
        if (p['place_changed'] == true) words.notificationsThePlaceHasChanged,
      ].join(' '),
      route: eventRoute,
    ),
    'announcement' => (icon: Icons.campaign_rounded, title: eventTitle, body: p['body'] as String?, route: eventRoute),
    'refund_processed' => (
      icon: Icons.currency_rupee_rounded,
      title: words.notificationsRefundSent,
      body: words.notificationsIsOnItsWayTo(formatPaise((p['amount_paise'] as int?) ?? 0, freeLabel: false)),
      route: '/orders',
    ),
    'connection_request' => (icon: Icons.person_add_alt_rounded, title: words.notificationsWantsToConnect(name), body: null, route: '/connect'),
    'connection_accepted' => (icon: Icons.people_rounded, title: words.notificationsAcceptedYourRequest(name), body: words.notificationsYouCanMessageEachOther, route: '/connect'),
    'organizer_verified' => (icon: Icons.verified_rounded, title: words.notificationsYourOrganizerPageIsVerified, body: words.notificationsPayoutsAreOn, route: '/host'),
    'organizer_rejected' => (icon: Icons.error_outline_rounded, title: words.notificationsYourOrganizerDetailsNeedA, body: p['note'] as String?, route: '/host'),
    'event_approved' => (icon: Icons.check_circle_rounded, title: words.notificationsIsLive(eventTitle), body: null, route: eventRoute),
    'event_changes_requested' => (
      icon: Icons.error_outline_rounded,
      title: words.notificationsNeedsChanges(eventTitle),
      body: (p['note'] ?? p['reason']) as String?,
      route: event == null ? '/host' : '/host/event/$event',
    ),
    'question_asked' => (icon: Icons.help_outline_rounded, title: words.notificationsNewQuestionAbout(eventTitle), body: p['body'] as String?, route: event == null ? '/host' : '/host/event/$event'),
    'question_answered' => (icon: Icons.question_answer_outlined, title: words.notificationsYourQuestionAboutWasAnswered(eventTitle), body: p['body'] as String?, route: eventRoute),
    'post_comment' => (icon: Icons.mode_comment_outlined, title: words.notificationsRepliedToYourPost(name), body: p['body'] as String?, route: eventRoute),
    'waitlist_open' => (icon: Icons.confirmation_number_outlined, title: words.notificationsATicketIsFreeFor(eventTitle), body: words.notificationsItIsntHeldForYouSo, route: eventRoute),
    'reminder_day_before' => (icon: Icons.event_rounded, title: words.notificationsIsTomorrow(eventTitle), body: words.notificationsCheckYourTicketOpensBeforeYou, route: '/tickets'),
    'reminder_soon' => (icon: Icons.schedule_rounded, title: words.notificationsStartsSoon(eventTitle), body: words.notificationsHaveYourCodeReadyAtThe, route: '/tickets'),
    'reminder_saved' => (icon: Icons.favorite_border_rounded, title: words.notificationsIsComingUp(eventTitle), body: words.notificationsYouSavedItButDontHave, route: eventRoute),
    'reminder_review' => (icon: Icons.star_outline_rounded, title: words.notificationsHowWas(eventTitle), body: words.notificationsAShortReviewHelpsTheNext, route: eventRoute),
    'review_reply' => (icon: Icons.reply_rounded, title: words.notificationsTheOrganizerRepliedToYourReview, body: p['body'] as String?, route: eventRoute),
    'support_reply' => (icon: Icons.support_agent_rounded, title: words.notificationsBIGSHORAnsweredYourQuestion, body: p['body'] as String?, route: '/help/contact'),
    'team_added' => (icon: Icons.groups_rounded, title: words.notificationsYoureOnTheTeamOf(p['organizer'] ?? ''), body: p['role'] == 'scanner' ? words.notificationsYouCanCheckTicketsAtThe : words.notificationsYouCanManageTheirEvents, route: '/host'),
    'organizer_new_event' => (icon: Icons.celebration_rounded, title: words.notificationsNewEvent(eventTitle), body: words.notificationsFromAnOrganizerYouFollow, route: eventRoute),
    _ => (icon: Icons.notifications_rounded, title: (p['title'] as String?) ?? words.notificationsNewsFromBigshor, body: p['body'] as String?, route: eventRoute),
  };
}

/// The groups people filter by. Everything that isn't about people or hosting is about their events.
String notificationGroup(String kind) => switch (kind) {
  'connection_request' || 'connection_accepted' || 'post_comment' => words.notificationsPeople,
  'organizer_verified' || 'organizer_rejected' || 'event_approved' || 'event_changes_requested' || 'question_asked' || 'team_added' => words.notificationsHosting,
  _ => words.notificationsEvents,
};

/// The heading a notification sits under: Today, Yesterday, This week or Earlier.
String notificationDay(DateTime at, {DateTime? now}) {
  final n = now ?? DateTime.now(), local = at.toLocal();
  final days = DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  return days <= 0
      ? words.notificationsToday
      : days == 1
      ? words.notificationsYesterday
      : days < 7
      ? words.notificationsThisWeek
      : words.notificationsEarlier;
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

  Future<void> _clear(List<Map<String, dynamic>> shown) async {
    final sure = await confirm(context, icon: Icons.clear_all_rounded, title: words.notificationsClearTheseNotifications, message: words.notificationsTheyAreRemovedForGoodYour, action: words.notificationsClear, cancel: words.notificationsKeepThem);
    if (!sure || !mounted) return;
    if (await runWithFeedback(context, () => ref.read(communityProvider).clearNotifications([for (final n in shown) n['id'] as String]), done: words.notificationsNotificationsCleared)) ref.invalidate(notificationsProvider);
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
    final shown = [for (final n in value.value ?? const <Map<String, dynamic>>[]) if (_group == null || notificationGroup(n['kind'] as String) == _group) n];
    return Scaffold(
      appBar: AppBar(title: Text(words.notificationsNotifications), actions: [
        if (shown.isNotEmpty) IconButton(tooltip: words.notificationsClearNotifications, icon: const Icon(Icons.clear_all_rounded), onPressed: () => _clear(shown)),
      ]),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: AsyncView(
          value: value,
          onRetry: () => ref.invalidate(notificationsProvider),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(icon: Icons.notifications_none_rounded, title: words.notificationsYoureAllCaughtUp, message: words.notificationsBookingsEventChangesAndConnection),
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
