import 'package:material_ui/material_ui.dart';

import '../theme/tokens.g.dart';

/// An icon on a Material 3 Expressive shape with a label under it, for categories.
///
/// Each category keeps its own outline from [MaterialShapes]. When selected, the shape
/// morphs to a circle (lerping two [MaterialShapeBorder]s morphs one into the other).
class ShapeChip extends StatelessWidget {
  const ShapeChip({
    super.key,
    required this.shape,
    required this.color,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
    this.size = 56,
  });

  final RoundedPolygon shape;
  final Color color;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduced = MediaQuery.maybeOf(context)?.reduceMotion ?? false;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: size * 0.7,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: reduced ? Duration.zero : const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              width: size,
              height: size,
              decoration: ShapeDecoration(
                color: color,
                shape: MaterialShapeBorder(shape: selected ? MaterialShapes.circle : shape),
              ),
              child: Icon(icon, color: Colors.white, size: size * 0.42),
            ),
            const SizedBox(height: BsSpace.xs),
            Text(label, style: theme.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

/// A person's initials on a shape. The shape is picked from their id so it stays the same everywhere.
class ShapeAvatar extends StatelessWidget {
  const ShapeAvatar({super.key, required this.seed, required this.initials, this.size = 44});

  final String seed;
  final String initials;
  final double size;

  static final _shapes = [MaterialShapes.cookie6Sided, MaterialShapes.clover4Leaf, MaterialShapes.pill, MaterialShapes.arch, MaterialShapes.gem, MaterialShapes.sunny];
  static const _colors = [Color(0xFF3B2FD9), Color(0xFFE8473B), Color(0xFFC77A00), Color(0xFF1F9D55), Color(0xFF7B3FE4), Color(0xFF0B7FA3)];

  @override
  Widget build(BuildContext context) {
    final i = seed.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0x7fffffff);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: _colors[i % _colors.length], shape: MaterialShapeBorder(shape: _shapes[i % _shapes.length])),
      child: Text(initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.34)),
    );
  }

  /// Up to two initials from a display name.
  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }
}
