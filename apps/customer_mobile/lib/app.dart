import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_localization/words.dart';
import 'package:bigshor_core/prefs.dart';
import 'core/router.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';

class BigshorApp extends ConsumerWidget {
  const BigshorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    use24HourClock = ref.watch(clock24Provider);
    BsHaptics.enabled = ref.watch(hapticsProvider);
    final strong = ref.watch(highContrastProvider);
    final textFactor = ref.watch(textSizeProvider).factor;
    final still = ref.watch(reduceMotionProvider);
    return MaterialApp.router(
      title: 'BIGSHOR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: strong),
      darkTheme: AppTheme.dark(highContrast: strong),
      // Used when the phone itself asks for more contrast.
      highContrastTheme: AppTheme.light(highContrast: true),
      highContrastDarkTheme: AppTheme.dark(highContrast: true),
      themeMode: ref.watch(themeModeProvider),
      // English is the only language so far. Another one is a new app_xx.arb in packages/localization.
      localizationsDelegates: const [BsWords.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: BsWords.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        words = BsWords.of(context);
        return ReadingSettings(textFactor: textFactor, still: still, child: child!);
      },
    );
  }
}

/// Applies the reading settings on top of the phone's own: text is never made smaller, and motion
/// stays off when either the phone or the app asks for that.
class ReadingSettings extends StatelessWidget {
  const ReadingSettings({super.key, required this.textFactor, required this.still, required this.child});
  final double textFactor;
  final bool still;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: textFactor == 1 ? null : _Scaled(media.textScaler, textFactor),
        disableAnimations: still ? true : null,
        reduceMotion: still ? true : null,
      ),
      child: child,
    );
  }
}

/// The phone's text scaling, times the app's.
class _Scaled extends TextScaler {
  const _Scaled(this.base, this.factor);
  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is _Scaled && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
