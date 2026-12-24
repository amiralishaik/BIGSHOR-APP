import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor/features/connect/connect_screen.dart';
import 'package:bigshor/features/events/checkout_sheet.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor/features/events/event_screen.dart';
import 'package:bigshor/features/events/explore_screen.dart';
import 'package:bigshor/features/events/home_screen.dart';
import 'package:bigshor/features/events/saved_screen.dart';
import 'package:bigshor/features/notifications/notifications_screen.dart';
import 'package:bigshor/features/profile/profile_screen.dart';
import 'package:bigshor/features/profile/profile_sections.dart';
import 'package:bigshor/features/profile/settings_screen.dart';
import 'package:bigshor/features/tickets/orders_screen.dart';
import 'package:bigshor/features/tickets/tickets_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<FakeEventRepository> _pump(WidgetTester t, Widget child, {List<EventSummary>? events, List<Map<String, dynamic>>? tickets, double textScale = 1, bool dark = false, double height = 1800}) async {
  t.view.physicalSize = Size(400, height);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final repo = FakeEventRepository(events ?? sampleEvents());
  final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => child)]);
  await t.pumpWidget(ProviderScope(
    overrides: signedIn(repo, tickets: tickets),
    child: MaterialApp.router(theme: dark ? AppTheme.dark() : AppTheme.light(), routerConfig: router),
  ));
  await t.pumpAndSettle();
  return repo;
}

