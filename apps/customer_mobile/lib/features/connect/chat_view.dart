import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_design_system/haptics.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import '../../core/widgets/report_sheet.dart';
import '../events/community_repository.dart' hide Row;
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'inbox.dart';
import 'package:bigshor_localization/words.dart';

/// Live messages for one conversation (direct or event group), using Supabase Realtime.
final messagesProvider = StreamProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, conversationId) {
  return ref
      .watch(supabaseProvider)
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      .order('created_at', ascending: false)
      .limit(100);
});

/// Names of the people in a group chat, by id. Someone who keeps their profile private is just "Attendee".
final _namesProvider = FutureProvider.autoDispose.family<Map<String, String>, String>((ref, conversationId) async {
  final rows = await ref.watch(supabaseProvider).from('conversation_members').select('profile_id, profiles(full_name)').eq('conversation_id', conversationId);
  return {
    for (final r in rows)
      if (r['profiles'] != null) r['profile_id'] as String: (r['profiles'] as Map)['full_name'] as String,
  };
});

/// The six reactions a message can get.
const chatReactions = ['👍', '❤️', '😂', '🎉', '😮', '🙏'];

/// Reactions counted, most used first: "👍 2".
List<(String emoji, int count)> countReactions(List<Map<String, dynamic>> rows) {
  final counts = <String, int>{};
  for (final r in rows) {
    counts.update(r['emoji'] as String, (n) => n + 1, ifAbsent: () => 1);
  }
  return [for (final e in counts.entries) (e.key, e.value)]..sort((a, b) => b.$2.compareTo(a.$2));
}

/// True when message [i] is the first of its day. The list is newest first.
bool startsNewDay(List<Map<String, dynamic>> newestFirst, int i) {
  if (i == newestFirst.length - 1) return true;
  DateTime at(int n) => DateTime.parse(newestFirst[n]['created_at'] as String);
  return calendarDaysBetween(at(i + 1), at(i)) != 0;
}

