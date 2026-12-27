import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/onboarding_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/connect/connect_screen.dart';
import '../features/connect/inbox.dart';
import '../features/connect/my_code_screen.dart';
import '../features/connect/person_screen.dart';
import '../features/events/event_screen.dart';
import '../features/events/explore_screen.dart';
import '../features/events/home_screen.dart';
import '../features/events/organizer_page_screen.dart';
import '../features/events/saved_screen.dart';
import '../features/help/going_out_screens.dart';
import '../features/help/help_screens.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/organizer/event_editor_screen.dart';
import '../features/organizer/host_event_screen.dart';
import '../features/organizer/host_event_pages.dart';
import '../features/organizer/host_planning.dart';
import '../features/organizer/host_screen.dart';
import '../features/organizer/host_tools_screens.dart';
import '../features/organizer/scanner_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/my_pages.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/profile_sections.dart';
import '../features/profile/profile_tools.dart';
import '../features/profile/settings_screen.dart';
import '../features/tickets/orders_screen.dart';
import '../features/tickets/tickets_screen.dart';
import '../features/tools/going_out_tools.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_localization/words.dart';

/// Five tabs: Home, Explore, Tickets, Connect, Profile. Event pages open on top of the current tab.
/// Deep links: `/e/<event-id>` opens an event (bigshor.com/e/... on the web maps here).
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  final refresh = _StreamListenable(auth.onAuthStateChange);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: ref.read(startTabProvider).path,
    refreshListenable: refresh,
    redirect: (context, state) {
      return authRedirect(signedIn: auth.currentSession != null, uri: state.uri);
    },
    errorBuilder: (_, _) => const _NotFound(),
    routes: [
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/saved', builder: (_, _) => const SavedScreen()),
      GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
      GoRoute(path: '/help/topic/:id', builder: (_, s) => HelpTopicScreen(topicId: s.pathParameters['id']!)),
      GoRoute(path: '/help/a/:id', builder: (_, s) => HelpArticleScreen(articleId: s.pathParameters['id']!)),
      GoRoute(path: '/help/guides', builder: (_, _) => const GuidesScreen()),
      GoRoute(path: '/help/guides/:id', builder: (_, s) => GuideScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/help/cities', builder: (_, _) => const CityGuidesScreen()),
      GoRoute(path: '/help/what-if', builder: (_, _) => const WhatIfScreen()),
      GoRoute(path: '/help/contact', builder: (_, s) => ContactScreen(topic: s.uri.queryParameters['topic'])),
      GoRoute(path: '/tools', builder: (_, _) => const ToolsScreen()),
      GoRoute(path: '/tools/packing', builder: (_, _) => const PackingScreen()),
      GoRoute(path: '/tools/packing/:slug', builder: (_, s) => PackingListScreen(slug: s.pathParameters['slug']!)),
      GoRoute(path: '/tools/leave', builder: (_, _) => const LeaveScreen()),
      GoRoute(path: '/tools/budget', builder: (_, _) => const EveningBudgetScreen()),
      GoRoute(path: '/tools/split', builder: (_, _) => const SplitScreen()),
      GoRoute(path: '/tools/cards', builder: (_, _) => const CardsScreen()),
      GoRoute(path: '/tools/calendar', builder: (_, _) => const MyCalendarScreen()),
      GoRoute(path: '/tools/emergency', builder: (_, _) => const EmergencyCardScreen()),
      GoRoute(path: '/following', builder: (_, _) => const FollowingScreen()),
      GoRoute(path: '/o/:id', builder: (_, s) => OrganizerPageScreen(organizer: s.pathParameters['id']!)),
      GoRoute(path: '/profile/interests', builder: (_, _) => const InterestsScreen()),
      GoRoute(path: '/profile/numbers', builder: (_, _) => const MyNumbersScreen()),
      GoRoute(path: '/profile/more', builder: (_, _) => const EditExtrasScreen()),
      GoRoute(path: '/settings/notifications', builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: '/settings/data', builder: (_, _) => const DownloadDataScreen()),
      GoRoute(path: '/guidelines', builder: (_, _) => const GuidelinesScreen()),
      GoRoute(path: '/safety', builder: (_, _) => const SafetyScreen()),
      GoRoute(path: '/glossary', builder: (_, _) => const GlossaryScreen()),
      GoRoute(path: '/your-data', builder: (_, _) => const YourDataScreen()),
      GoRoute(path: '/whats-new', builder: (_, _) => const WhatsNewScreen()),
      GoRoute(path: '/settings/blocked', builder: (_, _) => const BlockedScreen()),
      GoRoute(path: '/host', builder: (_, _) => const HostScreen()),
      GoRoute(path: '/host/new', builder: (_, s) => EventEditorScreen(organizerId: s.uri.queryParameters['org'], copyOf: s.uri.queryParameters['copy'])),
      GoRoute(path: '/host/edit/:id', builder: (_, s) => EventEditorScreen(eventId: s.pathParameters['id'])),
      GoRoute(path: '/host/event/:id', builder: (_, s) => HostEventScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/stats', builder: (_, s) => EventStatsScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/guests', builder: (_, s) => GuestListScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/details', builder: (_, s) => GoodToKnowScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/faqs', builder: (_, s) => FaqEditorScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/polls', builder: (_, s) => HostPollsScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/posts', builder: (_, s) => HostPostsScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/reviews', builder: (_, s) => HostReviewsScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/poster', builder: (_, s) => PosterScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/host/event/:id/checks', builder: (_, s) => HostChecksScreen(eventId: s.pathParameters['id'])),
      GoRoute(path: '/host/team/:id', builder: (_, s) => TeamScreen(organizerId: s.pathParameters['id']!)),
      GoRoute(path: '/host/run-sheet', builder: (_, _) => const RunSheetScreen()),
      GoRoute(path: '/host/budget', builder: (_, _) => const EventBudgetScreen()),
      GoRoute(path: '/host/room', builder: (_, _) => const RoomSizeScreen()),
      GoRoute(path: '/host/checks', builder: (_, _) => const HostChecksScreen()),
      GoRoute(path: '/host/roles', builder: (_, _) => const RolesScreen()),
      GoRoute(path: '/host/letters', builder: (_, _) => const LettersScreen()),
      GoRoute(path: '/host/payout', builder: (_, _) => const PayoutScreen()),
      GoRoute(path: '/host/door', builder: (_, _) => const DoorPlannerScreen()),
      GoRoute(
        path: '/host/checklist',
        builder: (_, s) => switch (s.uri.queryParameters['event']) { null => const ChecklistScreen(), final id => EventChecklistScreen(eventId: id) },
      ),
      GoRoute(path: '/my-code', builder: (_, _) => const MyCodeScreen()),
      GoRoute(path: '/scan-code', builder: (_, _) => const ScanCodeScreen()),
      GoRoute(path: '/profile/preview', builder: (_, _) => const ProfilePreviewScreen()),
      GoRoute(path: '/profile/edit', builder: (_, _) => const EditProfileScreen()),
      GoRoute(
        path: '/profile/section/:kind',
        redirect: (_, s) => sectionLabels.containsKey(s.pathParameters['kind']) ? null : '/profile',
        builder: (_, s) => SectionEditorScreen(kind: s.pathParameters['kind']!),
      ),
      GoRoute(path: '/p/:id', builder: (_, s) => PersonScreen(personId: s.pathParameters['id']!, eventId: s.uri.queryParameters['event'])),
      GoRoute(path: '/e/:id', builder: (_, s) => EventScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/scan/:eventId', builder: (_, s) => ScannerScreen(eventId: s.pathParameters['eventId']!)),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, s) => ExploreScreen(initialQuery: s.uri.queryParameters['q'], initialCategory: s.uri.queryParameters['c'], initialShow: s.uri.queryParameters['show']))]),
          StatefulShellBranch(routes: [GoRoute(path: '/tickets', builder: (_, _) => const TicketsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/connect', builder: (_, _) => const ConnectScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

/// Pages anyone can read without signing in.
bool isPublicPath(String path) => const ['/help', '/guidelines', '/safety', '/glossary', '/your-data'].any((p) => path == p || path.startsWith('$p/'));

/// Where to send someone who isn't signed in, or just did. Null means stay.
/// The page they were opening is kept in `from`, so a shared event link survives signing in.
String? authRedirect({required bool signedIn, required Uri uri}) {
  final atAuth = uri.path == '/sign-in';
  if (!signedIn) {
    // Help and safety pages open without an account, because not being able to sign in is a reason to need them.
    if (atAuth || isPublicPath(uri.path)) return null;
    final here = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    return here == '/home' || here == '/' || here.isEmpty ? '/sign-in' : '/sign-in?from=${Uri.encodeQueryComponent(here)}';
  }
  if (!atAuth) return null;
  final from = uri.queryParameters['from'];
  // Only pages inside the app: "//evil.com" and "https://..." are not.
  return from != null && from.startsWith('/') && !from.startsWith('//') && !from.startsWith('/sign-in') ? from : '/home';
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.explore_off_outlined,
          title: words.routerThatPageDoesntExist,
          message: words.routerTheLinkMayBeOld,
          actionLabel: words.routerGoToHome,
          onAction: () => context.go('/home'),
        ),
      );
}

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(liveUpdatesProvider);
    // New accounts finish their profile before using the app.
    final profile = ref.watch(myProfileProvider);
    if (profile.hasValue && profile.value == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/onboarding');
      });
    }
    return AdaptiveScaffold(
      selectedIndex: shell.currentIndex,
      onSelect: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: [
        for (final d in _destinations)
          d.icon == Icons.people_outline_rounded ? AdaptiveDestination(icon: d.icon, selectedIcon: d.selectedIcon, label: d.label, badge: ref.watch(connectBadgeProvider)) : d,
      ],
      body: shell,
    );
  }
}

List<AdaptiveDestination> get _destinations => [
  AdaptiveDestination(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: words.routerHome),
  AdaptiveDestination(icon: Icons.search_rounded, selectedIcon: Icons.search_rounded, label: words.routerExplore),
  AdaptiveDestination(icon: Icons.confirmation_number_outlined, selectedIcon: Icons.confirmation_number_rounded, label: words.routerTickets),
  AdaptiveDestination(icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, label: words.routerConnect),
  AdaptiveDestination(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: words.routerProfile),
];

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
