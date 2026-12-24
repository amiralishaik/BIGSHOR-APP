import 'package:bigshor/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a build without a backend explains itself instead of crashing', (t) async {
    await t.pumpWidget(const NotConfiguredApp());
    expect(find.text('This build is not connected to a server yet.'), findsOneWidget);
  });
}
