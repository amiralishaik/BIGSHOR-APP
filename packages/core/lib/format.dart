import 'package:intl/intl.dart';
import 'package:bigshor_localization/words.dart';

/// Money is stored in paise (1 rupee = 100 paise). Shows "₹499" or "₹798.40"; zero shows "Free".
String formatPaise(int paise, {bool freeLabel = true}) {
  if (paise == 0 && freeLabel) return words.formatFree;
  final rupees = paise / 100;
  final hasPaise = paise % 100 != 0;
  final f = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: hasPaise ? 2 : 0);
  return f.format(rupees);
}

/// Shows 19:00 instead of 7:00 pm. Set from the person's setting when the app draws.
bool use24HourClock = false;

/// "Sat, 14 Dec · 7:00 pm" in the device's local time.
String formatEventDate(DateTime when) => '${DateFormat('EEE, d MMM').format(when.toLocal())} · ${_clock(when.toLocal())}';

String _clock(DateTime local) =>
    use24HourClock ? DateFormat('HH:mm').format(local) : DateFormat('h:mm a').format(local).replaceAll('AM', 'am').replaceAll('PM', 'pm');

/// "Sat, 14 Dec · 7:00 pm to 10:00 pm", with the second date too when it ends on another day.
String formatEventRange(DateTime start, DateTime end) {
  final a = start.toLocal(), b = end.toLocal();
  // A night that runs past midnight still reads as one evening.
  final sameNight = b.difference(a).inHours < 18;
  return words.formatTo(formatEventDate(start), sameNight ? _clock(b) : formatEventDate(end));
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
  if (d.inMinutes < 1) return words.formatJustNow;
  if (d.inMinutes < 60) return words.formatMinAgo(d.inMinutes);
  final days = calendarDaysBetween(t, n);
  if (days == 0) return words.formatHAgo(d.inHours);
  if (days == 1) return words.formatYesterday;
  return DateFormat(t.year == n.year ? 'd MMM' : 'd MMM y').format(t);
}

/// "Today", "Yesterday" or "Sat, 14 Dec", for day headings in a chat.
String dayLabel(DateTime when, {DateTime? now}) {
  final n = (now ?? DateTime.now()).toLocal();
  final t = when.toLocal();
  return switch (calendarDaysBetween(t, n)) {
    0 => words.formatToday,
    1 => words.formatYesterday,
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
  if (windows.isEmpty) return [words.formatTicketsForThisEventCant];
  return [
    for (final w in windows)
      words.formatUpToTheStart(w.percent >= 100 ? words.formatFullRefund : words.formatPercentRefund(w.percent), _before(w.hours)),
    words.formatNoRefundAfterThatThe,
    words.formatIfTheEventIsCancelled,
  ];
}

String _before(int hours) => switch (hours) {
      0 => words.formatRightBefore,
      < 24 => hours == 1 ? words.format1HourBefore : words.formatHoursBefore(hours),
      _ => hours % 24 == 0 ? (hours == 24 ? words.format1DayBefore : words.formatDaysBefore(hours ~/ 24)) : words.formatHoursBefore(hours),
    };

/// The next moment the refund gets smaller, and what comes back until then. Null when nothing comes back any more.
({DateTime by, int percent})? nextRefundDeadline(Map<String, dynamic> policy, DateTime startsAt, {DateTime? now}) {
  final n = now ?? DateTime.now();
  for (final w in _refundWindows(policy)) {
    final by = startsAt.subtract(Duration(hours: w.hours));
    if (by.isAfter(n)) return (by: by, percent: w.percent);
  }
  return null;
}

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
    return words.formatUse3To30Letters;
  }
  return null;
}

/// What's wrong with a new password, or null when it's fine.
String? validateNewPassword(String value, String again) {
  if (value.length < 10) return words.formatUseAtLeast10Characters;
  if (value != again) return words.formatTheTwoPasswordsDontMatch;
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
  if (left.inMinutes < 1) return words.formatInLessThanAMinute;
  if (left.inMinutes < 60) return words.formatInMin(left.inMinutes);
  final days = calendarDaysBetween(n, start);
  if (days == 0) return words.formatInHours(left.inHours, formatCount(left.inHours));
  if (days == 1) return words.formatTomorrow;
  if (days < 14) return words.formatInDays(days);
  if (days < 60) return words.formatInWeeks(days ~/ 7);
  return words.formatInMonths(days ~/ 30);
}

