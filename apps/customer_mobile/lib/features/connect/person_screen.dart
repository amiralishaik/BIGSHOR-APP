import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/note_sheet.dart';
import '../../core/widgets/report_sheet.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import '../profile/profile_sections.dart';
import '../profile/my_pages.dart';
import 'connect_screen.dart';
import 'package:bigshor_localization/words.dart';

final _personProvider = FutureProvider.autoDispose.family<Map<String, dynamic>?, String>(
  (ref, id) => ref.watch(supabaseProvider).from('profiles').select('id, full_name, username, headline, bio, city, avatar_url, is_verified').eq('id', id).maybeSingle(),
);

/// Only the sections this person lets me see come back (row-level security).
final _personSectionsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>(
  (ref, id) => ref.watch(supabaseProvider).from('profile_sections').select('kind, data').eq('profile_id', id).order('sort'),
);

/// My connection row with this person, if there is one.
Map<String, dynamic>? connectionWith(List<Map<String, dynamic>> rows, String personId) =>
    rows.where((r) => r['requester_id'] == personId || r['addressee_id'] == personId).firstOrNull;

/// Connect, Pending, Accept or Message, depending on where the two of you are.
class ConnectButton extends ConsumerStatefulWidget {
  const ConnectButton({super.key, required this.person, this.eventId});
  final Map<String, dynamic> person;

  /// The event you met at, kept with the request.
  final String? eventId;

  @override
  ConsumerState<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends ConsumerState<ConnectButton> {
  bool _busy = false;

  Future<void> _run(String function, Map<String, dynamic> params, String done) async {
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(supabaseProvider).rpc(function, params: params), done: done);
    if (ok) {
      BsHaptics.medium();
      ref.invalidate(connectionsProvider);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _connect() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteSheet(name: (widget.person['full_name'] as String?) ?? words.personThem),
    );
    if (note == null || !mounted) return; // closed without sending
    await _run('send_connection_request', {'p_to': widget.person['id'], 'p_note': note.isEmpty ? null : note, 'p_event': widget.eventId}, words.personRequestSent);
  }

  @override
  Widget build(BuildContext context) {
    final rows = ref.watch(connectionsProvider).value;
    if (rows == null) return const SizedBox.shrink();
    final id = widget.person['id'] as String;
    if (id == ref.watch(currentUserIdProvider)) return const SizedBox.shrink();
    final c = connectionWith(rows, id);
    const small = Size(0, 40);
    if (c == null) return OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: small), onPressed: _busy ? null : _connect, child: Text(words.personConnect));
    final style = FilledButton.styleFrom(minimumSize: small, padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg));
    if (c['status'] == 'accepted') {
      return FilledButton(style: style, onPressed: () => openDirectChat(context, ref, widget.person), child: Text(words.personMessage));
    }
    if (c['requester_id'] == id) {
      return FilledButton(
        style: style,
        onPressed: _busy ? null : () => _run('respond_to_connection', {'p_connection': c['id'], 'p_accept': true}, words.personYoureConnected),
        child: Text(words.personAccept),
      );
    }
    return StatusPill(label: words.personPending, background: BsLightColors.highlight, foreground: BsLightColors.onHighlight);
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.name});
  final String name;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(words.personConnectWith(widget.name), style: AppTheme.display(24)),
            const SizedBox(height: BsSpace.md),
            TextField(
              controller: _note,
              maxLength: 300,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: words.personAddANoteSuchAs),
            ),
            Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
              for (final s in [words.personWeMetAtTheEvent, words.personILikedYourQuestion, words.personIdLoveToHearMore])
                ActionChip(label: Text(s), onPressed: () => _note.text = _note.text.isEmpty ? s : '${_note.text} $s'),
            ]),
            const SizedBox(height: BsSpace.md),
            FilledButton(onPressed: () => Navigator.pop(context, _note.text.trim()), child: Text(words.personSendRequest)),
          ],
        ),
      );
}

