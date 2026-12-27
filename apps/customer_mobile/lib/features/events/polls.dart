import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/words.dart';
import 'community_repository.dart' hide Row;


/// Share of the votes in whole percent. 0 while nobody voted.
int pollPercent(int votes, int total) => total <= 0 ? 0 : (votes * 100 / total).round();

/// The answers with the most votes. Empty when the counts are hidden or nobody voted.
Set<String> pollLeaders(List<Map<String, dynamic>> options) {
  final most = options.fold(0, (m, o) => ((o['votes'] as num?)?.toInt() ?? 0) > m ? (o['votes'] as num).toInt() : m);
  return most == 0 ? const {} : {for (final o in options) if (o['votes'] == most) o['id'] as String};
}

/// One poll: tap an answer to vote, or to change your vote until it closes.
/// [onClose] shows a button for the organizer to end it.
class PollCard extends ConsumerStatefulWidget {
  const PollCard({super.key, required this.poll, required this.eventId, this.canVote = true, this.onClose});
  final Map<String, dynamic> poll;
  final String eventId;
  final bool canVote;
  final VoidCallback? onClose;

  @override
  ConsumerState<PollCard> createState() => _PollCardState();
}

class _PollCardState extends ConsumerState<PollCard> {
  String? _sending;

  Future<void> _vote(String option) async {
    if (_sending != null || option == widget.poll['my_option']) return;
    setState(() => _sending = option);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).vote(option));
    if (!mounted) return;
    setState(() => _sending = null);
    if (!ok) return;
    BsHaptics.tick();
    ref.invalidate(eventPollsProvider(widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = widget.poll;
    final closed = p['closed'] == true;
    final options = ((p['options'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final total = (p['total'] as num?)?.toInt() ?? 0;
    final mine = p['my_option'] as String?;
    final leaders = pollLeaders(options);
    final closes = DateTime.tryParse((p['closes_at'] as String?) ?? '');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.sm,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.poll_outlined, color: scheme.primary),
              const SizedBox(width: BsSpace.sm),
              Expanded(child: Text(p['question'] as String, style: theme.textTheme.titleMedium)),
              if (closed) StatusPill(label: words.pollsClosed, background: scheme.surfaceContainerHighest, foreground: scheme.onSurface),
            ]),
            for (final o in options)
              _PollOption(
                label: o['label'] as String,
                votes: (o['votes'] as num?)?.toInt(),
                total: total,
                mine: o['id'] == mine,
                leading: closed && leaders.contains(o['id']),
                busy: _sending == o['id'],
                onTap: closed || !widget.canVote ? null : () => _vote(o['id'] as String),
              ),
            Text(
              [
                words.pollsVotes(total, formatCount(total)),
                if (!closed && closes != null) words.pollsCloses(formatEventDate(closes)),
                if (!closed && mine != null) words.pollsTapAnotherAnswerToChangeYours else if (!closed && widget.canVote) words.pollsResultsShowAfterYouVote,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (widget.onClose != null && !closed)
              Align(alignment: AlignmentDirectional.centerStart, child: TextButton.icon(onPressed: widget.onClose, icon: const Icon(Icons.lock_clock_outlined, size: 18), label: Text(words.pollsCloseThisPoll))),
          ],
        ),
      ),
    );
  }
}

class _PollOption extends StatelessWidget {
  const _PollOption({required this.label, required this.votes, required this.total, required this.mine, required this.leading, required this.busy, this.onTap});
  final String label;
  final int? votes;
  final int total;
  final bool mine, leading, busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = votes == null ? null : pollPercent(votes!, total);
    return Semantics(
      button: onTap != null,
      selected: mine,
      label: percent == null ? label : words.pollsPercent(label, percent),
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(BsRadius.field),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: Stack(children: [
            if (percent != null)
              Positioned.fill(child: FractionallySizedBox(alignment: AlignmentDirectional.centerStart, widthFactor: percent / 100, child: ColoredBox(color: scheme.primaryContainer))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.md),
              child: Row(children: [
                Expanded(child: Text(label, style: TextStyle(fontWeight: mine || leading ? FontWeight.w700 : null))),
                if (mine) Padding(padding: const EdgeInsets.only(left: BsSpace.sm), child: Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary)),
                if (leading) const Padding(padding: EdgeInsets.only(left: BsSpace.sm), child: Icon(Icons.emoji_events_outlined, size: 18)),
                if (percent != null) Padding(padding: const EdgeInsets.only(left: BsSpace.sm), child: Text('$percent%')),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
