import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import '../theme/tokens.g.dart';
import 'package:bigshor_localization/words.dart';

/// Things to tap instead of typing. The value lands in the field, where it can still be changed.
class SuggestionChips extends StatelessWidget {
  const SuggestionChips({super.key, required this.label, required this.values, required this.onPick});

  /// Read out before the chips.
  final String label;
  final List<String> values;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label: label,
        child: Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [for (final v in values) ActionChip(label: Text(v), onPressed: () => onPick(v))]),
      );
}

/// The cities BIGSHOR has guides for, shown until one is filled in.
class CityChips extends StatelessWidget {
  const CityChips({super.key, required this.controller, required this.onPicked});
  final TextEditingController controller;
  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (_, _) {
          final typed = controller.text.trim().toLowerCase();
          final names = [for (final g in BsContent.cityGuides) if (g.name.toLowerCase().startsWith(typed) && g.name.toLowerCase() != typed) g.name];
          if (names.isEmpty || BsContent.cityGuides.any((g) => g.name.toLowerCase() == typed)) return const SizedBox.shrink();
          return SuggestionChips(
            label: words.suggestionChipsCities,
            // A dozen lines of chips would push the form off the screen. Typing narrows them down.
            values: names.take(8).toList(),
            onPick: (v) {
              controller.text = v;
              onPicked();
            },
          );
        },
      );
}
