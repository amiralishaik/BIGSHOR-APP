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

/// "1 person", "3 people". Give [many] when adding an s isn't enough.
String plural(int n, String one, [String? many]) => '${NumberFormat.decimalPattern('en_IN').format(n)} ${n == 1 ? one : many ?? '${one}s'}';

/// How long until something starts, in the largest unit that still means something: "in 3 days", "in 45 min".
/// Null once it has started.
String? countdown(DateTime start, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final left = start.difference(n);
  if (left <= Duration.zero) return null;
  if (left.inMinutes < 1) return 'in less than a minute';
  if (left.inMinutes < 60) return 'in ${left.inMinutes} min';
  final days = calendarDaysBetween(n, start);
  if (days == 0) return 'in ${plural(left.inHours, 'hour')}';
  if (days == 1) return 'tomorrow';
  if (days < 14) return 'in $days days';
  if (days < 60) return 'in ${days ~/ 7} weeks';
  return 'in ${days ~/ 30} months';
}

/// "2 h", "2 h 30 min", "3 days": how long something lasts.
String durationLabel(DateTime start, DateTime end) {
  final d = end.difference(start);
  if (d.inHours >= 24) return plural((d.inHours / 24).ceil(), 'day');
  final h = d.inHours, m = d.inMinutes % 60;
  return [if (h > 0) '$h h', if (m > 0 || h == 0) '$m min'].join(' ');
}

/// "1,240" becomes "1.2K" and "1,50,000" becomes "1.5L", as people write them in India.
String compactCount(int n) {
  String cut(double v) => v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll(RegExp(r'\.0$'), '');
  if (n < 1000) return '$n';
  if (n < 100000) return '${cut((n / 100).floor() / 10)}K';
  if (n < 10000000) return '${cut((n / 10000).floor() / 10)}L';
  return '${cut((n / 1000000).floor() / 10)}Cr';
}

/// Minutes to read [text], at 200 words a minute, never less than one.
int readingMinutes(String text) => (text.trim().split(RegExp(r'\s+')).length / 200).ceil().clamp(1, 60);

/// A web address name from a title: "Monsoon Beats Live!" becomes "monsoon-beats-live".
String slugify(String text) {
  final s = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return s.length <= 60 ? s : s.substring(0, 60).replaceAll(RegExp(r'-+$'), '');
}

/// Rupees typed by a person, as paise. Accepts "499", "₹1,499.50". Null when it isn't an amount.
int? parseRupees(String input) {
  final t = input.replaceAll(RegExp(r'[₹,\s]'), '');
  if (t.isEmpty || !RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(t)) return null;
  final parts = t.split('.');
  return int.parse(parts[0]) * 100 + (parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0);
}

/// Shows an https address without the noise: "https://www.asha.dev/" becomes "asha.dev".
String prettyUrl(String url) => url.replaceFirst(RegExp(r'^https?://(www\.)?'), '').replaceFirst(RegExp(r'/$'), '');

/// Adds https:// to an address typed without it. Null when it can't be a web page.
String? normalizeWebsite(String input) {
  final t = input.trim();
  if (t.isEmpty) return null;
  final uri = Uri.tryParse(t.contains('://') ? t : 'https://$t');
  if (uri == null || uri.scheme != 'https' || !uri.host.contains('.')) return null;
  return uri.toString();
}

/// "@asha.rao", "instagram.com/asha.rao" and "asha.rao" all become "asha.rao".
String? normalizeHandle(String input) {
  final t = input.trim().replaceFirst(RegExp(r'^(https?://)?(www\.)?[a-z]+\.com/(in/)?', caseSensitive: false), '').replaceFirst('@', '').replaceFirst(RegExp(r'[/?].*$'), '');
  return RegExp(r'^[A-Za-z0-9._-]{2,60}$').hasMatch(t) ? t : null;
}
