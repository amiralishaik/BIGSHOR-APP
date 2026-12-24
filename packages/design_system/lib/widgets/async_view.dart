import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/errors.dart';
import '../theme/tokens.g.dart';
import 'package:bigshor_localization/words.dart';

/// One place for the loading, empty, error and data states every list needs.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.isEmpty,
    this.empty,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      // Pull to refresh with no signal keeps what's already on screen.
      skipError: value.hasValue,
      loading: () => const Center(child: Padding(padding: EdgeInsets.all(BsSpace.xl), child: CircularProgressIndicator())),
      error: (e, _) => EmptyState(
        icon: isOffline(e) ? Icons.wifi_off_rounded : Icons.cloud_off_outlined,
        title: isOffline(e) ? words.asyncYoureOffline : words.asyncCouldntLoadThis,
        message: friendlyError(e),
        actionLabel: onRetry == null ? null : words.asyncTryAgain,
        onAction: onRetry,
      ),
      data: (data) => (isEmpty?.call(data) ?? false) && empty != null ? empty! : builder(data),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BsSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: ShapeDecoration(color: theme.colorScheme.primaryContainer, shape: MaterialShapeBorder(shape: MaterialShapes.cookie9Sided)),
              child: Icon(icon, size: 40, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: BsSpace.lg),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: BsSpace.sm),
              Text(message!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: BsSpace.xl),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
