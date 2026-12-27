import 'package:bigshor/features/events/polls.dart';
import 'package:bigshor/features/organizer/host_event_pages.dart';
import 'package:bigshor/features/tools/tools_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('leave early enough for the doors, with a quarter more in traffic', () {
    final start = DateTime(2027, 1, 9, 19);
    expect(leavePlan(start: start, travel: 40), (leave: DateTime(2027, 1, 9, 18), arrive: DateTime(2027, 1, 9, 18, 40), travel: 40));
    expect(leavePlan(start: start, travel: 41, busy: true).travel, 52);
  });

  test('settling up leaves everyone having paid the same', () {
    final people = ['Asha', 'Ravi', 'Meera'];
    final costs = <Cost>[(payer: 'Asha', paise: 100000, what: 'Cab'), (payer: 'Ravi', paise: 5000, what: 'Water'), (payer: 'Asha', paise: 1, what: 'Odd')];
    final paid = {for (final p in people) p: costs.where((c) => c.payer == p).fold(0, (n, c) => n + c.paise)};
    for (final p in settleUp(people, costs)) {
      paid[p.from] = paid[p.from]! + p.paise;
      paid[p.to] = paid[p.to]! - p.paise;
    }
    final spread = paid.values.reduce((a, b) => a > b ? a : b) - paid.values.reduce((a, b) => a < b ? a : b);
    expect(paid.values.reduce((a, b) => a + b), 105001);
    expect(spread, lessThanOrEqualTo(costs.length)); // at most a paisa for each cost
    expect(settleUp(['Asha'], costs), isEmpty);
    expect(settleUp(people, const []), isEmpty);
    expect(settleUp(people, [(payer: 'Nobody', paise: 900, what: 'x')]), isEmpty);
  });

  test('room size, run times and break-even', () {
    expect(roomCapacity(12, 8, 1), 76);
    expect(roomCapacity(0, 8, 1), 0);
    expect(runTimes(DateTime(2027, 1, 1, 19), const [-60, 0, 90]).map((t) => t.hour), [18, 19, 20]);
    expect(eventResult(fixed: 6000000, perGuest: 15000, income: 0, ticket: 45900, guests: 100), (profit: -2910000, breakEven: 195));
    expect(eventResult(fixed: 100, perGuest: 50, income: 0, ticket: 50, guests: 9).breakEven, isNull);
    expect(eventResult(fixed: 100, perGuest: 0, income: 100, ticket: 0, guests: 0).breakEven, 0);
  });

  test('poll shares and leaders', () {
    expect(pollPercent(1, 3), 33);
    expect(pollPercent(0, 0), 0);
    expect(pollLeaders([{'id': 'a', 'votes': 2}, {'id': 'b', 'votes': 2}, {'id': 'c', 'votes': 1}]), {'a', 'b'});
    expect(pollLeaders([{'id': 'a', 'votes': null}]), isEmpty);
  });

  test('guest list files never hold a live formula', () {
    final csv = guestCsv([{'holder': '=HYPERLINK("x")', 'tier': 'General', 'status': 'valid', 'checked_in_at': null, 'ticket_id': 'aabbccdd-0000'}]);
    expect(csv.split('\r\n').last, '"\'=HYPERLINK(""x"")","General","valid","","AABBCCDD"');
  });

  test('templates with blanks are caught', () {
    expect(hasBlanks('See you at [place].'), isTrue);
    expect(hasBlanks('See you at the gate.'), isFalse);
  });
}
