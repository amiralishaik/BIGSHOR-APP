import 'package:bigshor/features/events/event_screen.dart';
import 'package:bigshor/features/events/home_screen.dart';
import 'package:bigshor/features/events/organizer_page_screen.dart';
import 'package:bigshor/features/help/going_out_screens.dart';
import 'package:bigshor/features/notifications/notifications_screen.dart';
import 'package:bigshor/features/organizer/host_event_pages.dart';
import 'package:bigshor/features/organizer/host_planning.dart';
import 'package:bigshor/features/profile/my_pages.dart';
import 'package:bigshor/features/tools/going_out_tools.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

typedef _Repos = ({FakeCommunityRepository community, FakeOrganizerRepository host});

Future<_Repos> _pump(WidgetTester t, Widget child, {double width = 400, double height = 2600, double textScale = 1, bool dark = false, bool full = true, List<Map<String, dynamic>>? tickets, Duration startsIn = const Duration(days: 9)}) async {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final r = (community: FakeCommunityRepository(full: full), host: FakeOrganizerRepository());
  await t.pumpWidget(ProviderScope(
    overrides: signedIn(FakeEventRepository([sampleEvent(startsIn: startsIn), ...sampleEvents().skip(1)]), community: r.community, host: r.host, tickets: tickets),
    child: MaterialApp.router(theme: dark ? AppTheme.dark() : AppTheme.light(), routerConfig: GoRouter(initialLocation: '/start/page', routes: [GoRoute(path: '/start', builder: (_, _) => const Text('back'), routes: [GoRoute(path: 'page', builder: (_, _) => child)]), GoRoute(path: '/:rest(.*)', builder: (_, s) => Text('at ${s.uri}'))])),
  ));
  await t.pumpAndSettle();
  return r;
}

