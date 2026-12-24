import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'package:bigshor_localization/words.dart';

/// Writes a private note, or another short text when [title], [about] and [action] say so. Resolves to the new text, to an empty string when it is deleted, or to null when closed.
Future<String?> showNoteSheet(BuildContext context, {required String initial, required String hint,
        String? title, String? about, String? action, bool canDelete = true}) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteEditor(initial: initial, hint: hint, title: title ?? words.notePrivateNote, about: about ?? words.noteOnlyYouCanSeeIt, action: action ?? words.noteSaveNote, canDelete: canDelete),
    );

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({required this.initial, required this.hint, required this.title, required this.about, required this.action, required this.canDelete});
  final String hint, title, about, action;
  final bool canDelete;
  final String initial;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BsSpace.md,
          children: [
            Text(widget.title, style: AppTheme.display(24)),
            Text(widget.about),
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: widget.hint),
            ),
            FilledButton(onPressed: () => Navigator.pop(context, _text.text.trim()), child: Text(widget.action)),
            if (widget.canDelete && widget.initial.isNotEmpty) TextButton(onPressed: () => Navigator.pop(context, ''), child: Text(words.noteDeleteNote)),
          ],
        ),
      );
}
