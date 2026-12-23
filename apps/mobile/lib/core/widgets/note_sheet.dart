import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Writes a private note. Resolves to the new text, to an empty string when it is deleted, or to null when closed.
Future<String?> showNoteSheet(BuildContext context, {required String initial, required String hint}) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteEditor(initial: initial, hint: hint),
    );

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({required this.initial, required this.hint});
  final String hint;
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
            Text('Private note', style: AppTheme.display(24)),
            const Text('Only you can see it. It stays on this phone.'),
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: widget.hint),
            ),
            FilledButton(onPressed: () => Navigator.pop(context, _text.text.trim()), child: const Text('Save note')),
            if (widget.initial.isNotEmpty) TextButton(onPressed: () => Navigator.pop(context, ''), child: const Text('Delete note')),
          ],
        ),
      );
}
