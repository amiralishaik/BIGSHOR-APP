import 'package:intl/intl.dart';

/// Money is stored in paise (1 rupee = 100 paise). Shows "₹499" or "₹798.40"; zero shows "Free".
String formatPaise(int paise, {bool freeLabel = true}) {
  if (paise == 0 && freeLabel) return 'Free';
  final rupees = paise / 100;
  final hasPaise = paise % 100 != 0;
  final f = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: hasPaise ? 2 : 0);
  return f.format(rupees);
}

/// "Sat, 14 Dec · 7:00 pm" in the device's local time.
String formatEventDate(DateTime when) => DateFormat("EEE, d MMM · h:mm a").format(when.toLocal()).replaceAll('AM', 'am').replaceAll('PM', 'pm');

String _clock(DateTime local) => DateFormat('h:mm a').format(local).replaceAll('AM', 'am').replaceAll('PM', 'pm');

/// "Sat, 14 Dec · 7:00 pm to 10:00 pm", with the second date too when it ends on another day.
String formatEventRange(DateTime start, DateTime end) {
  final a = start.toLocal(), b = end.toLocal();
  // A night that runs past midnight still reads as one evening.
  final sameNight = b.difference(a).inHours < 18;
  return '${formatEventDate(start)} to ${sameNight ? _clock(b) : formatEventDate(end)}';
}

/// "14 Dec 1998"
String formatDay(DateTime when) => DateFormat('d MMM y').format(when);

/// "7:05 pm"
String formatClock(DateTime when) => _clock(when.toLocal());

/// "Just now", "5 min ago", "3 h ago", "Yesterday", then the date.
String timeAgo(DateTime when, {DateTime? now}) {
  final n = (now ?? DateTime.now()).toLocal();
  final t = when.toLocal();
  final d = n.difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  final days = calendarDaysBetween(t, n);
  if (days == 0) return '${d.inHours} h ago';
  if (days == 1) return 'Yesterday';
  return DateFormat(t.year == n.year ? 'd MMM' : 'd MMM y').format(t);
}

/// "Today", "Yesterday" or "Sat, 14 Dec", for day headings in a chat.
String dayLabel(DateTime when, {DateTime? now}) {
  final n = (now ?? DateTime.now()).toLocal();
  final t = when.toLocal();
  return switch (calendarDaysBetween(t, n)) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => DateFormat(t.year == n.year ? 'EEE, d MMM' : 'd MMM y').format(t),
  };
}

/// Whole calendar days from [a] to [b] in local time (UTC dates avoid daylight-saving gaps).
int calendarDaysBetween(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return DateTime.utc(y.year, y.month, y.day).difference(DateTime.utc(x.year, x.month, x.day)).inDays;
}

/// The refund windows of an event, as sentences. Windows look like {"hours_before":168,"percent":100}.
List<String> refundPolicyLines(Map<String, dynamic> policy) {
  final windows = _refundWindows(policy);
  if (windows.isEmpty) return const ['Tickets for this event can\'t be refunded, unless the event is cancelled.'];
  return [
    for (final w in windows)
      '${w.percent >= 100 ? 'Full refund' : '${w.percent}% refund'} up to ${_before(w.hours)} the start',
    'No refund after that. The booking fee isn\'t refunded.',
    'If the event is cancelled, you get everything back.',
  ];
}

String _before(int hours) => switch (hours) {
      0 => 'right before',
      < 24 => hours == 1 ? '1 hour before' : '$hours hours before',
      _ => hours % 24 == 0 ? (hours == 24 ? '1 day before' : '${hours ~/ 24} days before') : '$hours hours before',
    };

/// How much of a booking comes back if it's cancelled at [now]. Same rule as request_cancellation() on the server.
int refundPercent(Map<String, dynamic> policy, DateTime startsAt, {DateTime? now}) {
  final left = startsAt.difference(now ?? DateTime.now());
  if (left <= Duration.zero) return 0;
  for (final w in _refundWindows(policy)) {
    if (left >= Duration(hours: w.hours)) return w.percent;
  }
  return 0;
}

List<({int hours, int percent})> _refundWindows(Map<String, dynamic> policy) => [
      for (final w in (policy['windows'] as List?) ?? const [])
        if (w is Map && w['hours_before'] is num && w['percent'] is num && (w['percent'] as num) > 0)
          (hours: (w['hours_before'] as num).toInt(), percent: (w['percent'] as num).toInt()),
    ]..sort((a, b) => b.hours.compareTo(a.hours));

/// BIGSHOR is 18+. Returns true when someone born on [dob] is at least 18 on [today].
bool isAdult(DateTime dob, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final eighteenth = DateTime(dob.year + 18, dob.month, dob.day);
  return !eighteenth.isAfter(DateTime(now.year, now.month, now.day));
}

/// Usernames: 3 to 30 letters, numbers, dots or underscores (same rule as the database).
String? validateUsername(String? value) {
  final v = value?.trim() ?? '';
  if (!RegExp(r'^[a-zA-Z0-9_.]{3,30}$').hasMatch(v)) {
    return 'Use 3 to 30 letters, numbers, dots or underscores';
  }
  return null;
}

/// What's wrong with a new password, or null when it's fine.
String? validateNewPassword(String value, String again) {
  if (value.length < 10) return 'Use at least 10 characters';
  if (value != again) return 'The two passwords don\'t match';
  return null;
}

/// Indian mobile numbers, with or without +91.
String? normalizeIndianPhone(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  final local = digits.length == 12 && digits.startsWith('91') ? digits.substring(2) : digits;
  if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(local)) return null;
  return '+91$local';
}

/// Username sign-in accounts are kept in Supabase Auth under an internal address, because Supabase
/// keys that kind of sign-in by email. Nothing is ever sent to this address.
String usernameSignInEmail(String username) => '${username.trim().toLowerCase()}@users.bigshor.app';
