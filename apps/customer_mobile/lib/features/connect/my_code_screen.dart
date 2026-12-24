import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'package:bigshor_localization/words.dart';

final _uuid = RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$');

/// Where a scanned BIGSHOR link leads inside the app, or null for anything else.
/// Only links on bigshor.com count, so a code printed by someone else can't open anything.
String? pathFromCode(String code) {
  final uri = Uri.tryParse(code.trim());
  if (uri == null || uri.scheme != 'https' || (uri.host != 'bigshor.com' && uri.host != 'www.bigshor.com')) return null;
  final parts = uri.pathSegments;
  if (parts.length != 2 || !_uuid.hasMatch(parts[1])) return null;
  return switch (parts[0]) { 'p' => '/p/${parts[1]}', 'e' => '/e/${parts[1]}', _ => null };
}

/// My profile as a QR code, for someone standing next to me.
class MyCodeScreen extends ConsumerWidget {
  const MyCodeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.myCodeMyCode)),
        body: AsyncView(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          isEmpty: (p) => p == null,
          empty: EmptyState(icon: Icons.qr_code_2_rounded, title: words.myCodeSetUpYourProfileFirst),
          builder: (p) {
            final link = BigshorLinks.profile(p!['id'] as String);
            return ListView(
              padding: const EdgeInsets.all(BsSpace.xl),
              children: [
                ContentWidth(
                  maxWidth: 400,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: BsSpace.md,
                    children: [
                      // Always light: scanners struggle with inverted codes.
                      Container(
                        padding: const EdgeInsets.all(BsSpace.xl),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(BsRadius.sheet)),
                        child: Column(spacing: BsSpace.md, children: [
                          ShapeAvatar.of(p, size: 72),
                          Text(p['full_name'] as String, textAlign: TextAlign.center, style: AppTheme.display(24, color: BsLightColors.textPrimary)),
                          AspectRatio(aspectRatio: 1, child: QrImageView(data: link, padding: EdgeInsets.zero, semanticsLabel: words.myCodeQrCodeForYourProfile)),
                          Text('@${p['username']}', style: const TextStyle(color: BsLightColors.textSecondary, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      Text(words.myCodeAskThemToOpenMy, textAlign: TextAlign.center),
                      FilledButton.icon(onPressed: () => context.push('/scan-code'), icon: const Icon(Icons.qr_code_scanner_rounded), label: Text(words.myCodeScanACode)),
                      OutlinedButton.icon(
                        onPressed: () => shareTextFrom(context, words.myCodeOnBigshor(p['full_name'], link)),
                        icon: const Icon(Icons.ios_share_rounded),
                        label: Text(words.myCodeShareMyProfile),
                      ),
                      TextButton(onPressed: () => copyText(context, link, words.myCodeLinkCopied), child: Text(words.myCodeCopyLink)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
}

/// Reads another member's code, or a code for an event, and opens it.
class ScanCodeScreen extends StatefulWidget {
  const ScanCodeScreen({super.key});

  @override
  State<ScanCodeScreen> createState() => _ScanCodeScreenState();
}

class _ScanCodeScreenState extends State<ScanCodeScreen> {
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;
  String? _problem;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || _done) return;
    final path = pathFromCode(code);
    if (path == null) {
      final text = words.myCodeThatIsntABigshorCode;
      if (_problem != text) setState(() => _problem = text);
      return;
    }
    _done = true;
    BsHaptics.medium();
    context.pushReplacement(path);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(words.myCodeScanACode),
          actions: [IconButton(tooltip: words.myCodeTorch, onPressed: _camera.toggleTorch, icon: const Icon(Icons.flashlight_on_rounded))],
        ),
        body: Column(children: [
          Expanded(
            child: MobileScanner(
              controller: _camera,
              onDetect: _onDetect,
              errorBuilder: (_, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(BsSpace.xl),
                  child: Text(
                    error.errorCode == MobileScannerErrorCode.permissionDenied
                        ? words.myCodeBigshorNeedsTheCameraTo
                        : words.myCodeTheCameraCouldntStartClose,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(BsSpace.xl),
              child: Semantics(
                liveRegion: true,
                child: Text(_problem ?? words.myCodePointYourPhoneAtSomeones, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ]),
      );
}
