import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows data', (t) async {
    await t.pumpWidget(_wrap(AsyncView<String>(value: const AsyncData('hello'), builder: Text.new)));
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('shows the empty state', (t) async {
    await t.pumpWidget(_wrap(AsyncView<List<int>>(
      value: const AsyncData([]),
      isEmpty: (l) => l.isEmpty,
      empty: const EmptyState(icon: Icons.inbox, title: 'Nothing here'),
      builder: (l) => const Text('list'),
    )));
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('shows a friendly error with retry', (t) async {
    var retried = false;
    await t.pumpWidget(_wrap(AsyncView<String>(
      value: AsyncError(Exception('boom'), StackTrace.empty),
      onRetry: () => retried = true,
      builder: Text.new,
    )));
    expect(find.textContaining('boom'), findsNothing);
    await t.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
