import 'package:flutter/services.dart';

/// Small vibrations, which can be turned off in Settings.
abstract final class BsHaptics {
  /// Set from the person's setting when the app draws.
  static bool enabled = true;

  static void light() => enabled ? HapticFeedback.lightImpact() : null;
  static void medium() => enabled ? HapticFeedback.mediumImpact() : null;
  static void heavy() => enabled ? HapticFeedback.heavyImpact() : null;
  static void tick() => enabled ? HapticFeedback.selectionClick() : null;
}
