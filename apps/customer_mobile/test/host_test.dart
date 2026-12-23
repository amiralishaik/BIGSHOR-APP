import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor/features/events/community_repository.dart' hide Row;
import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor/features/organizer/event_editor_screen.dart';
import 'package:bigshor/features/organizer/host_event_screen.dart';
import 'package:bigshor/features/organizer/host_math.dart';
import 'package:bigshor/features/organizer/host_screen.dart';
import 'package:bigshor/features/organizer/host_tools_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<FakeOrganizerRepository> _pump(WidgetTester t, Widget child, {double height = 2600, double textScale = 1, bool dark = false, FakeOrganizerRepository? host}) async {
  t.view.physicalSize = Size(400, height);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final h = host ?? FakeOrganizerRepository();
  await t.pumpWidget(ProviderScope(
    overrides: signedIn(FakeEventRepository(sampleEvents()), host: h),
    child: MaterialApp.router(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => child),
        GoRoute(path: '/host/event/:id', builder: (_, s) => Scaffold(body: Text('manage ${s.pathParameters['id']}'))),
      ]),
    ),
  ));
  await t.pumpAndSettle();
  return h;
}

class _FakeCommunity implements CommunityRepository {
  final answers = <String, String>{};
  final hidden = <String>{};

  @override
  Future<List<Map<String, dynamic>>> questions(String eventId) async => [
        for (final (id, body) in const [('q1', 'Is there parking?'), ('q2', 'Can I bring a friend?')])
          if (!hidden.contains(id)) {'id': id, 'body': body, 'asked_by': 'Meera', 'answer': answers[id], 'votes': 1},
      ];
  @override
  Future<void> answer(String id, String answer) async => answers[id] = answer;
  @override
  Future<void> hideQuestion(String id) async => hidden.add(id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  testWidgets('an organizer answers and hides questions', (t) async {
    final c = _FakeCommunity();
    await _pump(t, ProviderScope(overrides: [communityProvider.overrideWithValue(c), eventQuestionsProvider.overrideWith((ref, id) => c.questions(id))], child: const HostEventScreen(eventId: 'live')));
    await t.tap(find.text('Is there parking?'));
    await t.pumpAndSettle();
    expect(find.text('Everyone looking at the event can read it.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Yes, behind the hall.');
    await t.tap(find.text('Send answer'));
    await t.pumpAndSettle();
    expect(c.answers, {'q1': 'Yes, behind the hall.'});
    expect(find.text('Answered: Yes, behind the hall.'), findsOneWidget);
    await t.tap(find.byTooltip('Hide this question').first); // the unanswered one comes first
    await t.pumpAndSettle();
    await t.tap(find.text('Hide'));
    await t.pumpAndSettle();
    expect(c.hidden, {'q2'});
    expect(find.text('Can I bring a friend?'), findsNothing);
  });

  group('money', () {
    test('payout uses the same whole-paisa sums as the server', () {
      final e = estimatePayout(pricePaise: 49900, tickets: 100);
      expect(e.gross, 4990000);
      expect(e.commission, 399200); // 8%
      expect(e.tds, 4990); // 0.1%
      expect(e.net, 4990000 - 399200 - 4990);
      expect(e.buyerPays, 49900 + 1247 + 224); // 2.5% fee, 18% tax on the fee, both rounded down
    });

    test('free tickets cost nobody anything', () {
      final e = estimatePayout(pricePaise: 0, tickets: 50);
      expect([e.gross, e.commission, e.tds, e.net, e.buyerPays], everyElement(0));
    });

    test('break even is the smallest number that covers the cost', () {
      final n = breakEvenTickets(costPaise: 5000000, pricePaise: 49900)!;
      expect(estimatePayout(pricePaise: 49900, tickets: n).net, greaterThanOrEqualTo(5000000));
      expect(estimatePayout(pricePaise: 49900, tickets: n - 1).net, lessThan(5000000));
      expect(breakEvenTickets(costPaise: 0, pricePaise: 49900), 0);
      expect(breakEvenTickets(costPaise: 100, pricePaise: 0), isNull);
    });

    test('rates come from the server and fall back one by one', () {
      final r = FeeRates.fromRows([
        {'key': 'commission_bps', 'value': 500},
        {'key': 'payout_tds_bps', 'value': '"20"'},
      ]);
      expect((r.commissionBps, r.tdsBps, r.buyerFeeBps), (500, 20, 250));
    });
  });

  test('door planner', () {
    expect(scannersNeeded(guests: 0, minutes: 30), 0);
    expect(scannersNeeded(guests: 200, minutes: 30), 1);
    expect(scannersNeeded(guests: 1000, minutes: 30), 4);
    expect(scannersNeeded(guests: 10, minutes: 0), 1);
    expect(minutesToClear(guests: 1000, scanners: 4), 25);
  });

  test('checklist dates count back from the event and only open tasks are late', () {
    final starts = DateTime(2027, 3, 1, 18);
    final plan = planFor(starts, {BsContent.checklist.first.id}, now: DateTime(2027, 2, 20));
    expect(plan, hasLength(BsContent.checklist.length));
    expect(plan.first.late, isFalse); // ticked
    final before = BsContent.checklist.first.daysBefore;
    expect(plan.first.due, DateTime(2027, 3, 1 - before));
    expect(plan.where((t) => t.late), everyElement(predicate<PlanTask>((t) => t.due.isBefore(DateTime(2027, 2, 20)))));
    expect(plan.any((t) => t.late), isTrue);
  });

  test('says what stops an event from being published', () {
    final e = sampleEvent(status: 'draft', tiers: const []);
    expect(missingBeforeReview(e, verified: false), ['Add a ticket type']);
    expect(missingBeforeReview(sampleEvent(), verified: false), ['Get verified, or make the tickets free']);
    expect(missingBeforeReview(sampleEvent(), verified: true), isEmpty);
    expect(missingBeforeReview(sampleEvent(startsIn: const Duration(days: -1)), verified: true), ['Choose a start time in the future']);
    expect(missingBeforeReview(sampleEvent(mode: 'online', tiers: const [TicketTier(id: 'f', name: 'Free', pricePaise: 0, remaining: 1, maxPerOrder: 1)]), verified: false), isEmpty);
  });

  test('sales add up over ticket types', () {
    final s = salesOf([
      {'quantity': 100, 'sold': 20, 'price_paise': 1000},
      {'quantity': 50, 'sold': 5, 'price_paise': 2000},
    ]);
    expect((s.sold, s.capacity, s.soldPaise), (25, 150, 30000));
  });

  test('status and promo wording', () {
    final n = DateTime(2027);
    expect(hostStatusLabel('published', endsAt: DateTime(2026), now: n), 'Ended');
    expect(hostStatusLabel('published', endsAt: DateTime(2028), now: n), 'Live');
    expect(hostStatusLabel('in_review'), 'In review');
    expect(promoSummary({'kind': 'percent', 'value': 20, 'max_uses': 50, 'used': 3}), '20% off · used 3 of 50');
    expect(promoSummary({'kind': 'flat', 'value': 10000, 'max_uses': null, 'used': 1}), '₹100 off · used 1 time');
    expect(promoSummary({'kind': 'percent', 'value': 5, 'used': 0, 'valid_until': '2026-12-01T00:00:00Z'}, now: n), endsWith('ended'));
    expect(promoSummary({'kind': 'percent', 'value': 5, 'used': 2, 'max_uses': 2}), endsWith('all used'));
  });

  test('refund choices survive a round trip', () {
    for (final MapEntry(:key, :value) in refundChoices.entries) {
      expect(refundChoiceOf({'windows': value.windows}), key);
    }
    expect(refundChoiceOf({'windows': [{'hours_before': 5, 'percent': 10}]}), isNull);
  });

  testWidgets('host home lists pages, events by state, tools and guides', (t) async {
    await _pump(t, const HostScreen());
    expect(find.text('Bangalore Builders'), findsOneWidget);
    expect(find.textContaining('80 of 200 booked'), findsOneWidget);
    await t.tap(find.text('Draft · 1'));
    await t.pumpAndSettle();
    expect(find.text('Monsoon Beats Live'), findsNothing);
    expect(find.text('Founders Mixer'), findsOneWidget);
    expect(find.text('Payout estimator'), findsOneWidget);
    await t.tap(find.text('Founders Mixer'));
    await t.pumpAndSettle();
    expect(find.text('manage draft'), findsOneWidget);
  });

  testWidgets('someone without a page can make one', (t) async {
    final h = FakeOrganizerRepository()..organizers = const [];
    await _pump(t, const HostScreen(), host: h);
    expect(find.text('New event'), findsNothing);
    await t.tap(find.text('Make an organizer page'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Asha\'s Pottery Club');
    await t.tap(find.text('Community or club'));
    await t.pump();
    await t.tap(find.text('Make page'));
    await t.pumpAndSettle();
    expect(h.calls.single, startsWith('create asha'));
    expect(h.calls.single, endsWith('community'));
  });

  testWidgets('a draft says what is missing and can\'t be sent yet', (t) async {
    await _pump(t, const HostEventScreen(eventId: 'draft'));
    expect(find.text('Before you can publish'), findsOneWidget);
    expect(find.text('Add a venue'), findsOneWidget);
    expect(find.text('Add a ticket type'), findsNWidgets(2));
    expect(t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Send for review')).onPressed, isNull);
    expect(find.text('Cancel this event'), findsNothing);
  });

  testWidgets('cancelling an event needs a reason and a tick', (t) async {
    final h = await _pump(t, const HostEventScreen(eventId: 'live'));
    await t.tap(find.text('Cancel this event'));
    await t.pumpAndSettle();
    FilledButton button() => t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Cancel the event'));
    await t.enterText(find.byType(TextField).last, 'Heavy rain');
    await t.pump();
    expect(button().onPressed, isNull);
    await t.tap(find.byType(CheckboxListTile));
    await t.pump();
    await t.tap(find.text('Cancel the event'));
    await t.pumpAndSettle();
    expect(h.calls, ['cancel live Heavy rain']);
  });

  testWidgets('a ticket someone booked keeps its price and can\'t shrink below what is booked', (t) async {
    final h = await _pump(t, const HostEventScreen(eventId: 'live'));
    await t.tap(find.text('General'));
    await t.pumpAndSettle();
    expect(find.text('The price can\'t change once someone has booked'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'How many'), '50');
    await t.pump();
    expect(find.textContaining('80 are already booked'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'How many'), '250');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(h.calls, ['saveTier t1']);
    expect(h.lastValues!.containsKey('price_paise'), isFalse);
    expect(h.lastValues!['quantity'], 250);
  });

  testWidgets('the editor asks for a title and a time before saving', (t) async {
    final h = await _pump(t, const EventEditorScreen(organizerId: 'o1'));
    await t.tap(find.text('Save draft'));
    await t.pumpAndSettle();
    expect(find.text('Use at least 3 letters'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextFormField, 'Title'), 'Pottery for beginners');
    await t.tap(find.text('Save draft'));
    await t.pumpAndSettle();
    expect(find.text('Choose when it starts and ends'), findsOneWidget);
    expect(h.calls, isEmpty);
  });

  testWidgets('editing keeps the venue, times and refund choice', (t) async {
    final h = await _pump(t, const EventEditorScreen(eventId: 'live'));
    expect(find.text('The Hangar'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('manage live'), findsOneWidget);
    expect(h.calls, ['updateEvent live']);
    expect(h.lastValues!['venue_id'], 'v1');
    expect(h.lastValues!['city'], 'Bengaluru');
    expect(refundChoiceOf(h.lastValues!['refund_policy'] as Map), 'standard');
    expect(h.lastValues!.containsKey('status'), isFalse);
  });

  testWidgets('payout estimator updates as you type', (t) async {
    await _pump(t, const PayoutScreen());
    expect(find.text('₹45,858.10'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'What the event costs you (optional)'), '50000');
    await t.pump();
    expect(find.textContaining('tickets at this price cover your costs'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Ticket price'), 'abc');
    await t.pump();
    expect(find.text('Enter a price and a number of tickets.'), findsOneWidget);
  });

  testWidgets('checklist ticks', (t) async {
    await _pump(t, const ChecklistScreen(), height: 3600);
    expect(find.textContaining('0 of ${BsContent.checklist.length} done'), findsOneWidget);
    await t.tap(find.byType(CheckboxListTile).first);
    await t.pump();
    expect(find.textContaining('1 of ${BsContent.checklist.length} done'), findsOneWidget);
  });

  for (final MapEntry(:key, :value) in <String, Widget Function()>{
    'host home': () => const HostScreen(),
    'live event': () => const HostEventScreen(eventId: 'live'),
    'draft event': () => const HostEventScreen(eventId: 'draft'),
    'editor': () => const EventEditorScreen(eventId: 'live'),
    'payout': () => const PayoutScreen(),
    'door planner': () => const DoorPlannerScreen(),
    'checklist': () => const ChecklistScreen(),
  }.entries) {
    testWidgets('$key fits with 1.6x text in dark mode', (t) => _pump(t, value(), textScale: 1.6, dark: true));
  }
}
