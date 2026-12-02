import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';

/// Live messages for one conversation (direct or event group), using Supabase Realtime.
final messagesProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, conversationId) {
  return ref
      .watch(supabaseProvider)
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      .order('created_at', ascending: false)
      .limit(100);
});

class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key, required this.conversationId, this.readOnly = false});
  final String conversationId;
  final bool readOnly;

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  final _text = TextEditingController();

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    _text.clear();
    final db = ref.read(supabaseProvider);
    try {
      await db.from('messages').insert({'conversation_id': widget.conversationId, 'sender_id': db.auth.currentUser!.id, 'body': body});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserIdProvider);
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: AsyncView(
            value: ref.watch(messagesProvider(widget.conversationId)),
            isEmpty: (list) => list.isEmpty,
            empty: const EmptyState(icon: Icons.chat_bubble_outline, title: 'Say hello'),
            builder: (list) => ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(BsSpace.md),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final m = list[i];
                final mine = m['sender_id'] == me;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: BsSpace.xs),
                    padding: const EdgeInsets.symmetric(horizontal: BsSpace.md, vertical: BsSpace.sm),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: mine ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(BsRadius.card),
                    ),
                    child: Text(
                      m['deleted_at'] == null ? m['body'] as String : 'Message deleted',
                      style: TextStyle(color: mine ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.readOnly)
          const Padding(padding: EdgeInsets.all(BsSpace.md), child: Text('This chat is closed.'))
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(BsSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(hintText: 'Message'),
                    ),
                  ),
                  IconButton(onPressed: _send, tooltip: 'Send', icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
