import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// The big, wide title at the top of a tab (Tickets, Connect, Profile), with an optional
/// small line above it and actions on the right. Replaces a plain app bar on those screens.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.eyebrow, this.subtitle, this.trailing});

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.md, BsSpace.lg, BsSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) Text(eyebrow!, style: muted),
                Semantics(header: true, child: Text(title, style: AppTheme.display(BsFontSize.display))),
                if (subtitle != null) ...[
                  const SizedBox(height: BsSpace.xs),
                  Text(subtitle!, style: muted),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A section heading inside a screen, set in the display face. [count] shows as a small pill.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.count, this.padding = const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.lg, BsSpace.lg, BsSpace.md)});

  final String text;
  final int? count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Flexible(child: Semantics(header: true, child: Text(text, style: AppTheme.display(22)))),
          if (count != null) ...[
            const SizedBox(width: BsSpace.sm),
            DecoratedBox(
              decoration: ShapeDecoration(color: scheme.primaryContainer, shape: const StadiumBorder()),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: BsSpace.sm, vertical: 2),
                child: Text('$count', style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: BsFontSize.label)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Keeps reading content to a comfortable width on tablets and the web, centred.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

/// A small rounded label, such as "Doors in 2h" or "Pending".
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.background, required this.foreground, this.icon});

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: ShapeDecoration(color: background, shape: const StadiumBorder()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.md, vertical: BsSpace.xs + 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 14, color: foreground), const SizedBox(width: BsSpace.xs)],
              Text(label, style: TextStyle(color: foreground, fontWeight: FontWeight.w700, fontSize: BsFontSize.caption)),
            ],
          ),
        ),
      );
}
