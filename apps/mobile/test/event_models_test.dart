import 'package:bigshor/features/events/event_models.dart';
import 'package:bigshor/features/organizer/scanner_screen.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _row({List<Map<String, dynamic>>? tiers, Map<String, dynamic>? community}) => {
      'id': 'e1',
      'title': 'Startup Mixer',
      'starts_at': '2026-12-14T13:30:00Z',
      'ends_at': '2099-12-14T16:30:00Z',
      'status': 'published',
      'mode': 'in_person',
      'organizer_id': 'o1',
      'venues': {'name': 'Hub', 'address': 'Indiranagar'},
      'organizers': {'name': 'Asha Events'},
      'community_settings': community,
      'ticket_tiers': tiers ??
          [
            {'id': 'b', 'name': 'VIP', 'price_paise': 79900, 'quantity': 10, 'sold': 0, 'max_per_order': 4, 'sort': 2},
            {'id': 'a', 'name': 'General', 'price_paise': 49900, 'quantity': 5, 'sold': 5, 'max_per_order': 4, 'sort': 1},
          ],
    };

void main() {
  test('parses a row and sorts tiers', () {
    final e = EventSummary.fromRow(_row());
    expect(e.venueName, 'Hub');
    expect(e.organizerName, 'Asha Events');
    expect(e.tiers.map((t) => t.id), ['a', 'b']);
    expect(e.tiers.first.soldOut, isTrue);
  });

  test('from-price skips sold-out tiers', () {
    expect(EventSummary.fromRow(_row()).fromPricePaise, 79900);
    final allGone = _row(tiers: [
      {'id': 'a', 'name': 'G', 'price_paise': 100, 'quantity': 1, 'sold': 1, 'max_per_order': 1, 'sort': 0},
    ]);
    expect(EventSummary.fromRow(allGone).fromPricePaise, isNull);
  });

  test('community settings default to open', () {
    final e = EventSummary.fromRow(_row());
    expect(e.attendeeListEnabled, isTrue);
    expect(e.chatOpen, isTrue);
    final closed = EventSummary.fromRow(_row(community: {'attendee_list': false, 'chat': 'read_only'}));
    expect(closed.attendeeListEnabled, isFalse);
    expect(closed.chatOpen, isFalse);
  });

  test('selection totals and checkout items', () {
    final tiers = EventSummary.fromRow(_row()).tiers;
    const s = Selection({'a': 0, 'b': 2});
    expect(s.count, 2);
    expect(s.subtotalPaise(tiers), 159800);
    expect(s.toItems(), [
      {'tier_id': 'b', 'quantity': 2},
    ]);
  });

  test('scanner messages', () {
    expect(describeScanResult('ok').good, isTrue);
    expect(describeScanResult('already_checked_in').title, 'Already checked in');
    expect(describeScanResult('something_new').good, isFalse);
  });
}
