import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/errors.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'package:bigshor_localization/words.dart';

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
              Flexible(child: Text(label, style: TextStyle(color: foreground, fontWeight: FontWeight.w700, fontSize: BsFontSize.caption))),
            ],
          ),
        ),
      );
}

/// Yes-or-no question before something that can't be undone. Resolves to true only on the confirm button.
Future<bool> confirm(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String action,
  String? cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Icon(icon),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel ?? words.screenHeaderNotNow)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: BsSpace.xl)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Runs [action] and shows [done] or a friendly error in a snack bar. Returns true when it worked.
Future<bool> runWithFeedback(BuildContext context, Future<void> Function() action, {String? done}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    return false;
  }
}

/// A rounded card holding a list of rows, inset from the screen edge.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
            child: Column(children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: BsSpace.lg, endIndent: BsSpace.lg),
                children[i],
              ],
            ]),
          ),
        ),
      );
}

/// A tinted box with an icon and a sentence, for things worth noticing: offline, cancelled, going.
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.icon, required this.text, this.action, this.urgent = false});
  final IconData icon;
  final String text;
  final Widget? action;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = urgent ? scheme.onSecondaryContainer : scheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.all(BsSpace.lg),
      decoration: BoxDecoration(color: urgent ? scheme.secondaryContainer : scheme.primaryContainer, borderRadius: BorderRadius.circular(BsRadius.card)),
      child: Row(
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: BsSpace.md),
          Expanded(child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w600))),
          ?action,
        ],
      ),
    );
  }
}
