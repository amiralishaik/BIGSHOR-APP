import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/onboarding_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/connect/connect_screen.dart';
import '../features/connect/inbox.dart';
import '../features/connect/person_screen.dart';
import '../features/events/event_screen.dart';
import '../features/events/explore_screen.dart';
import '../features/events/home_screen.dart';
import '../features/events/saved_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/organizer/scanner_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/profile_sections.dart';
import '../features/profile/settings_screen.dart';
import '../features/tickets/orders_screen.dart';
import '../features/tickets/tickets_screen.dart';
import 'supabase.dart';
import 'widgets/adaptive_scaffold.dart';
import 'widgets/async_view.dart';

/// Five tabs: Home, Explore, Tickets, Connect, Profile. Event pages open on top of the current tab.
/// Deep links: `/e/<event-id>` opens an event (bigshor.com/e/... on the web maps here).
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  final refresh = _StreamListenable(auth.onAuthStateChange);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/home',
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
      GoRoute(path: '/settings/blocked', builder: (_, _) => const BlockedScreen()),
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
          StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, s) => ExploreScreen(initialQuery: s.uri.queryParameters['q'], initialCategory: s.uri.queryParameters['c']))]),
          StatefulShellBranch(routes: [GoRoute(path: '/tickets', builder: (_, _) => const TicketsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/connect', builder: (_, _) => const ConnectScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

/// Where to send someone who isn't signed in, or just did. Null means stay.
/// The page they were opening is kept in `from`, so a shared event link survives signing in.
String? authRedirect({required bool signedIn, required Uri uri}) {
  final atAuth = uri.path == '/sign-in';
  if (!signedIn) {
    if (atAuth) return null;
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
          title: 'That page doesn\'t exist',
          message: 'The link may be old or incomplete.',
          actionLabel: 'Go to Home',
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
          d.label == 'Connect' ? AdaptiveDestination(icon: d.icon, selectedIcon: d.selectedIcon, label: d.label, badge: ref.watch(connectBadgeProvider)) : d,
      ],
      body: shell,
    );
  }
}

const _destinations = [
  AdaptiveDestination(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Home'),
  AdaptiveDestination(icon: Icons.search_rounded, selectedIcon: Icons.search_rounded, label: 'Explore'),
  AdaptiveDestination(icon: Icons.confirmation_number_outlined, selectedIcon: Icons.confirmation_number_rounded, label: 'Tickets'),
  AdaptiveDestination(icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, label: 'Connect'),
  AdaptiveDestination(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: 'Profile'),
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
