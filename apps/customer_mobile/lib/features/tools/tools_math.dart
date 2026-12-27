/// The sums behind the going-out and planning tools. No widgets, so each one can be tested on its own.
library;

/// When to leave so you're there [early] minutes before the doors, with the trip taking [travel]
/// minutes and a quarter more for traffic when [busy].
({DateTime leave, DateTime arrive, int travel}) leavePlan({required DateTime start, required int travel, int early = 20, int gettingReady = 0, bool busy = false}) {
  final trip = busy ? (travel * 1.25).ceil() : travel;
  final arrive = start.subtract(Duration(minutes: early));
  return (leave: arrive.subtract(Duration(minutes: trip)), arrive: arrive, travel: trip);
}

typedef Cost = ({String payer, int paise, String what});
typedef Payment = ({String from, String to, int paise});

/// The fewest simple payments that leave everyone having paid the same. Costs are shared equally,
/// and the odd paisa goes to whoever comes first.
List<Payment> settleUp(List<String> people, List<Cost> costs) {
  if (people.length < 2) return const [];
  final balance = {for (final p in people) p: 0};
  for (final c in costs) {
    if (!balance.containsKey(c.payer)) continue;
    balance[c.payer] = balance[c.payer]! + c.paise;
    final each = c.paise ~/ people.length, over = c.paise % people.length;
    for (var i = 0; i < people.length; i++) {
      balance[people[i]] = balance[people[i]]! - each - (i < over ? 1 : 0);
    }
  }
  final out = <Payment>[];
  while (true) {
    final owes = people.reduce((a, b) => balance[a]! <= balance[b]! ? a : b), gets = people.reduce((a, b) => balance[a]! >= balance[b]! ? a : b);
    final amount = -balance[owes]! < balance[gets]! ? -balance[owes]! : balance[gets]!;
    if (amount <= 0) return out;
    out.add((from: owes, to: gets, paise: amount));
    balance[owes] = balance[owes]! + amount;
    balance[gets] = balance[gets]! - amount;
  }
}

/// How many people fit a room for each layout, from the square metres one person needs.
/// [usable] is the share of the floor left after the stage, the bar and the aisles.
int roomCapacity(double lengthM, double widthM, double metresEach, {double usable = 0.8}) =>
    lengthM <= 0 || widthM <= 0 || metresEach <= 0 ? 0 : (lengthM * widthM * usable / metresEach).floor();

/// Clock times for a run sheet. Minutes count from the start, so -60 is an hour before.
List<DateTime> runTimes(DateTime start, List<int> minutes) => [for (final m in minutes) start.add(Duration(minutes: m))];

/// What an event makes or loses, and how many tickets cover the fixed costs. Null when no number of tickets does.
({int profit, int? breakEven}) eventResult({required int fixed, required int perGuest, required int income, required int ticket, required int guests}) {
  final each = ticket - perGuest, gap = fixed - income;
  return (profit: income + guests * each - fixed, breakEven: gap <= 0 ? 0 : (each <= 0 ? null : (gap / each).ceil()));
}
