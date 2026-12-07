import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/supabase.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.g.dart';
import '../events/event_repository.dart';

/// Entry scanner for organizer staff. Each QR is checked by the scan-ticket function,
/// so a ticket can only be used once even with several scanners at the door.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, required this.eventId});
  final String eventId;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

/// What staff see after each scan.
({String title, IconData icon, bool good}) describeScanResult(String result) => switch (result) {
      'ok' => (title: 'Welcome in', icon: Icons.check_circle, good: true),
      'already_checked_in' => (title: 'Already checked in', icon: Icons.error, good: false),
      'wrong_event' => (title: 'Ticket is for another event', icon: Icons.block, good: false),
      'cancelled' => (title: 'Ticket was cancelled', icon: Icons.block, good: false),
      'invalid_qr' => (title: 'Not a BIGSHOR ticket', icon: Icons.help, good: false),
      _ => (title: 'Ticket not found', icon: Icons.help, good: false),
    };

class _ScannerScreenState extends ConsumerState<ScannerScreen> with TickerProviderStateMixin {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  // Result panel: 0 = hidden below the screen, 1 = in place. Unbounded so the spring can overshoot.
  late final AnimationController _panel = AnimationController.unbounded(vsync: this, value: 0);
  // One horizontal shake for an invalid ticket.
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  bool _busy = false;
  String? _result;
  String? _holder;
  DateTime? _scannedAt;
  int _admitted = 0;

  Future<void> _onDetect(BarcodeCapture capture) async {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || _busy) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(supabaseProvider).functions.invoke('scan-ticket', body: {'qr': code, 'event_id': widget.eventId});
      final data = (res.data as Map).cast<String, dynamic>();
      if (!mounted) return;
      setState(() {
        _result = data['result'] as String?;
        _holder = data['holder'] as String?;
        _scannedAt = DateTime.now();
        if (_result == 'ok') _admitted++;
      });
      _reveal(good: _result == 'ok');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      // A short pause so the same person isn't scanned twice while the result shows.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reveal({required bool good}) {
    if (good) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.heavyImpact();
      if (!BsMotionX.reduced(context)) _shake.forward(from: 0);
    }
    _panel.value = 0;
    BsMotionX.springTo(context, _panel, 1, spring: Springs.expressiveDefaultSpatial);
  }

  @override
  void dispose() {
    _controller.dispose();
    _panel.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = ref.watch(eventProvider(widget.eventId)).value?.title;
    final shown = _result == null ? null : describeScanResult(_result!);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            // Dark top scrim so the white controls read over a bright camera image.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [Color(0xCC000000), Color(0x00000000)]),
              ),
            ),
            const Center(child: SizedBox.square(dimension: 260, child: CustomPaint(painter: _FramePainter()))),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(BsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Close scanner',
                          color: Colors.white,
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const Spacer(),
                        ValueListenableBuilder<MobileScannerState>(
                          valueListenable: _controller,
                          builder: (_, state, _) {
                            final on = state.torchState == TorchState.on;
                            return FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: on ? BsLightColors.highlight : const Color(0x33FFFFFF),
                                foregroundColor: on ? BsLightColors.onHighlight : Colors.white,
                                minimumSize: const Size(0, 40),
                              ),
                              onPressed: state.torchState == TorchState.unavailable ? null : _controller.toggleTorch,
                              icon: Icon(on ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded),
                              label: const Text('Torch'),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: BsSpace.md),
                    Text('Check-in', style: AppTheme.display(BsFontSize.headline, color: Colors.white)),
                    if (title != null) Text(title, style: const TextStyle(color: Color(0xFFC9C7DC)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: BsSpace.sm),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _admitted == 1 ? '1 admitted on this device' : '$_admitted admitted on this device',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: BsSpace.lg,
              right: BsSpace.lg,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: BsSpace.lg),
                child: shown == null
                    ? const _Hint()
                    : AnimatedBuilder(
                        animation: Listenable.merge([_panel, _shake]),
                        builder: (_, child) => Transform.translate(
                          offset: Offset(math.sin(_shake.value * math.pi * 6) * 12 * (1 - _shake.value), (1 - _panel.value) * 220),
                          child: child,
                        ),
                        child: _ResultPanel(
                          good: shown.good,
                          icon: shown.icon,
                          title: shown.title,
                          holder: _holder,
                          scannedAt: _scannedAt,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(BsSpace.lg),
        decoration: BoxDecoration(color: const Color(0xCC14141F), borderRadius: BorderRadius.circular(BsRadius.card)),
        child: const Row(
          children: [
            Icon(Icons.qr_code_2_rounded, color: Colors.white),
            SizedBox(width: BsSpace.md),
            Expanded(child: Text('Point the camera at a ticket QR code.', style: TextStyle(color: Colors.white))),
          ],
        ),
      );
}

/// Green for a valid ticket, coral-red for anything else, with when it was scanned.
class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.good, required this.icon, required this.title, this.holder, this.scannedAt});
  final bool good;
  final IconData icon;
  final String title;
  final String? holder;
  final DateTime? scannedAt;

  @override
  Widget build(BuildContext context) {
    final bg = good ? BsLightColors.success : BsLightColors.error;
    final time = scannedAt == null ? '' : ' · scanned ${DateFormat('h:mm:ss a').format(scannedAt!)}';
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(BsSpace.xl),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(BsRadius.sheet)),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: ShapeDecoration(color: Colors.white, shape: MaterialShapeBorder(shape: good ? MaterialShapes.cookie9Sided : MaterialShapes.square)),
              child: Icon(icon, size: 32, color: bg),
            ),
            const SizedBox(width: BsSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${good ? 'VALID' : 'NOT ADMITTED'}$time',
                      style: const TextStyle(color: Colors.white, fontSize: BsFontSize.caption, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
                  const SizedBox(height: 2),
                  Text(title, style: AppTheme.display(22, color: Colors.white)),
                  if (holder != null) Text(holder!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four rounded corner brackets marking where to hold the QR code.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const len = 44.0;
    const r = 24.0;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    Path corner(Offset o, double sx, double sy) => Path()
      ..moveTo(o.dx, o.dy + sy * len)
      ..lineTo(o.dx, o.dy + sy * r)
      ..arcToPoint(Offset(o.dx + sx * r, o.dy), radius: const Radius.circular(r), clockwise: sx * sy > 0)
      ..lineTo(o.dx + sx * len, o.dy);
    canvas.drawPath(corner(Offset.zero, 1, 1), paint);
    canvas.drawPath(corner(Offset(w, 0), -1, 1), paint);
    canvas.drawPath(corner(Offset(0, h), 1, -1), paint);
    canvas.drawPath(corner(Offset(w, h), -1, -1), paint);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) => false;
}
