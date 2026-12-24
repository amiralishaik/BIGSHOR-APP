import 'dart:io';

import 'package:bigshor/app.dart';
import 'package:bigshor/core/router.dart';
import 'package:bigshor_localization/words.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('text on screens comes from packages/localization', () {
    // The words of a widget, or a named argument that people read, written straight into the code.
    final typed = RegExp(
      r'''(\bText\(|\b(label|title|subtitle|message|hintText|labelText|helperText|tooltip|semanticsLabel|semanticLabel|actionLabel|done|action): (const )?(Text\()?)['"][^'"$]*[A-Z][a-z]+''',
    );
    final found = <String>[];
    final folders = ['lib', for (final p in ['core', 'design_system', 'shared_models']) '../../packages/$p/lib'];
    for (final f in folders.expand((d) => Directory(d).listSync(recursive: true)).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.endsWith('.g.dart')) continue;
      final lines = f.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        if (!line.trimLeft().startsWith('//') && typed.hasMatch(line)) found.add('${f.path}:${i + 1} ${line.trim()}');
      }
    }
    expect(found, isEmpty, reason: 'Add the words to packages/localization/lib/l10n/app_en.arb and run flutter gen-l10n there.');
  });

  test('counted things use the right form', () {
    expect(words.eventExtrasTicketsLeft(1, '1'), '1 ticket left');
    expect(words.eventExtrasTicketsLeft(3, '3'), '3 tickets left');
  });

  testWidgets('a phone in a language we do not have yet gets English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ta', 'IN')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    late BuildContext page;
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (context, _) {
          page = context;
          return Text(words.eventExtrasTicketsLeft(2, '2'));
        },
      ),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(overrides: [routerProvider.overrideWithValue(router)], child: const BigshorApp()));
    await tester.pumpAndSettle();
    expect(Localizations.localeOf(page), const Locale('en'));
    expect(BsWords.of(page), same(words), reason: 'code without a context uses the same language as the screen');
    expect(find.text('2 tickets left'), findsOneWidget);
  });
}
