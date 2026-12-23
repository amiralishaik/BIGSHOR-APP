import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/widgets/adaptive_scaffold.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'package:bigshor_design_system/widgets/ticket_stub.dart';
import 'package:bigshor/features/events/event_card.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor/features/events/event_repository.dart';
import 'package:bigshor/features/events/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

EventSummary _event(String id, String title, {int price = 49900}) => EventSummary(
      id: id,
      title: title,
      startsAt: DateTime.now().add(const Duration(days: 30)),
      endsAt: DateTime.now().add(const Duration(days: 30, hours: 3)),
      status: 'published',
      mode: 'in_person',
      city: 'Hyderabad',
      venueName: 'T-Hub',
      tiers: [TicketTier(id: 't$id', name: 'General', pricePaise: price, remaining: 10, maxPerOrder: 4)],
    );

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(theme: theme ?? AppTheme.light(), home: child);

const _dest = [
  AdaptiveDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
  AdaptiveDestination(icon: Icons.search, selectedIcon: Icons.search, label: 'Explore'),
];

void main() {
  test('both themes build with the Expressive button variant', () {
    for (final t in [AppTheme.light(), AppTheme.dark()]) {
      expect(t.iconButtonTheme.variant, StyleVariant.material3Expressive);
      expect(t.colorScheme.primaryContainer, isNot(t.colorScheme.primary));
    }
  });

  group('AdaptiveScaffold', () {
    Future<void> pumpAt(WidgetTester t, double width) async {
      t.view.physicalSize = Size(width, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(AdaptiveScaffold(selectedIndex: 0, onSelect: (_) {}, destinations: _dest, body: const Text('body'))));
    }

    testWidgets('phones get the floating bottom bar', (t) async {
      await pumpAt(t, 400);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('tablets get a navigation rail', (t) async {
      await pumpAt(t, 900);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  testWidgets('event card shows title and starting price', (t) async {
    await t.pumpWidget(ProviderScope(
      overrides: [currentUserIdProvider.overrideWithValue(null)],
      child: _app(Scaffold(body: SingleChildScrollView(child: EventCard(event: _event('e1', 'Founders Mixer'))))),
    ));
    expect(find.text('Founders Mixer'), findsOneWidget);
    expect(find.text('From ₹499'), findsOneWidget);
  });

  testWidgets('shape chip reports selection to accessibility', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(Scaffold(
      body: ShapeChip(shape: MaterialShapes.gem, color: Colors.indigo, icon: Icons.star, label: 'Music', selected: true, onTap: () {}),
    )));
    expect(t.getSemantics(find.byType(ShapeChip)), matchesSemantics(label: 'Music', isButton: true, isSelected: true, hasSelectedState: true, hasTapAction: true));
    handle.dispose();
  });

  test('avatar initials', () {
    expect(ShapeAvatar.initialsOf('Priya Sharma'), 'PS');
    expect(ShapeAvatar.initialsOf('  rahul '), 'R');
    expect(ShapeAvatar.initialsOf(''), '?');
  });

  testWidgets('ticket stub shows both parts', (t) async {
    await t.pumpWidget(_app(const Scaffold(body: TicketStub(top: Text('Monsoon Beats'), stub: Text('GA x 2')))));
    expect(find.text('Monsoon Beats'), findsOneWidget);
    expect(find.text('GA x 2'), findsOneWidget);
  });

  testWidgets('home shows greeting, categories, featured and the rest', (t) async {
    t.view.physicalSize = const Size(400, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final events = [for (var i = 0; i < 7; i++) _event('e$i', 'Event $i')];
    await t.pumpWidget(ProviderScope(
      overrides: [
        upcomingEventsProvider.overrideWith((ref) async => events),
        currentUserIdProvider.overrideWithValue(null),
        latestNewsProvider.overrideWith((ref) async => const []),
        myProfileProvider.overrideWith((ref) async => {'full_name': 'Amir Ali', 'city': 'Hyderabad'}),
      ],
      child: _app(const HomeScreen()),
    ));
    await t.pumpAndSettle();
    expect(find.textContaining(', Amir'), findsOneWidget);
    expect(find.text('Comedy'), findsOneWidget);
    expect(find.byType(CarouselView), findsOneWidget);
    expect(find.text('Happening near you'), findsOneWidget);
    expect(find.text('Event 6'), findsOneWidget);
  });
}
