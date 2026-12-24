import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/motion.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import '../events/event_repository.dart';
import 'package:bigshor_localization/words.dart';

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
      'ok' => (title: words.scannerWelcomeIn, icon: Icons.check_circle, good: true),
      'already_checked_in' => (title: words.scannerAlreadyCheckedIn, icon: Icons.error, good: false),
      'wrong_event' => (title: words.scannerTicketIsForAnotherEvent, icon: Icons.block, good: false),
      'cancelled' => (title: words.scannerTicketWasCancelled, icon: Icons.block, good: false),
      'invalid_code' => (title: words.scannerThatCodeIsntCompleteIt, icon: Icons.help, good: false),
      'ambiguous_code' => (title: words.scannerTwoTicketsShareThatCode, icon: Icons.help, good: false),
      'invalid_qr' => (title: words.scannerNotABigshorTicket, icon: Icons.help, good: false),
      _ => (title: words.scannerTicketNotFound, icon: Icons.help, good: false),
    };

/// Tickets checked in and sold for one event, across every device at the door.
final doorStatsProvider = FutureProvider.autoDispose.family<({int checkedIn, int total}), String>((ref, eventId) async {
  final r = (await ref.watch(supabaseProvider).rpc('event_door_stats', params: {'p_event': eventId}) as Map).cast<String, dynamic>();
  return (checkedIn: r['checked_in'] as int, total: r['total'] as int);
});

class _ScannerScreenState extends ConsumerState<ScannerScreen> with TickerProviderStateMixin {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  // Result panel: 0 = hidden below the screen, 1 = in place. Unbounded so the spring can overshoot.
  late final AnimationController _panel = AnimationController.unbounded(vsync: this, value: 0);
  // One horizontal shake for an invalid ticket.
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  bool _busy = false;
  String? _result;
  String? _holder;
  DateTime? _scannedAt;
  int _admitted = 0;
  String? _lastCode;
  DateTime _lastSeen = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> _onDetect(BarcodeCapture capture) async {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || _busy) return;
    // The camera sees the same QR many times a second. Handle it again only after it left the view
    // for a few seconds, so staff can re-check someone on purpose.
    final now = DateTime.now();
    final repeat = code == _lastCode && now.difference(_lastSeen) < const Duration(seconds: 3);
    _lastSeen = now;
    if (repeat) return;
    _lastCode = code;
    await _check(() async {
      final res = await ref.read(supabaseProvider).functions.invoke('scan-ticket', body: {'qr': code, 'event_id': widget.eventId});
      return res.data as Map;
    });
  }

  Future<void> _check(Future<Map> Function() request) async {
    setState(() => _busy = true);
    try {
      final data = (await request().timeout(const Duration(seconds: 12))).cast<String, dynamic>();
      if (!mounted) return;
      setState(() {
        _result = data['result'] as String?;
        _holder = data['holder'] as String?;
        _scannedAt = DateTime.now();
        if (_result == 'ok') _admitted++;
      });
      _reveal(good: _result == 'ok');
      ref.invalidate(doorStatsProvider(widget.eventId));
    } catch (e) {
      _lastCode = null; // let the same ticket be tried again straight away
      if (mounted) {
        BsHaptics.heavy();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words.scannerNotCheckedIn(friendlyError(e)))));
      }
    } finally {
      // A short pause so the result can be read before the next scan.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _typeCode() async {
    final code = await showModalBottomSheet<String>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _CodeSheet());
    if (code == null || !mounted) return;
    await _check(() async => await ref.read(supabaseProvider).rpc('check_in_by_code', params: {'p_event': widget.eventId, 'p_code': code}) as Map);
  }

  void _reveal({required bool good}) {
    if (good) {
      BsHaptics.medium();
    } else {
      BsHaptics.heavy();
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
    final stats = ref.watch(doorStatsProvider(widget.eventId)).value;
    final shown = _result == null ? null : describeScanResult(_result!);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect, errorBuilder: (_, error) => _CameraProblem(error: error, onTypeCode: _typeCode)),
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
                          tooltip: words.scannerCloseScanner,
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
                              label: Text(words.scannerTorch),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: BsSpace.md),
                    Text(words.scannerCheckIn, style: AppTheme.display(BsFontSize.headline, color: Colors.white)),
                    if (title != null) Text(title, style: const TextStyle(color: Color(0xFFC9C7DC)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: BsSpace.sm),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        [
                          if (stats != null) words.scannerOfIn(stats.checkedIn, stats.total),
                          _admitted == 1 ? words.scanner1AdmittedOnThisDevice : words.scannerAdmittedOnThisDevice(_admitted),
                        ].join(' · '),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: BsSpace.sm),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white, backgroundColor: const Color(0x33FFFFFF)),
                      onPressed: _busy ? null : _typeCode,
                      icon: const Icon(Icons.keyboard_rounded),
                      label: Text(words.scannerTypeACode),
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

/// Shown instead of a black screen when the camera can't be used.
class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.error, required this.onTypeCode});
  final MobileScannerException error;
  final VoidCallback onTypeCode;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: BsDarkColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(BsSpace.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined, size: 48, color: Colors.white),
              const SizedBox(height: BsSpace.md),
              Text(
                denied ? words.scannerCameraAccessIsOffTurn : words.scannerTheCameraIsntAvailableYou,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: BsSpace.lg),
              FilledButton(onPressed: onTypeCode, child: Text(words.scannerTypeACode)),
            ],
          ),
        ),
      ),
    );
  }
}

/// For cracked screens and flat cameras: the code printed under the QR.
class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _done() {
    if (_code.text.trim().isNotEmpty) Navigator.pop(context, _code.text.trim());
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.md,
          children: [
            Text(words.scannerTypeTheTicketCode, style: AppTheme.display(24)),
            TextField(
              controller: _code,
              autofocus: true,
              autocorrect: false,
              maxLength: 14,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _done(),
              decoration: const InputDecoration(hintText: 'BS-1A2B-3C4D', counterText: ''),
            ),
            FilledButton(onPressed: _done, child: Text(words.scannerCheckIn2)),
          ],
        ),
      );
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(BsSpace.lg),
        decoration: BoxDecoration(color: const Color(0xCC14141F), borderRadius: BorderRadius.circular(BsRadius.card)),
        child: Row(
          children: [
            const Icon(Icons.qr_code_2_rounded, color: Colors.white),
            const SizedBox(width: BsSpace.md),
            Expanded(child: Text(words.scannerPointTheCameraAtA, style: const TextStyle(color: Colors.white))),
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
    final time = scannedAt == null ? '' : words.scannerScanned(DateFormat('h:mm:ss a').format(scannedAt!));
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
                  Text('${good ? words.scannerValid : words.scannerNotAdmitted}$time',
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
