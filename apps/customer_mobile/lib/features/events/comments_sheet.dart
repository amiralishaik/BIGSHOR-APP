import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'package:bigshor_localization/words.dart';
import '../../core/widgets/report_sheet.dart';
import 'community_repository.dart' hide Row;


/// Comments under a post, oldest first, with a box to add one.
Future<void> showCommentsSheet(BuildContext context, {required String postId, required String eventId}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CommentsSheet(postId: postId, eventId: eventId),
    );

class CommentsSheet extends ConsumerStatefulWidget {
  const CommentsSheet({super.key, required this.postId, required this.eventId});
  final String postId, eventId;

  @override
  ConsumerState<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<CommentsSheet> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _reload() {
    ref.invalidate(postCommentsProvider(widget.postId));
    ref.invalidate(eventFeedProvider(widget.eventId)); // the count under the post
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty || _busy) return;
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).comment(widget.postId, _text.text));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return; // the text stays, so nothing is lost
    _text.clear();
    _reload();
  }

  Future<void> _delete(String id) async {
    final yes = await confirm(context, icon: Icons.delete_outline_rounded, title: words.commentsDeleteThisComment, message: words.commentsItDisappearsForEveryone, action: words.commentsDelete, cancel: words.commentsKeepIt);
    if (!yes || !mounted) return;
    if (await runWithFeedback(context, () => ref.read(communityProvider).deleteComment(id))) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserIdProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: BsSpace.xl), child: Text(words.commentsComments, style: AppTheme.display(24))),
            Expanded(
              child: AsyncView(
                value: ref.watch(postCommentsProvider(widget.postId)),
                onRetry: () => ref.invalidate(postCommentsProvider(widget.postId)),
                isEmpty: (l) => l.isEmpty,
                empty: EmptyState(icon: Icons.mode_comment_outlined, title: words.commentsNoCommentsYet, message: words.commentsBeTheFirstToReply),
                builder: (list) => ListView(
                  padding: const EdgeInsets.symmetric(vertical: BsSpace.sm),
                  children: [
                    for (final c in list)
                      ListTile(
                        leading: ShapeAvatar(seed: c['author_id'] as String, initials: ShapeAvatar.initialsOf(c['author_name'] as String), size: 40),
                        title: Text('${c['author_name']} · ${timeAgo(DateTime.parse(c['created_at'] as String))}', style: Theme.of(context).textTheme.labelLarge),
                        subtitle: LinkedText(c['body'] as String, foldAfter: 8),
                        trailing: c['author_id'] == me
                            ? IconButton(tooltip: words.commentsDeleteMyComment, icon: const Icon(Icons.delete_outline_rounded, size: 20), onPressed: () => _delete(c['id'] as String))
                            : IconButton(tooltip: words.commentsReportThisComment, icon: const Icon(Icons.flag_outlined, size: 20), onPressed: () => showReportSheet(context, type: 'comment', id: c['id'] as String, title: words.commentsReportThisComment)),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, BsSpace.lg),
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 1000,
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => currentLength > 900 ? Text('$currentLength/$maxLength') : null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: words.commentsWriteAComment,
                    suffixIcon: IconButton(tooltip: words.commentsSendComment, onPressed: _busy ? null : _send, icon: const Icon(Icons.send_rounded)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
