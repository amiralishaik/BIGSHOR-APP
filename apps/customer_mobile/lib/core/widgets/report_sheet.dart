import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';

/// Severity 1 is handled first by moderators (see the reports table).
const _reasons = [
  (label: 'Someone may be in danger', severity: 1),
  (label: 'Harassment or hate', severity: 1),
  (label: 'Scam or fake event', severity: 2),
  (label: 'Spam', severity: 3),
  (label: 'Nudity or sexual content', severity: 2),
  (label: 'Something else', severity: 2),
];

/// Asks what's wrong and sends it to the moderators. [type] is profile, message, post, event or review.
Future<void> showReportSheet(BuildContext context, {required String type, required String id, required String title}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ReportSheet(type: type, id: id, title: title),
    );

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.type, required this.id, required this.title});
  final String type;
  final String id;
  final String title;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final _details = TextEditingController();
  int? _picked;
  bool _busy = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reasons[_picked!];
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final db = ref.read(supabaseProvider);
    final ok = await runWithFeedback(
      context,
      () => db.from('reports').insert({
        'reporter_id': db.auth.currentUser!.id,
        'target_type': widget.type,
        'target_id': widget.id,
        'reason': reason.label,
        'severity': reason.severity,
        if (_details.text.trim().isNotEmpty) 'details': _details.text.trim(),
      }),
      done: 'Thanks. Our moderators will take a look.',
    );
    if (ok) return nav.pop();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(widget.title, style: AppTheme.display(24))),
            const SizedBox(height: BsSpace.xs),
            Text('They won\'t know it was you.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: BsSpace.md),
            RadioGroup<int>(
              groupValue: _picked,
              onChanged: (v) => setState(() => _picked = v),
              child: Column(children: [
                for (final (i, r) in _reasons.indexed) RadioListTile<int>(value: i, title: Text(r.label), contentPadding: EdgeInsets.zero),
              ]),
            ),
            const SizedBox(height: BsSpace.sm),
            TextField(controller: _details, maxLength: 500, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'Anything that helps us (optional)')),
            const SizedBox(height: BsSpace.md),
            FilledButton(onPressed: _picked == null || _busy ? null : _send, child: const Text('Send report')),
          ],
        ),
      );
}
