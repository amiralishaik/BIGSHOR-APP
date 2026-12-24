import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import '../events/event_repository.dart';
import 'package:bigshor_localization/words.dart';

/// Organizers write to everyone with a ticket. It shows on the event's feed and as a notification.
Future<void> showAnnounceSheet(BuildContext context, Map<String, dynamic> event) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AnnounceSheet(event: event),
    );

class _AnnounceSheet extends ConsumerStatefulWidget {
  const _AnnounceSheet({required this.event});
  final Map<String, dynamic> event;

  @override
  ConsumerState<_AnnounceSheet> createState() => _AnnounceSheetState();
}

class _AnnounceSheetState extends ConsumerState<_AnnounceSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _busy = false;

  /// Templates mark what to fill in as [gate] or [time].
  bool get _hasBlanks => RegExp(r'\[[^\]]+\]').hasMatch('${_title.text} ${_body.text}');
  bool get _ready => _title.text.trim().isNotEmpty && _body.text.trim().isNotEmpty && !_busy;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(eventRepositoryProvider).announce(widget.event['id'] as String, ref.read(currentUserIdProvider)!, _title.text, _body.text),
      done: words.announceSentToEveryoneWithA,
    );
    if (ok) return nav.pop();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.md,
          children: [
            Text(words.announceMessageTicketHolders, style: AppTheme.display(24)),
            Text(words.announceGoesToEveryoneWithA(widget.event['title']), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(spacing: BsSpace.sm, children: [
                for (final t in BsContent.announcements)
                  ActionChip(
                    label: Text(t.name),
                    onPressed: () => setState(() {
                      _title.text = t.title;
                      _body.text = t.body;
                    }),
                  ),
              ]),
            ),
            TextField(
              controller: _title,
              maxLength: 120,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: words.announceTitle, hintText: words.announceDoorsOpenAt6, counterText: ''),
            ),
            TextField(
              controller: _body,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: words.announceMessage),
            ),
            if (_hasBlanks) Text(words.announceFillInThePartsIn, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            FilledButton(onPressed: _ready && !_hasBlanks ? _send : null, child: Text(words.announceSend)),
          ],
        ),
      );
}
