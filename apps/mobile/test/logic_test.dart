import 'dart:async';
import 'dart:io';

import 'package:bigshor/core/config.dart';
import 'package:bigshor/core/errors.dart';
import 'package:bigshor/core/format.dart';
import 'package:bigshor/core/links.dart';
import 'package:bigshor/core/prefs.dart';
import 'package:bigshor/core/router.dart';
import 'package:bigshor/features/connect/chat_view.dart';
import 'package:bigshor/features/events/checkout_sheet.dart';
import 'package:bigshor/features/events/event_filter.dart';
import 'package:bigshor/features/events/event_models.dart';
import 'package:bigshor/features/events/event_screen.dart';
import 'package:bigshor/features/notifications/notifications_screen.dart';
import 'package:bigshor/features/organizer/scanner_screen.dart';
import 'package:bigshor/features/profile/profile_sections.dart';
import 'package:bigshor/features/tickets/tickets_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _now = DateTime.now();

TicketTier tier({String id = 't', int price = 49900, int left = 50, DateTime? from, DateTime? to}) =>
    TicketTier(id: id, name: 'General', pricePaise: price, remaining: left, maxPerOrder: 6, salesStart: from, salesEnd: to);

EventSummary event({String id = 'e', List<TicketTier>? tiers, String status = 'published', String mode = 'offline', String? city = 'Bengaluru', DateTime? starts, DateTime? ends}) =>
    EventSummary(
      id: id,
      title: 'Monsoon Beats',
      startsAt: starts ?? _now.add(const Duration(days: 3)),
      endsAt: ends ?? _now.add(const Duration(days: 3, hours: 3)),
      status: status,
      mode: mode,
      city: city,
      venueName: mode == 'online' ? null : 'The Hangar',
      tiers: tiers ?? [tier()],
    );

