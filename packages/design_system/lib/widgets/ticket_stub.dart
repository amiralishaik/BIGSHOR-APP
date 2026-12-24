import 'package:material_ui/material_ui.dart';

import '../theme/tokens.g.dart';

/// A ticket with a perforated tear line: a coloured top part and a white stub below
/// (for the QR code). Used by the ticket wallet and the post-payment reveal.
class TicketStub extends StatelessWidget {
  const TicketStub({super.key, required this.top, required this.stub, this.color});

  final Widget top;
  final Widget stub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.scaffoldBackgroundColor;
    return ClipRRect(
      borderRadius: BorderRadius.circular(BsRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: color ?? theme.colorScheme.primary,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: theme.colorScheme.onPrimary),
              child: Padding(padding: const EdgeInsets.all(BsSpace.lg), child: top),
            ),
          ),
          ColoredBox(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 20, child: CustomPaint(painter: _TearPainter(notchColor: background))),
                DefaultTextStyle.merge(
                  style: const TextStyle(color: BsLightColors.textPrimary),
                  child: Padding(padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg), child: stub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the two half-circle notches (in the page colour) and the dashed tear line between them.
class _TearPainter extends CustomPainter {
  _TearPainter({required this.notchColor});
  final Color notchColor;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 10.0;
    final notch = Paint()..color = notchColor;
    canvas.drawCircle(Offset(0, size.height / 2), r, notch);
    canvas.drawCircle(Offset(size.width, size.height / 2), r, notch);
    final dash = Paint()
      ..color = BsLightColors.border
      ..strokeWidth = 2;
    for (var x = r + 8; x < size.width - r - 8; x += 11) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + 6, size.height / 2), dash);
    }
  }

  @override
  bool shouldRepaint(covariant _TearPainter old) => old.notchColor != notchColor;
}
