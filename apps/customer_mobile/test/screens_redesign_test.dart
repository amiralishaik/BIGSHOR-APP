import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/widgets/ticket_stub.dart';
import 'package:bigshor/features/connect/connect_screen.dart';
import 'package:bigshor/features/events/checkout_sheet.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor/features/organizer/scanner_screen.dart';
import 'package:bigshor/features/profile/profile_screen.dart';
import 'package:bigshor/features/tickets/tickets_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(theme: AppTheme.light(), home: child);

Future<void> _size(WidgetTester t, double w, double h) async {
  t.view.physicalSize = Size(w, h);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, dynamic> _ticket(String id, String title, {required DateTime starts, String status = 'active'}) => {
      'id': id,
      'status': status,
      'order_id': 'o$id',
      'checked_in_at': null,
      'ticket_tiers': {'name': 'General'},
      'events': {
        'id': 'e$id',
        'title': title,
        'starts_at': starts.toUtc().toIso8601String(),
        'ends_at': starts.add(const Duration(hours: 3)).toUtc().toIso8601String(),
        'city': 'Hyderabad',
        'venues': {'name': 'HITEX Hall 3'},
      },
    };

Map<String, dynamic> _person(String id, String name) => {'id': id, 'full_name': name, 'username': name.toLowerCase(), 'headline': 'Founder'};

void main() {
  group('ticket helpers', () {
    test('short gate code from the ticket id', () {
      expect(ticketCode('7q4kabcd-0000-0000-0000-00000000229f'), 'BS-7Q4K-229F');
      expect(ticketCode('abc'), 'BS-ABC');
    });

    test('countdown label', () {
      final now = DateTime(2026, 12, 13, 16, 46);
      expect(doorsLabel(DateTime(2026, 12, 13, 19), null, now: now), 'Doors in 2h 14m');
      expect(doorsLabel(DateTime(2026, 12, 13, 17), null, now: now), 'Doors in 14m');
      expect(doorsLabel(DateTime(2026, 12, 14, 19), null, now: now), 'Tomorrow');
      expect(doorsLabel(DateTime(2026, 12, 18, 19), null, now: now), 'In 5 days');
      expect(doorsLabel(DateTime(2026, 12, 13, 15), DateTime(2026, 12, 13, 18), now: now), 'Happening now');
    });
  });

  testWidgets('tickets wallet shows upcoming stubs and past ones on their own tab', (t) async {
    await _size(t, 400, 1600);
    final soon = DateTime.now().add(const Duration(days: 3));
    final gone = DateTime.now().subtract(const Duration(days: 30));
    await t.pumpWidget(ProviderScope(
      overrides: [
        myTicketsProvider.overrideWith((ref) async => [
              _ticket('1', 'Monsoon Beats Live', starts: soon),
              _ticket('2', 'Old Gig', starts: gone, status: 'checked_in'),
            ]),
      ],
      child: _app(const TicketsScreen()),
    ));
    await t.pumpAndSettle();
    expect(find.text('Monsoon Beats Live'), findsOneWidget);
    expect(find.byType(TicketStub), findsOneWidget);
    expect(find.text('In 3 days'), findsOneWidget);
    expect(find.text('Old Gig'), findsNothing);

    await t.tap(find.text('Past'));
    await t.pumpAndSettle();
    expect(find.text('Old Gig'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
  });

  testWidgets('wide windows put tickets side by side', (t) async {
    await _size(t, 1000, 1200);
    final soon = DateTime.now().add(const Duration(days: 3));
    await t.pumpWidget(ProviderScope(
      overrides: [
        myTicketsProvider.overrideWith((ref) async => [_ticket('1', 'A', starts: soon), _ticket('2', 'B', starts: soon)]),
      ],
      child: _app(const TicketsScreen()),
    ));
    await t.pumpAndSettle();
    final a = t.getTopLeft(find.text('A'));
    final b = t.getTopLeft(find.text('B'));
    expect(a.dy, b.dy);
  });

  testWidgets('checkout lists the selection and offers to reserve', (t) async {
    await _size(t, 400, 900);
    final event = EventSummary(
      id: 'e1',
      title: 'Founders Mixer',
      startsAt: DateTime.utc(2026, 12, 14, 13, 30),
      endsAt: DateTime.utc(2099, 12, 14, 16, 30),
      status: 'published',
      mode: 'in_person',
      tiers: [const TicketTier(id: 't1', name: 'General', pricePaise: 49900, remaining: 10, maxPerOrder: 4)],
    );
    await t.pumpWidget(ProviderScope(
      child: _app(Scaffold(body: CheckoutSheet(event: event, selection: const Selection({'t1': 2})))),
    ));
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('2 × General'), findsOneWidget);
    expect(find.text('Reserve · ₹998'), findsOneWidget);
  });

  testWidgets('hold countdown counts down and says when it ran out', (t) async {
    final now = DateTime(2026, 12, 7, 10);
    await t.pumpWidget(_app(Scaffold(body: HoldCountdown(until: now.add(const Duration(minutes: 9, seconds: 30)), now: () => now))));
    expect(find.text('Tickets held for 9:30'), findsOneWidget);
    await t.pumpWidget(_app(Scaffold(body: HoldCountdown(until: now.subtract(const Duration(seconds: 1)), now: () => now))));
    expect(find.text('Hold expired. Reserve again to pay.'), findsOneWidget);
  });

  testWidgets('connect groups requests, connections and sent', (t) async {
    await _size(t, 400, 1600);
    await t.pumpWidget(ProviderScope(
      overrides: [
        currentUserIdProvider.overrideWithValue('me'),
        connectionsProvider.overrideWith((ref) async => [
              {'id': 'c1', 'status': 'pending', 'note': 'Met at the mixer', 'requester_id': 'p1', 'addressee_id': 'me', 'requester': _person('p1', 'Priya Sharma'), 'addressee': _person('me', 'Me')},
              {'id': 'c2', 'status': 'accepted', 'note': null, 'requester_id': 'me', 'addressee_id': 'p2', 'requester': _person('me', 'Me'), 'addressee': _person('p2', 'Rahul Kumar')},
              {'id': 'c3', 'status': 'pending', 'note': null, 'requester_id': 'me', 'addressee_id': 'p3', 'requester': _person('me', 'Me'), 'addressee': _person('p3', 'Aisha Nair')},
            ]),
      ],
      child: _app(const ConnectScreen()),
    ));
    await t.pumpAndSettle();
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Rahul Kumar'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Aisha Nair'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  group('profile', () {
    final overrides = [
      currentUserIdProvider.overrideWithValue(null),
      myProfileProvider.overrideWith((ref) async => {'id': 'u1', 'full_name': 'Amir Ali', 'username': 'amiralishaik', 'headline': 'Founder, BIGSHOR', 'is_verified': true}),
    ];

    testWidgets('shows the hero, visibility settings and sign out', (t) async {
      await _size(t, 400, 1800);
      await t.pumpWidget(ProviderScope(overrides: overrides, child: _app(const ProfileScreen())));
      await t.pumpAndSettle();
      expect(find.text('Amir Ali'), findsOneWidget);
      expect(find.text('@amiralishaik'), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.text('Who sees what'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('two columns on wide windows', (t) async {
      await _size(t, 1100, 1200);
      await t.pumpWidget(ProviderScope(overrides: overrides, child: _app(const ProfileScreen())));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('Who sees what')).dx, greaterThan(t.getTopLeft(find.text('Amir Ali')).dx + 200));
    });
  });

  test('scanner wording', () {
    expect(describeScanResult('ok').good, isTrue);
    expect(describeScanResult('already_checked_in').title, 'Already checked in');
    expect(describeScanResult('something_new').good, isFalse);
  });
}
