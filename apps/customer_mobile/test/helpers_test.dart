import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor/features/connect/connect_screen.dart';
import 'package:bigshor/features/connect/my_code_screen.dart';
import 'package:bigshor/features/events/saved_screen.dart';
import 'package:bigshor/features/notifications/notifications_screen.dart';
import 'package:bigshor/features/profile/profile_tools.dart';
import 'package:bigshor/features/tickets/orders_screen.dart';
import 'package:bigshor/features/tickets/tickets_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('the next refund deadline is the first window still open', () {
    const policy = {'windows': [{'hours_before': 24, 'percent': 50}, {'hours_before': 168, 'percent': 100}]};
    final starts = DateTime(2027, 1, 20, 18);
    expect(nextRefundDeadline(policy, starts, now: DateTime(2027, 1, 1)), (by: DateTime(2027, 1, 13, 18), percent: 100));
    expect(nextRefundDeadline(policy, starts, now: DateTime(2027, 1, 15)), (by: DateTime(2027, 1, 19, 18), percent: 50));
    expect(nextRefundDeadline(policy, starts, now: DateTime(2027, 1, 20)), isNull);
    expect(nextRefundDeadline(const {}, starts, now: DateTime(2027, 1, 1)), isNull);
  });

  test('split shares always add up to the total', () {
    expect(splitPaise(100, 3), [34, 33, 33]);
    for (final (total, people) in [(102154, 7), (1, 4), (0, 2), (99900, 1)]) {
      expect(splitPaise(total, people).fold(0, (a, b) => a + b), total);
    }
    expect(splitPaise(100, 0), isEmpty);
    expect(splitMessage('Monsoon Beats Live', 99800, 2), 'Your share for Monsoon Beats Live is ₹499 (₹998 between 2).');
  });

  test('people are found by the start of any word', () {
    final p = person('u', 'Asha Rao', 'Community builder');
    expect(matchesPerson(p, 'ra'), isTrue);
    expect(matchesPerson(p, 'build ash'), isTrue);
    expect(matchesPerson(p, 'uilder'), isFalse);
    expect(matchesPerson(p, ''), isTrue);
    expect(matchesPerson({'full_name': 'आशा राव'}, 'राव'), isTrue);
  });

  test('emoji-only messages', () {
    expect(isOnlyEmoji('🎉🎉'), isTrue);
    expect(isOnlyEmoji('❤️'), isTrue);
    expect(isOnlyEmoji('ok 🎉'), isFalse);
    expect(isOnlyEmoji('123'), isFalse);
    expect(isOnlyEmoji(''), isFalse);
  });

  test('the scam warning looks for codes and advances, not everyday words', () {
    for (final bad in ['Share the OTP please', 'what is your UPI PIN', 'install AnyDesk', 'send me money first', 'make an advance payment']) {
      expect(asksForSecrets(bad), isTrue, reason: bad);
    }
    for (final fine in ['See you at the door', 'pin the location', 'I love laptops', 'my card is in the post']) {
      expect(asksForSecrets(fine), isFalse, reason: fine);
    }
  });

  test('every username idea is one the server accepts', () {
    expect(usernameIdeas('Asha Rao').first, 'asha.rao');
    for (final name in ['Asha Rao', 'Jo', 'Maria de la Cruz', 'X Æ', '']) {
      expect(usernameIdeas(name).map(validateUsername), everyElement(isNull), reason: name);
    }
    expect(usernameIdeas('आशा'), isEmpty);
  });

  test('email slips', () {
    expect(emailFix('asha@gmial.com'), 'asha@gmail.com');
    expect(emailFix('asha@gmail.com'), isNull);
    expect(emailFix('asha'), isNull);
    expect(emailFix('@gmial.com'), isNull);
  });

  test('scanned codes only open BIGSHOR pages', () {
    const id = '1a2b0000-0000-0000-0000-000000003c4d';
    expect(pathFromCode('https://bigshor.com/p/$id'), '/p/$id');
    expect(pathFromCode('https://www.bigshor.com/e/$id'), '/e/$id');
    for (final bad in ['http://bigshor.com/p/$id', 'https://bigshor.com.evil.in/p/$id', 'https://bigshor.com/settings', 'https://bigshor.com/p/../settings', 'bigshor.$id.signed', 'upi://pay?pa=x']) {
      expect(pathFromCode(bad), isNull, reason: bad);
    }
  });

  test('receipts and totals', () {
    final order = {
      'id': 'abcdef12-0000-0000-0000-000000000000', 'created_at': '2026-12-01T10:00:00Z', 'discount_paise': 0, 'convenience_fee_paise': 1996, 'fee_tax_paise': 358, 'total_paise': 102154,
      'events': {'title': 'Monsoon Beats Live'},
      'order_items': [{'quantity': 2, 'unit_price_paise': 49900, 'ticket_tiers': {'name': 'General'}}],
      'refunds': [{'amount_paise': 49900, 'status': 'processed'}, {'amount_paise': 100, 'status': 'failed'}],
    };
    final text = receiptText(order);
    expect(text, contains('2 × General: ₹998'));
    expect(text, contains('Total: ₹1,021.54'));
    expect(text, isNot(contains('Discount')));
    expect('Refund:'.allMatches(text), hasLength(1));
    expect(text, contains('not a tax invoice'));
    expect(netSpentPaise([order]), 102154 - 49900);
  });

  test('sharing a ticket never includes its code', () {
    final text = ticketShareText(title: 'Monsoon Beats Live', eventId: 'e1', startsAt: DateTime(2027, 1, 2, 18), place: 'The Hangar', count: 2);
    expect(text, startsWith('I\'m going to Monsoon Beats Live with 1 other.'));
    expect(text, endsWith('https://bigshor.com/e/e1'));
    expect(text.toLowerCase(), isNot(contains('code')));
  });

  test('connections A to Z ignore capitals', () {
    expect([for (final p in byName([person('1', 'ravi'), person('2', 'Asha'), person('3', 'Meera')])) p['full_name']], ['Asha', 'Meera', 'ravi']);
  });

  test('profile steps and who sees which section', () {
    final sections = [
      {'kind': 'work', 'visibility': 'event_attendees', 'data': {'items': [{'title': 'Founder'}]}},
      {'kind': 'skills', 'data': {'items': [{'title': 'Design'}]}},
      {'kind': 'personal', 'visibility': 'public', 'data': {'items': const []}},
    ];
    final steps = profileSteps({'headline': 'Founder', 'city': ' '}, sections);
    expect([for (final s in steps) if (s.done) s.label], ['Write a headline', 'Add your work or your studies', 'Add a skill']);
    List<Object?> kinds(Viewer v) => [for (final s in sectionsFor(v, sections)) s['kind']];
    expect(kinds(Viewer.anyone), isEmpty);
    expect(kinds(Viewer.attendee), ['work']);
    expect(kinds(Viewer.connection), ['work', 'skills']);
  });

  test('notifications group by topic and calendar day', () {
    expect(notificationGroup('connection_request'), 'People');
    expect(notificationGroup('event_approved'), 'Hosting');
    expect(notificationGroup('refund_processed'), 'Events');
    final n = DateTime(2027, 1, 10, 0, 30);
    expect(notificationDay(DateTime(2027, 1, 10, 0, 5), now: n), 'Today');
    expect(notificationDay(DateTime(2027, 1, 9, 23, 55), now: n), 'Yesterday');
    expect(notificationDay(DateTime(2027, 1, 5), now: n), 'This week');
    expect(notificationDay(DateTime(2027, 1, 3), now: n), 'Earlier');
  });

  test('saved events: order, what is over, and the text to share', () {
    final all = [sampleEvent(), sampleEvent(id: 'e2', title: 'Clay and coffee', startsIn: const Duration(days: 2)), sampleEvent(id: 'e3', title: 'Old gig', startsIn: const Duration(days: -5))];
    expect([for (final e in arrangeSaved(all, SavedOrder.soonest).upcoming) e.id], ['e2', 'e1']);
    expect([for (final e in arrangeSaved(all, SavedOrder.az).upcoming) e.id], ['e2', 'e1']);
    expect([for (final e in arrangeSaved(all, SavedOrder.cheapest).past) e.id], ['e3']);
    expect(savedAsText(arrangeSaved(all, SavedOrder.soonest).upcoming), allOf(contains('Clay and coffee'), contains('https://bigshor.com/e/e1'), isNot(contains('Old gig'))));
  });

  test('content has no gaps and no repeated ids', () {
    expect(BsContent.checklist.map((c) => c.id).toSet(), hasLength(BsContent.checklist.length));
    expect(BsContent.organizerGuides.every((g) => g.body.isNotEmpty), isTrue);
  });

  test('Indian digit grouping for counts', () => expect(formatCount(125000), '1,25,000'));
}