/// "2 h", "2 h 30 min", "3 days": how long something lasts.
String durationLabel(DateTime start, DateTime end) {
  final d = end.difference(start);
  if (d.inHours >= 24) return words.formatDays((d.inHours / 24).ceil(), formatCount((d.inHours / 24).ceil()));
  final h = d.inHours, m = d.inMinutes % 60;
  return [if (h > 0) words.formatH(h), if (m > 0 || h == 0) words.formatMin(m)].join(' ');
}

/// "1,240" becomes "1.2K" and "1,50,000" becomes "1.5L", as people write them in India.
String compactCount(int n) {
  String cut(double v) => v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll(RegExp(r'\.0$'), '');
  if (n < 1000) return '$n';
  if (n < 100000) return '${cut((n / 100).floor() / 10)}K';
  if (n < 10000000) return '${cut((n / 10000).floor() / 10)}L';
  return words.formatCr(cut((n / 1000000).floor() / 10));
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

/// Shares [totalPaise] between [people] to the paisa. The first few pay one paisa more when it doesn't divide evenly,
/// so the parts always add up to the total.
List<int> splitPaise(int totalPaise, int people) {
  if (people < 1) return const [];
  final each = totalPaise ~/ people, over = totalPaise % people;
  return [for (var i = 0; i < people; i++) each + (i < over ? 1 : 0)];
}

/// True when every word typed starts a word in the person's name or headline.
bool matchesPerson(Map<String, dynamic> person, String query) {
  List<String> words(String s) => s.toLowerCase().split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true)).where((w) => w.isNotEmpty).toList();
  final have = words('${person['full_name'] ?? ''} ${person['username'] ?? ''} ${person['headline'] ?? ''}');
  return words(query).every((q) => have.any((w) => w.startsWith(q)));
}

/// True for a message made only of a few emoji, which chats show larger.
bool isOnlyEmoji(String text) {
  final t = text.trim();
  if (t.isEmpty || t.runes.length > 8) return false;
  // Joiners, variation selectors and spaces may sit between the pictures.
  bool ok(int r) => r >= 0x1F000 && r <= 0x1FAFF || r >= 0x2600 && r <= 0x27BF || r >= 0x2B00 && r <= 0x2BFF || r == 0x200D || r == 0xFE0F || r == 0x20;
  return t.runes.every(ok);
}

/// True when a message asks for something nobody honest needs in a chat: a one-time code, a card or UPI PIN, or an advance.
bool asksForSecrets(String text) {
  final t = text.toLowerCase();
  return RegExp(r'\b(otp|one[- ]time (code|password)|upi pin|atm pin|cvv|card number|net ?banking password)\b').hasMatch(t) ||
      RegExp(r'\b(gift card|advance payment|send (me )?money|anydesk|teamviewer)\b').hasMatch(t);
}

/// Usernames to suggest from a full name: "asha.rao", "asharao", "asha_rao", "rao.asha". Each one passes [validateUsername].
List<String> usernameIdeas(String fullName) {
  final parts = fullName.toLowerCase().split(RegExp('[^a-z0-9]+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return const [];
  final first = parts.first, last = parts.length > 1 ? parts.last : '';
  final ideas = last.isEmpty ? ['$first.events', 'hey.$first', '${first}_here'] : ['$first.$last', '$first$last', '${first}_$last', '$last.$first'];
  return [for (final i in ideas) if (validateUsername(i) == null) i];
}

/// "gmial.com" is almost always "gmail.com". Returns the address with the likely fix, or null when it looks fine.
String? emailFix(String email) {
  const fixes = {
    'gmial.com': 'gmail.com', 'gmai.com': 'gmail.com', 'gmal.com': 'gmail.com', 'gamil.com': 'gmail.com', 'gmail.co': 'gmail.com', 'gmail.con': 'gmail.com', 'gmail.in': 'gmail.com',
    'yaho.com': 'yahoo.com', 'yahoo.con': 'yahoo.com', 'yahooo.com': 'yahoo.com', 'hotmial.com': 'hotmail.com', 'hotmail.con': 'hotmail.com', 'outlok.com': 'outlook.com', 'outlook.con': 'outlook.com',
  };
  final at = email.trim().lastIndexOf('@');
  if (at < 1) return null;
  final fixed = fixes[email.trim().substring(at + 1).toLowerCase()];
  return fixed == null ? null : '${email.trim().substring(0, at)}@$fixed';
}

/// 125000 as "1,25,000", the way it is written in India.
String formatCount(int n) => NumberFormat.decimalPattern('en_IN').format(n);
