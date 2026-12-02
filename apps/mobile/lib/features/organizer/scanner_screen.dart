import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';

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

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _busy = false;
  String? _result;
  String? _holder;
  int _admitted = 0;

  Future<void> _onDetect(BarcodeCapture capture) async {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || _busy) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(supabaseProvider).functions.invoke('scan-ticket', body: {'qr': code, 'event_id': widget.eventId});
      final data = (res.data as Map).cast<String, dynamic>();
      setState(() {
        _result = data['result'] as String?;
        _holder = data['holder'] as String?;
        if (_result == 'ok') _admitted++;
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      // A short pause so the same person isn't scanned twice while the result shows.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = _result == null ? null : describeScanResult(_result!);
    return Scaffold(
      appBar: AppBar(title: Text('Check-in · $_admitted admitted')),
      body: Column(
        children: [
          Expanded(child: MobileScanner(controller: _controller, onDetect: _onDetect)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(BsSpace.xl),
            color: shown == null
                ? theme.colorScheme.surfaceContainerHighest
                : shown.good
                    ? Colors.green.shade100
                    : theme.colorScheme.errorContainer,
            child: shown == null
                ? const Text('Point the camera at a ticket QR code.', textAlign: TextAlign.center)
                : Row(
                    children: [
                      Icon(shown.icon, size: 40, color: shown.good ? Colors.green.shade800 : theme.colorScheme.error),
                      const SizedBox(width: BsSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(shown.title, style: theme.textTheme.titleLarge?.copyWith(color: Colors.black87)),
                            if (_holder != null) Text(_holder!, style: const TextStyle(color: Colors.black87)),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
