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