Future<void> _tab(WidgetTester t, String name) async {
  await t.tap(find.widgetWithText(Tab, name));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('event page: agenda, speakers, refunds and that you\'re going', (t) async {
    await _pump(t, const EventScreen(eventId: 'e1'));
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Nila Menon'), findsWidgets);
    expect(find.textContaining('Full refund up to 7 days'), findsOneWidget);
    expect(find.text('You\'re going'), findsOneWidget);
    expect(find.text('My tickets'), findsOneWidget);
    expect(find.text('Reviews'), findsNothing); // not before it's over
  });

  testWidgets('event page: ticket types say how many are left and stop at the limit', (t) async {
    await _pump(t, const EventScreen(eventId: 'e1'), tickets: const []);
    await _tab(t, 'Tickets');
    expect(find.text('₹1,499 · Only 4 left'), findsOneWidget);
    expect(find.text('₹299 · Sold out'), findsOneWidget);
    final add = find.byTooltip('Add one Front row');
    for (var i = 0; i < 4; i++) {
      await t.tap(add);
      await t.pump();
    }
    expect(find.text('4 is the most for one order'), findsOneWidget);
    expect(t.widget<IconButton>(find.ancestor(of: find.byIcon(Icons.add_circle_outline).last, matching: find.byType(IconButton))).onPressed, isNull);
    expect(find.text('Continue · ₹5,996'), findsOneWidget);
  });

  testWidgets('event page: a cancelled event says so and can\'t be booked', (t) async {
    await _pump(t, const EventScreen(eventId: 'x'), events: [sampleEvent(id: 'x', status: 'cancelled')], tickets: const []);
    expect(find.textContaining('Heavy rain is forecast.'), findsOneWidget);
    expect(find.text('Book'), findsNothing);
  });

  testWidgets('event page: an ended event shows reviews', (t) async {
    await _pump(t, const EventScreen(eventId: 'x'), events: [sampleEvent(id: 'x', startsIn: const Duration(days: -3))], tickets: const []);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('This event has ended'), findsOneWidget);
    expect(find.text('Write a review'), findsNothing); // didn't go
  });

  testWidgets('event page: people show where you stand with them, and not yourself', (t) async {
    await _pump(t, const EventScreen(eventId: 'e1'));
    await _tab(t, 'People');
    expect(find.text('Message'), findsOneWidget); // Asha, connected
    expect(find.text('Pending'), findsOneWidget); // Ravi, asked
    expect(find.text('Connect'), findsOneWidget); // Meera
    expect(find.text('Amir Ali'), findsNothing);
  });

  testWidgets('event page: a switch that fails to save goes back', (t) async {
    final repo = await _pump(t, const EventScreen(eventId: 'e1'));
    await _tab(t, 'People');
    repo.failWrites = true;
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(t.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  });

  testWidgets('event page: feed has announcements, times and a private name', (t) async {
    await _pump(t, const EventScreen(eventId: 'e1'));
    await _tab(t, 'Feed');
    expect(find.text('Doors open at 6'), findsOneWidget);
    expect(find.textContaining('20 min ago', findRichText: true), findsOneWidget);
    expect(find.textContaining('Attendee', findRichText: true), findsOneWidget);
  });

  testWidgets('saving an event rolls back when it fails', (t) async {
    final repo = await _pump(t, const EventScreen(eventId: 'e1'));
    await t.tap(find.byTooltip('Save event'));
    await t.pumpAndSettle();
    expect(repo.saved, contains('e1'));
    repo.failWrites = true;
    await t.tap(find.byTooltip('Remove from saved'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
  });

  testWidgets('saved events', (t) async {
    await _pump(t, const SavedScreen());
    expect(find.text('Founders Mixer'), findsOneWidget);
    await t.tap(find.byTooltip('Remove from saved'));
    await t.pumpAndSettle();
    expect(find.text('Nothing saved yet'), findsOneWidget);
  });

  testWidgets('explore filters by price and offers a way back from no results', (t) async {
    await _pump(t, const ExploreScreen(), height: 5000);
    expect(find.text('Monsoon Beats Live'), findsOneWidget);
    await t.ensureVisible(find.widgetWithText(FilterChip, 'Free'));
    await t.tap(find.widgetWithText(FilterChip, 'Free'));
    await t.pumpAndSettle();
    expect(find.text('Founders Mixer'), findsOneWidget);
    expect(find.text('Monsoon Beats Live'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text('No matching events'), findsOneWidget);
    await t.tap(find.text('Show all events'));
    await t.pumpAndSettle();
    expect(find.text('Monsoon Beats Live'), findsOneWidget);
  });

  testWidgets('home lets you look at another city', (t) async {
    await _pump(t, const HomeScreen(), events: [sampleEvent(featured: true)]);
    expect(find.byTooltip('Choose a city'), findsOneWidget);
    await t.tap(find.byTooltip('Choose a city'));
    await t.pumpAndSettle();
    await t.tap(find.text('All cities'));
    await t.pumpAndSettle();
    expect(find.text('All cities'), findsOneWidget);
  });

  testWidgets('checkout: closing gives the seats back', (t) async {
    final e = sampleEvent();
    final repo = await _pump(t, Scaffold(body: SingleChildScrollView(child: CheckoutSheet(event: e, selection: const Selection({'t1': 2})))));
    await t.tap(find.text('Reserve · ₹998'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Pay ₹1,021.54'), findsOneWidget);
    expect(find.text('GST on fee'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(repo.released, ['order1']);
  });

  testWidgets('checkout: when the hold runs out, Pay becomes Reserve again', (t) async {
    await _pump(t, Scaffold(body: SingleChildScrollView(child: CheckoutSheet(event: sampleEvent(), selection: const Selection({'t1': 2})))));
    await t.tap(find.text('Reserve · ₹998'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(minutes: 11));
    expect(find.text('Reserve again'), findsOneWidget);
    expect(find.textContaining('Pay ₹'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('tickets: numbered in a booking, and usable offline', (t) async {
    await _pump(t, const TicketsScreen(), tickets: [
      sampleTicket('1a2b0000-0000-0000-0000-000000003c4d', cached: true),
      sampleTicket('2a2b0000-0000-0000-0000-000000003c4e', cached: true),
    ]);
    expect(find.text('General · 1 of 2'), findsOneWidget);
    expect(find.text('General · 2 of 2'), findsOneWidget);
    expect(find.textContaining('saved on this phone'), findsOneWidget);
  });

  testWidgets('tickets: cancelling first shows what comes back', (t) async {
    await _pump(t, const TicketsScreen(), tickets: [sampleTicket('1a2b0000-0000-0000-0000-000000003c4d', event: sampleEvent(startsIn: const Duration(days: 3)))]);
    await t.tap(find.text('Show QR'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Cancel booking'));
    await t.tap(find.text('Cancel booking'));
    await t.pumpAndSettle();
    expect(find.textContaining('You get back ₹499 (50% of the ticket price)'), findsOneWidget);
  });

  testWidgets('orders show the refund', (t) async {
    await _pump(t, const OrdersScreen());
    await t.tap(find.text('Monsoon Beats Live'));
    await t.pumpAndSettle();
    expect(find.text('Refund ₹499'), findsOneWidget);
    expect(find.text('Order ABCDEF12'), findsOneWidget);
  });

  testWidgets('connect lists chats with unread counts', (t) async {
    await _pump(t, const ConnectScreen());
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('See you at the door?'), findsOneWidget);
    expect(find.widgetWithText(Badge, '2'), findsOneWidget);
    expect(find.byTooltip('Withdraw request'), findsOneWidget);
  });

  testWidgets('settings: theme choice sticks and deleting needs the username', (t) async {
    await _pump(t, const SettingsScreen(), height: 4000);
    await t.tap(find.text('Dark'));
    await t.pumpAndSettle();
    expect(t.widget<SegmentedButton<ThemeMode>>(find.byType(SegmentedButton<ThemeMode>)).selected, {ThemeMode.dark});
    await t.tap(find.text('Delete account'));
    await t.pumpAndSettle();
    FilledButton button() => t.widget<FilledButton>(find.byType(FilledButton));
    expect(button().onPressed, isNull);
    await t.enterText(find.byType(TextField), 'amiralishaik');
    await t.pump();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('tab badge', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: AdaptiveScaffold(selectedIndex: 0, onSelect: (_) {}, body: const SizedBox(), destinations: const [
        AdaptiveDestination(icon: Icons.home, selectedIcon: Icons.home, label: 'Home'),
        AdaptiveDestination(icon: Icons.people, selectedIcon: Icons.people, label: 'Connect', badge: 3),
      ]),
    ));
    expect(find.text('3'), findsOneWidget);
  });

  // An overflow or a contrast crash fails the test by itself.
  final screens = <String, Widget Function()>{
    'home': HomeScreen.new,
    'explore': ExploreScreen.new,
    'event': () => const EventScreen(eventId: 'e1'),
    'tickets': TicketsScreen.new,
    'orders': OrdersScreen.new,
    'connect': ConnectScreen.new,
    'notifications': NotificationsScreen.new,
    'profile': ProfileScreen.new,
    'work section': () => const SectionEditorScreen(kind: 'work'),
    'settings': SettingsScreen.new,
  };
  for (final MapEntry(:key, :value) in screens.entries) {
    testWidgets('$key fits with 1.6x text in dark mode', (t) => _pump(t, value(), textScale: 1.6, dark: true));
  }
}
