import 'dart:convert';

import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A font name that matches nothing is not an error: the app quietly falls back to the phone's font.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the theme asks for a font this package really ships', () async {
    final fonts = (jsonDecode(await rootBundle.loadString('FontManifest.json')) as List).cast<Map<String, dynamic>>();
    final name = AppTheme.fontFamily.split('/').last;
    final font = fonts.singleWhere((f) => (f['family'] as String).endsWith(name));
    expect(AppTheme.fontFamily, 'packages/bigshor_design_system/$name');
    final asset = ((font['fonts'] as List).single as Map)['asset'] as String;
    expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(100000));
  });
}
