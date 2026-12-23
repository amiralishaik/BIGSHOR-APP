import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'host_math.dart';
import 'organizer_repository.dart';

const hostTitlePad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);

/// An event's status as an organizer thinks of it.
String hostStatusLabel(String status, {DateTime? endsAt, DateTime? now}) => switch (status) {
      'draft' => 'Draft',
      'in_review' => 'In review',
      'published' => (endsAt?.isBefore(now ?? DateTime.now()) ?? false) ? 'Ended' : 'Live',
      'cancelled' => 'Cancelled',
      _ => 'Ended',
    };

class HostStatusPill extends StatelessWidget {
  const HostStatusPill({super.key, required this.status, this.endsAt});
  final String status;
  final DateTime? endsAt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = hostStatusLabel(status, endsAt: endsAt);
    final (bg, fg) = switch (label) {
      'Live' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      'Draft' || 'In review' => (BsLightColors.highlight, BsLightColors.onHighlight),
      _ => (scheme.surfaceContainerHighest, scheme.onSurface),
    };
    return StatusPill(label: label, background: bg, foreground: fg);
  }
}

/// Home for people who run events: their pages, their events and the planning tools.
class HostScreen extends ConsumerWidget {
  const HostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgs = ref.watch(myOrganizersProvider);
    final events = ref.watch(hostedEventsProvider).value ?? const [];
    final canCreate = (orgs.value ?? const []).where((o) => o.role != 'scanner').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Host events')),
      floatingActionButton: canCreate.isEmpty
          ? null
          : FloatingActionButton.extended(onPressed: () => context.push('/host/new?org=${canCreate.first.id}'), icon: const Icon(Icons.add_rounded), label: const Text('New event')),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(myOrganizersProvider);
          return ref.refresh(hostedEventsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AsyncView(
                    value: orgs,
                    onRetry: () => ref.invalidate(myOrganizersProvider),
                    isEmpty: (l) => l.isEmpty,
                    empty: EmptyState(
                      icon: Icons.storefront_outlined,
                      title: 'Run your own event',
                      message: 'Make an organizer page first. Then add your event, choose the tickets and send it for review.',
                      actionLabel: 'Make an organizer page',
                      onAction: () => _createOrganizer(context, ref),
                    ),
                    builder: (list) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const SectionTitle('Your pages', padding: hostTitlePad),
                      RowGroup(children: [
                        for (final o in list)
                          ListTile(
                            leading: Icon(o.verified ? Icons.verified_rounded : Icons.storefront_outlined),
                            title: Text(o.name),
                            subtitle: Text([_roleLabel(o.role), if (!o.verified) 'Not verified: free events only'].join(' · ')),
                          ),
                        ListTile(leading: const Icon(Icons.add_rounded), title: const Text('Make another page'), onTap: () => _createOrganizer(context, ref)),
                      ]),
                    ]),
                  ),
                  if (events.isNotEmpty) _HostedEvents(events: events),
                  const SectionTitle('Planning tools', padding: hostTitlePad),
                  RowGroup(children: [
                    _tool(context, Icons.payments_outlined, 'Payout estimator', 'What you earn from a ticket price', '/host/payout'),
                    _tool(context, Icons.qr_code_scanner_rounded, 'Door planner', 'How many phones you need to scan', '/host/door'),
                    _tool(context, Icons.checklist_rounded, 'Planning checklist', '${BsContent.checklist.length} things to do, from two months before to two weeks after', '/host/checklist'),
                  ]),
                  const SectionTitle('Guides for organizers', padding: hostTitlePad),
                  RowGroup(children: [
                    for (final g in BsContent.organizerGuides)
                      ExpansionTile(
                        shape: const Border(),
                        title: Text(g.title),
                        childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [for (final p in g.body) Padding(padding: const EdgeInsets.only(bottom: BsSpace.sm), child: Text(p))],
                      ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _roleLabel(String role) => switch (role) { 'owner' => 'You own this', 'manager' => 'You manage this', _ => 'You scan tickets here' };

  static Widget _tool(BuildContext context, IconData icon, String title, String subtitle, String path) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push(path),
      );

  static Future<void> _createOrganizer(BuildContext context, WidgetRef ref) async {
    final made = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _OrganizerSheet());
    if (made == true) ref.invalidate(myOrganizersProvider);
  }
}

class _HostedEvents extends StatefulWidget {
  const _HostedEvents({required this.events});
  final List<Map<String, dynamic>> events;

  @override
  State<_HostedEvents> createState() => _HostedEventsState();
}

class _HostedEventsState extends State<_HostedEvents> {
  String? _only;

  @override
  Widget build(BuildContext context) {
    String label(Map<String, dynamic> e) => hostStatusLabel(e['status'] as String, endsAt: DateTime.parse(e['ends_at'] as String));
    final counts = <String, int>{};
    for (final e in widget.events) {
      counts.update(label(e), (n) => n + 1, ifAbsent: () => 1);
    }
    final shown = _only == null ? widget.events : widget.events.where((e) => label(e) == _only).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Your events', count: widget.events.length, padding: hostTitlePad),
        if (counts.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.sm),
            child: Wrap(spacing: BsSpace.sm, children: [
              for (final MapEntry(:key, :value) in counts.entries)
                FilterChip(label: Text('$key · $value'), selected: _only == key, onSelected: (on) => setState(() => _only = on ? key : null)),
            ]),
          ),
        RowGroup(children: [
          for (final e in shown)
            ListTile(
              title: Text(e['title'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text([
                formatEventDate(DateTime.parse(e['starts_at'] as String)),
                () {
                  final s = salesOf(((e['ticket_tiers'] as List?) ?? const []).cast<Map<String, dynamic>>());
                  return s.capacity == 0 ? 'No tickets yet' : '${s.sold} of ${s.capacity} booked';
                }(),
              ].join('\n')),
              trailing: HostStatusPill(status: e['status'] as String, endsAt: DateTime.parse(e['ends_at'] as String)),
              onTap: () => context.push('/host/event/${e['id']}'),
            ),
        ]),
      ],
    );
  }
}

class _OrganizerSheet extends ConsumerStatefulWidget {
  const _OrganizerSheet();

  @override
  ConsumerState<_OrganizerSheet> createState() => _OrganizerSheetState();
}

class _OrganizerSheetState extends ConsumerState<_OrganizerSheet> {
  final _name = TextEditingController();
  String _kind = 'individual';
  bool _busy = false;

  static const _kinds = {'individual': 'Just me', 'company': 'Company', 'venue': 'Venue', 'community': 'Community or club'};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(organizerRepositoryProvider).create(_name.text.trim(), slugify(_name.text), _kind), done: 'Your page is ready.');
    if (ok) return nav.pop(true);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final slug = slugify(_name.text);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BsSpace.md,
        children: [
          Text('Make an organizer page', style: AppTheme.display(24)),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 80,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: 'Name people will see', counterText: '', helperText: slug.length < 3 ? 'At least 3 letters' : 'Page address: $slug'),
          ),
          Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
            for (final MapEntry(:key, :value) in _kinds.entries) ChoiceChip(label: Text(value), selected: _kind == key, onSelected: (_) => setState(() => _kind = key)),
          ]),
          const Text('You can run free events straight away. Selling tickets needs a verified page, which our team checks by hand.'),
          FilledButton(onPressed: slug.length < 3 || _busy ? null : _save, child: const Text('Make page')),
        ],
      ),
    );
  }
}
