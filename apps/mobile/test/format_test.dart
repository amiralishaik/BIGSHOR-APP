import 'package:bigshor/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatPaise', () {
    test('whole rupees have no decimals', () => expect(formatPaise(49900), '₹499'));
    test('paise show two decimals', () => expect(formatPaise(79840), '₹798.40'));
    test('zero is Free unless asked otherwise', () {
      expect(formatPaise(0), 'Free');
      expect(formatPaise(0, freeLabel: false), '₹0');
    });
    test('uses Indian digit grouping', () => expect(formatPaise(12345600), '₹1,23,456'));
  });

  group('isAdult', () {
    final today = DateTime(2026, 12, 2);
    test('18th birthday today counts', () => expect(isAdult(DateTime(2008, 12, 2), today: today), isTrue));
    test('one day short does not', () => expect(isAdult(DateTime(2008, 12, 3), today: today), isFalse));
  });

  group('validateUsername', () {
    test('accepts letters, numbers, dots, underscores', () => expect(validateUsername('asha.k_99'), isNull));
    test('rejects too short', () => expect(validateUsername('ab'), isNotNull));
    test('rejects spaces and symbols', () => expect(validateUsername('asha k!'), isNotNull));
  });

  group('normalizeIndianPhone', () {
    test('adds +91', () => expect(normalizeIndianPhone('98765 43210'), '+919876543210'));
    test('keeps an existing +91', () => expect(normalizeIndianPhone('+91 98765-43210'), '+919876543210'));
    test('rejects numbers not starting 6-9', () => expect(normalizeIndianPhone('5876543210'), isNull));
    test('rejects short numbers', () => expect(normalizeIndianPhone('98765'), isNull));
  });

  group('usernameSignInEmail', () {
    test('trims and lowercases', () => expect(usernameSignInEmail('  AmirAliShaik '), 'amiralishaik@users.bigshor.app'));
  });
}
