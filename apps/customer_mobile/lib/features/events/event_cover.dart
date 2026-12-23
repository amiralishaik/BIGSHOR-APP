import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_shared_models/event_models.dart';

/// An event's cover image, or brand-coloured artwork made from its id when it has none,
/// so every event looks intentional even before the organizer uploads a photo.
class EventCover extends ConsumerWidget {
  const EventCover({super.key, required this.event, this.child});

  final EventSummary event;
  final Widget? child;

  static const _palettes = [
    [Color(0xFFFF5A4E), Color(0xFFFFB627)],
    [Color(0xFF3B2FD9), Color(0xFF120C6E)],
    [Color(0xFF1F9D55), Color(0xFF0D5A30)],
    [Color(0xFF7B3FE4), Color(0xFFE8473B)],
    [Color(0xFFFFB627), Color(0xFF3B2FD9)],
  ];

  static int _seedOf(String id) => id.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0x7fffffff);

  /// The two artwork colours for an event id, so tickets and covers of one event match.
  static List<Color> paletteOf(String eventId) => _palettes[_seedOf(eventId) % _palettes.length];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Data saver shows the drawn artwork instead of downloading the photo.
    final photo = ref.watch(dataSaverProvider) ? null : event.coverUrl;
    final seed = event.id.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0x7fffffff);
    final colors = _palettes[seed % _palettes.length];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
          ),
          child: photo == null
              ? CustomPaint(painter: _ArtPainter(seed: seed))
              : LayoutBuilder(
                  builder: (context, box) => Image.network(
                  photo,
                  fit: BoxFit.cover,
                  // Decode at the size shown: a 12-megapixel poster would use 48 MB of memory.
                  cacheWidth: box.maxWidth.isFinite && box.maxWidth > 0 ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => CustomPaint(painter: _ArtPainter(seed: seed)),
                  ),
                ),
        ),
        // Darkens the bottom so white text on top stays readable on any photo.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x99000000)]),
          ),
        ),
        ?child,
      ],
    );
  }
}

/// A sun and a few bold stripes, varied by [seed].
class _ArtPainter extends CustomPainter {
  _ArtPainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final stripe = Paint()..color = const Color(0x22FFFFFF);
    final step = size.width / 6;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.5 + (seed % 7) * 0.12);
    for (var i = -8; i < 8; i += 2) {
      canvas.drawRect(Rect.fromLTWH(i * step, -size.longestSide, step, size.longestSide * 2), stripe);
    }
    canvas.restore();
    final sun = Offset(size.width * (0.55 + (seed % 5) * 0.08), size.height * (0.22 + (seed % 3) * 0.08));
    canvas.drawCircle(sun, size.shortestSide * 0.16, Paint()..color = const Color(0xCCFFE3A3));
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) => old.seed != seed;
}

/// White calendar tile: month, big day number, weekday.
class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.when});
  final DateTime when;

  @override
  Widget build(BuildContext context) {
    final local = when.toLocal();
    const muted = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BsLightColors.textSecondary);
    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(DateFormat('MMM').format(local).toUpperCase(), style: muted),
          Text('${local.day}', style: AppTheme.display(26, color: BsLightColors.textPrimary)),
          Text(DateFormat('EEE').format(local), style: muted),
        ],
      ),
    );
  }
}

/// Small white pill on a cover, like "Sat · 7 pm".
class CoverTag extends StatelessWidget {
  const CoverTag(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(BsRadius.chip)),
        child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BsLightColors.textPrimary)),
      );
}

/// "Sat · 7 pm" in local time.
String shortWhen(DateTime when) => '${DateFormat('EEE').format(when.toLocal())} · ${use24HourClock ? formatClock(when) : formatClock(when).replaceAll(':00', '')}';
