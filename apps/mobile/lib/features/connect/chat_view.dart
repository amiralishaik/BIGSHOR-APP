import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/report_sheet.dart';
import '../../core/widgets/screen_header.dart';
import 'inbox.dart';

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
  final _text = TextEditingController();
  bool _sending = false;
  String? _readUpTo;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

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
    HapticFeedback.selectionClick();
    // Normally the live stream brings the message back at once. Load it if the stream is down.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final arrived = ref.read(messagesProvider(widget.conversationId)).value?.any((m) => m['id'] == sentId) ?? false;
    if (!arrived) ref.invalidate(messagesProvider(widget.conversationId));
  }

  Future<void> _actions(Map<String, dynamic> m, {required bool mine}) async {
    if (m['deleted_at'] != null) return;
    HapticFeedback.mediumImpact();
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.copy_rounded), title: const Text('Copy text'), onTap: () => Navigator.pop(c, 'copy')),
            if (mine)
              ListTile(leading: const Icon(Icons.delete_outline_rounded), title: const Text('Delete for everyone'), onTap: () => Navigator.pop(c, 'delete'))
            else
              ListTile(leading: const Icon(Icons.flag_outlined), title: const Text('Report message'), onTap: () => Navigator.pop(c, 'report')),
          ],
        ),
      ),
    );
    if (!mounted) return;
    final id = m['id'] as String;
    switch (choice) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: m['body'] as String));
      case 'report':
        await showReportSheet(context, type: 'message', id: id, title: 'Report this message');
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
    if (messages.hasValue) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _markRead(messages.value!) : null);
    return Column(
      children: [
        Expanded(
          child: AsyncView(
            value: messages,
            onRetry: () => ref.invalidate(messagesProvider(widget.conversationId)),
            isEmpty: (list) => list.isEmpty,
            empty: const EmptyState(icon: Icons.chat_bubble_outline, title: 'Say hello'),
            builder: (list) => ListView.builder(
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
                  sender: showName ? names[m['sender_id']] ?? 'Attendee' : null,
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
            ),
          ),
        ),
        if (widget.readOnly)
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Text('This chat is closed.', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          )
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(BsSpace.md, BsSpace.sm, BsSpace.sm, BsSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) => currentLength > 3800 ? Text('$currentLength/$maxLength') : null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Message',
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
                  IconButton.filled(onPressed: _sending ? null : _send, tooltip: 'Send', icon: const Icon(Icons.arrow_upward_rounded)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine, required this.onLongPress, this.sender});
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
                    Text(
                      deleted ? 'Message deleted' : message['body'] as String,
                      style: TextStyle(color: fg, fontStyle: deleted ? FontStyle.italic : null),
                    ),
                    Text(
                      formatClock(DateTime.parse(message['created_at'] as String)),
                      style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: BsFontSize.caption),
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