/// Someone else's profile: what they've chosen to show me.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key, required this.personId, this.eventId});
  final String personId;
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(_personProvider(personId));
    final sections = ref.watch(_personSectionsProvider(personId)).value ?? const [];
    final theme = Theme.of(context);
    final me = ref.watch(currentUserIdProvider);
    final p = person.value;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (p != null && personId != me)
            PopupMenuButton<String>(
              tooltip: words.personMore,
              onSelected: (v) async {
                final nav = Navigator.of(context);
                switch (v) {
                  case 'share':
                    return shareTextFrom(context, words.personOnBigshor(p['full_name'], BigshorLinks.profile(personId)));
                  case 'copy':
                    return copyText(context, '@${p['username']}', words.personUsernameCopied);
                  case 'safety':
                    context.push('/safety');
                    return;
                }
                if (v == 'report') return showReportSheet(context, type: 'profile', id: personId, title: words.personReport(p['full_name']));
                if (await blockPerson(context, ref, p)) nav.maybePop();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'share', child: Text(words.personShareProfile)),
                PopupMenuItem(value: 'copy', child: Text(words.personCopyUsername)),
                PopupMenuItem(value: 'safety', child: Text(words.personMeetingSafely)),
                PopupMenuItem(value: 'report', child: Text(words.personReport2)),
                PopupMenuItem(value: 'block', child: Text(words.personBlock)),
              ],
            ),
        ],
      ),
      body: AsyncView(
        value: person,
        onRetry: () => ref.invalidate(_personProvider(personId)),
        isEmpty: (v) => v == null,
        empty: EmptyState(icon: Icons.person_off_outlined, title: words.personThisProfileIsntAvailable, message: words.personItMayBePrivateOr),
        builder: (v) => ListView(
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: AlignmentDirectional.centerStart, child: ShapeAvatar.of(v!, size: 96)),
                  const SizedBox(height: BsSpace.md),
                  Row(children: [
                    Flexible(child: Text(v['full_name'] as String, style: AppTheme.display(BsFontSize.headline))),
                    if (v['is_verified'] == true) ...[
                      const SizedBox(width: BsSpace.sm),
                      Icon(Icons.verified_rounded, color: theme.colorScheme.primary, semanticLabel: words.personVerified),
                    ],
                  ]),
                  Text(['@${v['username']}', ?v['city'] as String?].join(' · '), style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                  if (v['headline'] != null) ...[const SizedBox(height: BsSpace.sm), Text(v['headline'] as String, style: theme.textTheme.bodyLarge)],
                  const SizedBox(height: BsSpace.lg),
                  Align(alignment: AlignmentDirectional.centerStart, child: ConnectButton(person: v, eventId: eventId)),
                  if (v['bio'] != null) ...[const SizedBox(height: BsSpace.lg), LinkedText(v['bio'] as String, foldAfter: 8)],
                  ExtrasView(profileId: personId),
                  if (personId != me) InCommon(personId: personId),
                  if (personId != me) _PersonNote(personId: personId),
                  for (final s in sections)
                    if (sectionItems(s).isNotEmpty) ...[
                      SectionTitle(sectionLabels[s['kind']] ?? '', padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
                      for (final item in sectionItems(s)) SectionItemRow(item: item),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A reminder only I can see: where we met, what they asked for.
class _PersonNote extends ConsumerWidget {
  const _PersonNote({required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = ref.watch(personNotesProvider)[personId];
    return Padding(
      padding: const EdgeInsets.only(top: BsSpace.lg),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.sticky_note_2_outlined),
          title: Text(note == null ? words.personAddAPrivateNote : words.personYourNote),
          subtitle: Text(note ?? words.personOnlyOnThisPhoneThey),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () async {
            final text = await showNoteSheet(context, initial: note ?? '', hint: words.personMetAtTheMixerBuilding);
            if (text != null) ref.read(personNotesProvider.notifier).put(personId, text);
          },
        ),
      ),
    );
  }
}