void main() {
  group('search', () {
    test('words match from their start and punctuation can\'t break the query', () {
      expect(prefixQuery('live com'), 'live:* & com:*');
      expect(prefixQuery("rock & roll | (new) 'year':*"), 'rock:* & roll:* & new:* & year:*');
      expect(prefixQuery('ಬೆಂಗಳೂರು'), 'ಬೆಂಗಳೂರು:*');
      expect(prefixQuery('  !? '), isNull);
    });

    test('weekend is Saturday and Sunday, from any day of the week', () {
      final wed = DateFilter.weekend.range(DateTime(2026, 12, 23, 10))!;
      expect((wed.start, wed.end), (DateTime(2026, 12, 26), DateTime(2026, 12, 28)));
      final sat = DateFilter.weekend.range(DateTime(2026, 12, 26, 15))!;
      expect((sat.start, sat.end), (DateTime(2026, 12, 26, 15), DateTime(2026, 12, 28)));
      final sun = DateFilter.weekend.range(DateTime(2026, 12, 27, 15))!;
      expect((sun.start, sun.end), (DateTime(2026, 12, 27, 15), DateTime(2026, 12, 28)));
      expect(DateFilter.any.range(_now), isNull);
    });

    test('free only and cheapest first', () {
      final free = event(id: 'free', tiers: [tier(price: 0)]);
      final cheap = event(id: 'cheap', tiers: [tier(price: 100)]);
      final dear = event(id: 'dear', tiers: [tier(price: 900)]);
      final gone = event(id: 'gone', tiers: [tier(price: 5, left: 0)]);
      expect(const EventFilter(freeOnly: true).refine([dear, free, gone]).map((e) => e.id), ['free']);
      expect(const EventFilter(sort: EventSort.cheapest).refine([gone, dear, free, cheap]).map((e) => e.id), ['free', 'cheap', 'dear', 'gone']);
    });

    test('a city keeps online events and ignores case', () {
      final list = [event(id: 'a'), event(id: 'b', city: 'Mumbai'), event(id: 'c', mode: 'online', city: null)];
      expect(eventsForCity(list, 'bengaluru ').map((e) => e.id), ['a', 'c']);
      expect(eventsForCity(list, null), list);
    });
  });

  group('sale state', () {
    final later = _now.add(const Duration(days: 1)), before = _now.subtract(const Duration(days: 1));
    test('says why an event can\'t be booked', () {
      expect(event().saleState, SaleState.onSale);
      expect(event(tiers: [tier(left: 0)]).saleState, SaleState.soldOut);
      expect(event(tiers: [tier(from: later)]).saleState, SaleState.notStarted);
      expect(event(tiers: [tier(to: before)]).saleState, SaleState.over);
      expect(event(status: 'cancelled').saleState, SaleState.cancelled);
      expect(event(starts: before, ends: before).saleState, SaleState.ended);
    });

    test('ticket lines warn when few are left', () {
      expect(tierNote(tier(left: 3)), '₹499 · Only 3 left');
      expect(tierNote(tier(left: 11)), '₹499');
      expect(tierNote(tier(left: 0)), '₹499 · Sold out');
      expect(tierNote(tier(price: 0, to: before)), 'Free · Sales closed');
    });
  });

  group('refunds', () {
    const policy = {
      'windows': [
        {'hours_before': 24, 'percent': 50},
        {'hours_before': 168, 'percent': 100},
      ],
    };
    test('the preview follows the same windows as the server', () {
      int at(Duration left) => refundPercent(policy, _now.add(left), now: _now);
      expect(at(const Duration(days: 8)), 100);
      expect(at(const Duration(hours: 168)), 100);
      expect(at(const Duration(days: 2)), 50);
      expect(at(const Duration(hours: 23)), 0);
      expect(at(const Duration(hours: -1)), 0);
      expect(refundPercent(const {}, _now.add(const Duration(days: 90))), 0);
    });

    test('reads as sentences', () {
      expect(refundPolicyLines(policy).take(2), ['Full refund up to 7 days before the start', '50% refund up to 1 day before the start']);
      expect(refundPolicyLines(const {}), hasLength(1));
    });
  });

  group('links', () {
    test('sharing has the title, time and link', () {
      expect(shareText(event(id: 'abc')).split('\n'), ['Monsoon Beats', contains('The Hangar, Bengaluru'), 'https://bigshor.com/e/abc']);
    });

    test('calendar times are UTC', () {
      final e = event(starts: DateTime.utc(2026, 12, 31, 13, 30), ends: DateTime.utc(2026, 12, 31, 18));
      expect(Uri.parse(calendarLink(e)).queryParameters['dates'], '20261231T133000Z/20261231T180000Z');
    });

    test('online events have no directions', () {
      expect(directionsLink(event(mode: 'online')), isNull);
      expect(Uri.parse(directionsLink(event())!).queryParameters['query'], 'The Hangar, Bengaluru');
    });
  });

  group('signing in', () {
    String? go(String uri, {bool signedIn = false}) => authRedirect(signedIn: signedIn, uri: Uri.parse(uri));
    test('a shared link survives signing in', () {
      expect(go('/e/42?tab=chat'), '/sign-in?from=%2Fe%2F42%3Ftab%3Dchat');
      expect(go('/sign-in?from=%2Fe%2F42%3Ftab%3Dchat', signedIn: true), '/e/42?tab=chat');
      expect(go('bigshor://app/e/42'), '/sign-in?from=%2Fe%2F42');
      expect(go('/home'), '/sign-in');
      expect(go('/sign-in'), isNull);
      expect(go('/e/42', signedIn: true), isNull);
    });

    test('never sends anyone outside the app', () {
      for (final bad in ['//evil.com', 'https://evil.com', '/sign-in?from=/x']) {
        expect(go('/sign-in?from=${Uri.encodeQueryComponent(bad)}', signedIn: true), '/home');
      }
    });

    test('new passwords', () {
      expect(validateNewPassword('short', 'short'), isNotNull);
      expect(validateNewPassword('long enough 1', 'long enough 2'), isNotNull);
      expect(validateNewPassword('long enough 1', 'long enough 1'), isNull);
    });
  });

  group('errors', () {
    test('never show raw server text', () {
      expect(friendlyError(const PostgrestException(message: 'sold_out', code: 'P0001')), contains('sold out'));
      expect(friendlyError(const PostgrestException(message: 'column "x" does not exist', code: '42703')), 'Something went wrong. Please try again.');
      expect(friendlyError(const FunctionException(status: 502, details: {'error': 'payment_provider_unavailable'})), contains('Payments are having trouble'));
      expect(friendlyError(const AuthException('Invalid login credentials')), 'Wrong username or password');
    });

    test('no signal and an older server are told apart', () {
      expect(isOffline(const SocketException('Failed host lookup')), isTrue);
      expect(isOffline(TimeoutException('slow')), isTrue);
      expect(isMissingOnServer(const PostgrestException(message: 'Could not find the function', code: 'PGRST202')), isTrue);
      expect(isMissingOnServer(const PostgrestException(message: 'sold_out', code: 'P0001')), isFalse);
    });

    test('a dropped connection while paying doesn\'t say the payment failed', () {
      expect(paymentErrorText(0), contains('If money left your account'));
      expect(paymentErrorText(2), startsWith('Payment cancelled'));
    });
  });

  test('tickets kept on the phone belong to one person and are wiped on sign-out', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final prefs = await SharedPreferences.getInstance();
    final mine = TicketCache(prefs, 'me');
    await mine.saveList([{'id': '1'}]);
    await mine.saveQr('1', 'signed');
    expect(mine.readList(), [{'id': '1'}]);
    expect(mine.readQr('1'), 'signed');
    expect(TicketCache(prefs, 'someone-else').readQr('1'), isNull);
    await TicketCache.clear(prefs);
    expect((mine.readList(), mine.readQr('1')), (null, null));
    expect(prefs.getString('theme_mode'), 'dark');
  });

  test('door countdown counts calendar days in local time', () {
    final now = DateTime(2026, 12, 23, 9);
    expect(doorsLabel(DateTime(2026, 12, 24, 1), null, now: now), 'Tomorrow');
    expect(doorsLabel(DateTime(2026, 12, 24, 1).toUtc(), null, now: now), 'Tomorrow');
    expect(doorsLabel(DateTime(2026, 12, 23, 22), null, now: now), 'Today');
  });

  test('chat day headings', () {
    Map<String, dynamic> at(DateTime d) => {'created_at': d.toUtc().toIso8601String()};
    final newestFirst = [at(DateTime(2026, 12, 23, 9)), at(DateTime(2026, 12, 23, 0, 5)), at(DateTime(2026, 12, 22, 23, 55))];
    expect([for (var i = 0; i < 3; i++) startsNewDay(newestFirst, i)], [false, true, true]);
    final now = DateTime(2026, 12, 23, 12);
    expect(dayLabel(DateTime(2026, 12, 22, 23), now: now), 'Yesterday');
    expect(timeAgo(DateTime(2026, 12, 23, 11, 55), now: now), '5 min ago');
  });

  test('every notification the database writes has words and a sensible place to go', () {
    for (final kind in ['booking_confirmed', 'event_cancelled', 'event_updated', 'announcement', 'refund_processed', 'connection_request', 'connection_accepted', 'organizer_verified', 'organizer_rejected', 'event_approved', 'event_changes_requested']) {
      final d = describeNotification(kind, const {'event_id': 'e1', 'title': 'Monsoon Beats', 'name': 'Asha', 'amount_paise': 50000});
      expect(d.title, isNot('News from BIGSHOR'), reason: kind);
    }
    expect(describeNotification('refund_processed', const {'amount_paise': 50000}).body, startsWith('₹500'));
    expect(describeNotification('something_new', const {}).title, 'News from BIGSHOR');
  });

  test('profile sections read new and early entries', () {
    final items = sectionItems({
      'data': {
        'items': [
          {'title': 'Designer', 'company': 'Acme', 'from': '2022-01'},
          {'title': 'Founder', 'place': 'PayLite', 'years': '2023'},
          {'nothing': true},
        ],
      },
    });
    expect(items, [
      {'title': 'Designer', 'place': 'Acme', 'years': '2022-01 to now'},
      {'title': 'Founder', 'place': 'PayLite', 'years': '2023'},
    ]);
    expect(sectionItems(null), isEmpty);
  });

  test('scan results are clear', () {
    expect(describeScanResult('ok').good, isTrue);
    for (final r in ['already_checked_in', 'invalid_code', 'ambiguous_code', 'wrong_event', 'x']) {
      expect(describeScanResult(r).good, isFalse, reason: r);
    }
  });

  test('average rating', () {
    expect(averageRating(const []), 0);
    expect(averageRating(const [{'rating': 5}, {'rating': 4}]), 4.5);
  });

  test('the version in Settings matches pubspec.yaml', () {
    final version = RegExp(r'^version: ([\d.]+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect(AppConfig.version, version);
  });
}
