import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/onboarding_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/connect/connect_screen.dart';
import '../features/events/event_screen.dart';
import '../features/events/explore_screen.dart';
import '../features/events/home_screen.dart';
import '../features/organizer/scanner_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/tickets/tickets_screen.dart';
import 'supabase.dart';
import 'widgets/adaptive_scaffold.dart';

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
      final signedIn = auth.currentSession != null;
      final atAuth = state.matchedLocation.startsWith('/sign-in');
      if (!signedIn && !atAuth) return '/sign-in';
      if (signedIn && atAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/e/:id', builder: (_, s) => EventScreen(eventId: s.pathParameters['id']!)),
      GoRoute(path: '/scan/:eventId', builder: (_, s) => ScannerScreen(eventId: s.pathParameters['eventId']!)),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, s) => ExploreScreen(initialQuery: s.uri.queryParameters['q']))]),
          StatefulShellBranch(routes: [GoRoute(path: '/tickets', builder: (_, _) => const TicketsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/connect', builder: (_, _) => const ConnectScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      destinations: _destinations,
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