class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key, required this.conversationId, this.readOnly = false, this.group = false});
  final String conversationId;
  final bool readOnly;

  /// Event chats show who wrote each message.
  final bool group;

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  late final _drafts = ref.read(draftsProvider.notifier);
  late final _text = TextEditingController(text: ref.read(draftsProvider)[widget.conversationId]);
  final _scroll = ScrollController();
  bool _away = false;
  bool _quick = false;
  bool _sending = false;
  String? _readUpTo;

  @override
  void initState() {
    super.initState();
    _drafts; // read now, because it is needed after this screen is gone
    _scroll.addListener(() {
      final away = _scroll.offset > 600;
      if (away != _away) setState(() => _away = away);
    });
  }

  @override
  void deactivate() {
    // What was typed but not sent is still there next time.
    final id = widget.conversationId, draft = _text.text, drafts = _drafts;
    Future.microtask(() => drafts.put(id, draft));
    super.deactivate();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  /// Puts a suggestion in the box, where it can still be changed.
  void _fill(String s) => setState(() {
        _quick = false;
        final text = _text.text.trim().isEmpty ? s : '${_text.text.trimRight()} $s';
        _text.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
      });

  /// Adds a button back to the newest message once someone has scrolled up.
  Widget _withJump(Widget list) => Stack(children: [
        list,
        if (_away)
          Positioned(
            right: BsSpace.md,
            bottom: BsSpace.md,
            child: FloatingActionButton.small(
              heroTag: null,
              tooltip: words.chatLatestMessage,
              onPressed: () => _scroll.jumpTo(0),
              child: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
          ),
      ]);

  /// Clears the unread count once the newest message has been on screen.
  Future<void> _markRead(List<Map<String, dynamic>> list) async {
    final newest = list.firstOrNull?['id'] as String?;
    if (newest == null || newest == _readUpTo) return;
    _readUpTo = newest;
    try {
      await ref.read(supabaseProvider).rpc('mark_conversation_read', params: {'p_conversation': widget.conversationId});
      if (mounted) ref.invalidate(inboxProvider);
    } catch (_) {
      // Only the unread badge depends on this.
    }
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final db = ref.read(supabaseProvider);
    String? sentId;
    final ok = await runWithFeedback(context, () async {
      final row = await db
          .from('messages')
          .insert({'conversation_id': widget.conversationId, 'sender_id': db.auth.currentUser!.id, 'body': body})
          .select('id')
          .single();
      sentId = row['id'] as String;
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (!ok) return; // the text stays in the box, ready to send again
    _text.clear();
    BsHaptics.tick();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    // Normally the live stream brings the message back at once. Load it if the stream is down.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final arrived = ref.read(messagesProvider(widget.conversationId)).value?.any((m) => m['id'] == sentId) ?? false;
    if (!arrived) ref.invalidate(messagesProvider(widget.conversationId));
  }

  Future<void> _actions(Map<String, dynamic> m, {required bool mine}) async {
    if (m['deleted_at'] != null) return;
    BsHaptics.medium();
    final reactions = ref.read(chatReactionsProvider(widget.conversationId)).value;
    final me = ref.read(currentUserIdProvider);
    final myEmoji = reactions?[m['id']]?.where((r) => r['profile_id'] == me).firstOrNull?['emoji'] as String?;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Left out on servers that don't have reactions yet.
            if (reactions != null && !widget.readOnly)
              Padding(
                padding: const EdgeInsets.only(bottom: BsSpace.md),
                child: Wrap(alignment: WrapAlignment.center, spacing: BsSpace.xs, children: [
                  for (final e in chatReactions)
                    IconButton(
                      tooltip: e == myEmoji ? words.chatViewRemove(e) : words.chatViewReactWith(e),
                      isSelected: e == myEmoji,
                      style: e == myEmoji ? IconButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.primaryContainer) : null,
                      icon: Text(e, style: const TextStyle(fontSize: 26)),
                      onPressed: () => Navigator.pop(c, 'react$e'),
                    ),
                ]),
              ),
            Text(words.chatSent(formatEventDate(DateTime.parse(m['created_at'] as String))), style: Theme.of(c).textTheme.bodySmall),
            ListTile(leading: const Icon(Icons.copy_rounded), title: Text(words.chatCopyText), onTap: () => Navigator.pop(c, 'copy')),
            if (mine)
              ListTile(leading: const Icon(Icons.delete_outline_rounded), title: Text(words.chatDeleteForEveryone), onTap: () => Navigator.pop(c, 'delete'))
            else
              ListTile(leading: const Icon(Icons.flag_outlined), title: Text(words.chatReportMessage), onTap: () => Navigator.pop(c, 'report')),
          ],
        ),
      ),
    );
    if (!mounted) return;
    final id = m['id'] as String;
    if (choice?.startsWith('react') ?? false) {
      final emoji = choice!.substring(5);
      final ok = await runWithFeedback(context, () => ref.read(communityProvider).react(id, me!, emoji == myEmoji ? null : emoji));
      if (ok && mounted) ref.invalidate(chatReactionsProvider(widget.conversationId));
      return;
    }
    switch (choice) {
      case 'copy':
        await copyText(context, m['body'] as String, words.chatMessageCopied);
      case 'report':
        await showReportSheet(context, type: 'message', id: id, title: words.chatReportThisMessage);
      case 'delete':
        final ok = await runWithFeedback(context, () => ref.read(supabaseProvider).rpc('delete_message', params: {'p_message': id}));
        if (ok && mounted) ref.invalidate(messagesProvider(widget.conversationId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserIdProvider);
    final theme = Theme.of(context);
    final messages = ref.watch(messagesProvider(widget.conversationId));
    final names = widget.group ? ref.watch(_namesProvider(widget.conversationId)).value ?? const {} : const <String, String>{};
    final reactions = ref.watch(chatReactionsProvider(widget.conversationId)).value ?? const {};
    // A new message is a good moment to pick up reactions too.
    ref.listen(messagesProvider(widget.conversationId), (a, b) => a?.hasValue ?? false ? ref.invalidate(chatReactionsProvider(widget.conversationId)) : null);
    if (messages.hasValue) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _markRead(messages.value!) : null);
    return Column(
      children: [
        Expanded(
          child: AsyncView(
            value: messages,
            onRetry: () => ref.invalidate(messagesProvider(widget.conversationId)),
            isEmpty: (list) => list.isEmpty,
            empty: SingleChildScrollView(
              child: Column(children: [
                EmptyState(icon: Icons.chat_bubble_outline, title: words.chatSayHello, message: words.chatTapALineToStart),
                if (!widget.readOnly)
                  for (final s in BsContent.starters[widget.group ? 'before' : 'direct']!.take(4))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.sm),
                      child: OutlinedButton(onPressed: () => _fill(s), child: Text(s, textAlign: TextAlign.center)),
                    ),
              ]),
            ),
            builder: (list) => _withJump(ListView.builder(
              controller: _scroll,
              reverse: true,
              padding: const EdgeInsets.all(BsSpace.md),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final m = list[i];
                final mine = m['sender_id'] == me;
                final newDay = startsNewDay(list, i);
                // The name shows once at the top of a run from the same person.
                final showName = widget.group && !mine && (newDay || list[i + 1]['sender_id'] != m['sender_id']);
                final bubble = _Bubble(
                  message: m,
                  mine: mine,
                  reactions: countReactions(reactions[m['id']] ?? const []),
                  sender: showName ? names[m['sender_id']] ?? words.chatAttendee : null,
                  onLongPress: () => _actions(m, mine: mine),
                );
                if (!newDay) return bubble;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: BsSpace.md),
                      child: Text(
                        dayLabel(DateTime.parse(m['created_at'] as String)),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    bubble,
                  ],
                );
              },
            )),
          ),
        ),
        if (widget.readOnly)
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Text(words.chatThisChatIsClosed, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          )
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(BsSpace.xs, BsSpace.sm, BsSpace.sm, BsSpace.sm),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (_quick)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: BsSpace.sm, left: BsSpace.sm),
                    child: Row(spacing: BsSpace.sm, children: [for (final q in BsContent.quickReplies) ActionChip(label: Text(q), onPressed: () => _fill(q))]),
                  ),
                Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: _quick ? words.chatHideQuickReplies : words.chatQuickReplies,
                    isSelected: _quick,
                    onPressed: () => setState(() => _quick = !_quick),
                    icon: const Icon(Icons.bolt_rounded),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) => currentLength > 3800 ? Text('$currentLength/$maxLength') : null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: words.chatMessage,
                        contentPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.md),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(BsRadius.sheet)), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: const BorderRadius.all(Radius.circular(BsRadius.sheet)),
                          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: BsSpace.sm),
                  IconButton.filled(onPressed: _sending ? null : _send, tooltip: words.chatSend, icon: const Icon(Icons.arrow_upward_rounded)),
                ],
              ),
              ]),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine, required this.onLongPress, this.sender, this.reactions = const []});
  final List<(String, int)> reactions;
  final Map<String, dynamic> message;
  final bool mine;
  final String? sender;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final deleted = message['deleted_at'] != null;
    final fg = mine ? scheme.onPrimary : scheme.onSurface;
    // The corner nearest the sender is tucked in.
    const r = Radius.circular(BsRadius.card);
    const tail = Radius.circular(6);
    final shape = BorderRadius.only(topLeft: r, topRight: r, bottomLeft: mine ? r : tail, bottomRight: mine ? tail : r);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Material(
            color: mine ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: shape,
            child: InkWell(
              borderRadius: shape,
              onLongPress: deleted ? null : onLongPress,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.md - 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (sender != null) Text(sender!, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: BsFontSize.label)),
                    if (deleted)
                      Text(words.chatMessageDeleted, style: TextStyle(color: fg, fontStyle: FontStyle.italic))
                    else
                      LinkedText(message['body'] as String, style: TextStyle(color: fg, fontSize: isOnlyEmoji(message['body'] as String) ? 36 : null), linkColor: fg),
                    if (!deleted && !mine && asksForSecrets(message['body'] as String))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
                        child: Text(
                          words.chatTakeCareNeverShareCodes,
                          style: TextStyle(color: scheme.error, fontSize: BsFontSize.label, fontWeight: FontWeight.w700),
                        ),
                      ),
                    Text(
                      formatClock(DateTime.parse(message['created_at'] as String)),
                      style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: BsFontSize.caption),
                    ),
                    if (reactions.isNotEmpty && !deleted)
                      Padding(
                        padding: const EdgeInsets.only(top: BsSpace.xs),
                        child: Wrap(spacing: BsSpace.sm, children: [
                          for (final (emoji, n) in reactions) Text(n == 1 ? emoji : '$emoji $n', semanticsLabel: words.chatViewFromPeople(emoji, n, formatCount(n)), style: TextStyle(color: fg, fontSize: BsFontSize.label)),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Searches the messages already loaded on this phone, newest first.
class ChatSearch extends SearchDelegate<void> {
  ChatSearch(this.messages, this.me) : super(searchFieldLabel: words.chatSearchThisChat);
  final List<Map<String, dynamic>> messages;
  final String? me;

  static List<Map<String, dynamic>> find(List<Map<String, dynamic>> messages, String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ? const [] : [for (final m in messages) if (m['deleted_at'] == null && ((m['body'] as String?) ?? '').toLowerCase().contains(q)) m];
  }

  @override
  List<Widget> buildActions(BuildContext context) => [if (query.isNotEmpty) IconButton(tooltip: words.chatClear, onPressed: () => query = '', icon: const Icon(Icons.close_rounded))];

  @override
  Widget buildLeading(BuildContext context) => BackButton(onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final found = find(messages, query);
    if (query.trim().isEmpty) return EmptyState(icon: Icons.search_rounded, title: words.chatSearchThisChat, message: words.chatLooksThroughTheLast100);
    if (found.isEmpty) return EmptyState(icon: Icons.search_off_rounded, title: words.chatNoMessagesMatchThat);
    return ListView(children: [
      for (final m in found)
        ListTile(
          title: LinkedText(m['body'] as String, foldAfter: 6),
          subtitle: Text('${m['sender_id'] == me ? words.chatYou : ''}${formatEventDate(DateTime.parse(m['created_at'] as String))}'),
          onLongPress: () => copyText(context, m['body'] as String, words.chatMessageCopied),
        ),
    ]);
  }
}
