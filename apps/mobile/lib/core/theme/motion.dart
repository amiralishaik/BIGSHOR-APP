import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Motion helpers on top of the Material 3 Expressive [Springs] tokens.
///
/// Use the expressive springs for hero moments (card to event page, ticket reveal, valid scan)
/// and the standard ones for everyday movement. Colour and opacity use the effects springs,
/// which never overshoot.
abstract final class BsMotionX {
  /// True when the person asked the system for less motion. Swap springs for a short fade.
  static bool reduced(BuildContext context) => MediaQuery.maybeOf(context)?.reduceMotion ?? false;

  /// Animates [controller] to [target] on [spring], or jumps there when motion is reduced.
  static TickerFuture springTo(
    BuildContext context,
    AnimationController controller,
    double target, {
    SpringDescription spring = Springs.expressiveFastSpatial,
  }) {
    if (reduced(context)) {
      controller.value = target;
      return TickerFuture.complete();
    }
    return controller.animateWith(SpringSimulation(spring, controller.value, target, controller.velocity));
  }
}