void main() {
  // Nothing may overflow on a small phone with large text, and every button needs a name.
  final screens = <String, Widget>{
    'tools': const ToolsScreen(),
    'packing': const PackingScreen(),
    'packing list': const PackingListScreen(slug: 'concerts'),
    'when to leave': const LeaveScreen(),
    'evening budget': const EveningBudgetScreen(),
    'split': const SplitScreen(),
    'cards': const CardsScreen(),
    'calendar': const MyCalendarScreen(),
    'emergency card': const EmergencyCardScreen(),
    'guides': const GuidesScreen(),
    'one guide': const GuideScreen(id: 'first-event-alone'),
    'cities': const CityGuidesScreen(),
    'what if': const WhatIfScreen(),
    'contact': const ContactScreen(),
    'organizer page': const OrganizerPageScreen(organizer: 'o1'),
    'following': const FollowingScreen(),
    'interests': const InterestsScreen(),
    'numbers': const MyNumbersScreen(),
    'notification settings': const NotificationSettingsScreen(),
    'download': const DownloadDataScreen(),
    'more about you': const EditExtrasScreen(),
    'sales': const EventStatsScreen(eventId: 'live'),
    'guest list': const GuestListScreen(eventId: 'live'),
    'good to know': const GoodToKnowScreen(eventId: 'live'),
    'questions': const FaqEditorScreen(eventId: 'live'),
    'polls': const HostPollsScreen(eventId: 'live'),
    'posts': const HostPostsScreen(eventId: 'live'),
    'review replies': const HostReviewsScreen(eventId: 'live'),
    'poster': const PosterScreen(eventId: 'live'),
    'run sheet': const RunSheetScreen(),
    'event budget': const EventBudgetScreen(),
    'room size': const RoomSizeScreen(),
    'checks': const HostChecksScreen(),
    'letters': const LettersScreen(),
    'roles': const RolesScreen(),
    'team': const TeamScreen(organizerId: 'o1'),
  };
  for (final MapEntry(:key, :value) in screens.entries) {
    testWidgets('$key fits a small phone with 1.6x text in dark mode', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, value, width: 340, height: 3200, textScale: 1.6, dark: true);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
    testWidgets('$key opens on a server without the new features', (t) async => _pump(t, value, full: false));
  }

  testWidgets('home: message from the team, picks with a reason', (t) async {
    await _pump(t, const HomeScreen());
    expect(find.textContaining('New year, new people'), findsOneWidget);
    expect(find.textContaining('Matches your interests'), findsWidgets);
  });

  testWidgets('event page: people going, the feed, likes and a poll vote', (t) async {
    final r = await _pump(t, const EventScreen(eventId: 'e1'));
    expect(r.community.calls, contains('view e1'));
    expect(find.textContaining('128'), findsWidgets);
    await t.tap(find.widgetWithText(Tab, 'Feed'));
    await t.pumpAndSettle();
    expect(find.text('Pinned'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    await t.tap(find.text('7 pm'));
    await t.pumpAndSettle();
    expect(r.community.calls, contains('vote o2'));
    expect(find.textContaining('70%'), findsOneWidget);
  });

  testWidgets('polls: an idea opens filled in and needs two different answers', (t) async {
    final r = await _pump(t, const HostPollsScreen(eventId: 'live'));
    await t.tap(find.text('New poll'));
    await t.pumpAndSettle();
    final open = find.widgetWithText(FilledButton, 'Open the poll');
    await t.enterText(find.widgetWithText(TextField, 'Question'), 'Red or blue?');
    await t.enterText(find.widgetWithText(TextField, 'Answer 1'), 'Red');
    await t.enterText(find.widgetWithText(TextField, 'Answer 2'), 'Red');
    await t.pump();
    expect(t.widget<FilledButton>(open).onPressed, isNull);
    await t.enterText(find.widgetWithText(TextField, 'Answer 2'), 'Blue');
    await t.pump();
    await t.tap(open);
    await t.pumpAndSettle();
    expect(r.community.calls, contains('poll Red or blue? Red/Blue closes'));
  });

  testWidgets('common questions: a template can\'t be saved with its blanks', (t) async {
    final r = await _pump(t, const FaqEditorScreen(eventId: 'live'), height: 3200);
    await t.tap(find.text('Is there parking?'));
    await t.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(t.widget<FilledButton>(save).onPressed, isNull);
    await t.enterText(find.widgetWithText(TextField, 'Answer'), 'Yes, behind the hall.');
    await t.pump();
    await t.tap(save);
    await t.pumpAndSettle();
    expect(r.host.calls, contains('faq null Is there parking?=Yes, behind the hall.'));
  });

  testWidgets('guest list: find a name, and who isn\'t here yet', (t) async {
    await _pump(t, const GuestListScreen(eventId: 'live'));
    expect(find.text('1 of 2 are here'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, 'Not here yet'));
    await t.pumpAndSettle();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Asha Rao'), findsNothing);
    await t.enterText(find.byType(TextField), 'zz');
    await t.pumpAndSettle();
    expect(find.text('Nobody matches that.'), findsOneWidget);
  });

  testWidgets('good to know saves what was typed and leaves the rest empty', (t) async {
    final r = await _pump(t, const GoodToKnowScreen(eventId: 'live'));
    await t.enterText(find.widgetWithText(TextField, 'Dress code'), 'Something warm');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(r.host.lastValues, containsPair('dress_code', 'Something warm'));
    expect(r.host.lastValues, containsPair('min_age', 18));
    expect(r.host.lastValues, containsPair('food', null));
  });

  testWidgets('reviews: the one without an answer comes first, and blanks don\'t go out', (t) async {
    final r = await _pump(t, const HostReviewsScreen(eventId: 'live'));
    expect(t.getTopLeft(find.textContaining('Ravi')).dy, lessThan(t.getTopLeft(find.textContaining('Asha,')).dy));
    await t.tap(find.textContaining('Ravi'));
    await t.pumpAndSettle();
    await t.tap(find.text('An empty page'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Sorry, Ravi. We will turn it down.');
    await t.pump();
    await t.tap(find.text('Publish reply'));
    await t.pumpAndSettle();
    expect(r.host.calls, contains('reply r2 Sorry, Ravi. We will turn it down.'));
  });

  testWidgets('team: the owner adds and removes people, but not themselves', (t) async {
    final r = await _pump(t, const TeamScreen(organizerId: 'o1'));
    expect(find.byIcon(Icons.person_remove_outlined), findsOneWidget);
    await t.tap(find.text('Add someone'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '@Meera');
    await t.pump();
    await t.tap(find.text('Add to the team'));
    await t.pumpAndSettle();
    expect(r.host.calls, contains('add meera scanner'));
    await t.tap(find.byTooltip('Remove Asha Rao'));
    await t.pumpAndSettle();
    await t.tap(find.text('Remove'));
    await t.pumpAndSettle();
    expect(r.host.calls, contains('remove u2'));
  });

  testWidgets('notifications are cleared after a question', (t) async {
    final r = await _pump(t, const NotificationsScreen());
    await t.tap(find.byTooltip('Clear notifications'));
    await t.pumpAndSettle();
    expect(r.community.calls.where((c) => c.startsWith('clear')), isEmpty);
    await t.tap(find.text('Clear'));
    await t.pumpAndSettle();
    expect(r.community.calls, contains('clear n1,n2'));
  });

  testWidgets('interests are saved together', (t) async {
    final r = await _pump(t, const InterestsScreen());
    await t.tap(find.text('Hiking'));
    await t.pump();
    await t.tap(find.byType(FilledButton));
    await t.pumpAndSettle();
    expect(r.community.calls, contains('interests 1,2'));
  });
}
