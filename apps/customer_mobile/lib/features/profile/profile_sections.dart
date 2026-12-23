import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';

const sectionLabels = {
  'personal': 'Personal',
  'work': 'Work',
  'education': 'Education',
  'skills': 'Skills',
  'achievements': 'Achievements',
};

const visibilityLabels = {
  'public': 'Everyone',
  'connections': 'Connections',
  'event_attendees': 'People at my events',
  'only_me': 'Only me',
};

/// What each section asks for. Null means that field isn't used.
typedef _Fields = ({String title, String? place, String? years, String empty});
const _fields = <String, _Fields>{
  'personal': (title: 'Something about you', place: null, years: null, empty: 'Languages, interests, or what you do for fun.'),
  'work': (title: 'Job title', place: 'Company', years: 'Years, such as 2021 to now', empty: 'Where you work now, and before.'),
  'education': (title: 'Course or degree', place: 'School or college', years: 'Years, such as 2016 to 2020', empty: 'What you studied, and where.'),
  'skills': (title: 'Skill', place: null, years: null, empty: 'What people can come to you for.'),
  'achievements': (title: 'Achievement', place: 'Given by', years: 'Year', empty: 'Awards, talks, races, anything you\'re proud of.'),
};

/// My own sections, one row per kind.
final mySectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref.watch(supabaseProvider).from('profile_sections').select().eq('profile_id', me).order('sort');
});

/// The entries of a section row. Stored as {"items": [{"title": ..., "place": ..., "years": ...}]}.
List<Map<String, dynamic>> sectionItems(Map<String, dynamic>? row) {
  final items = (row?['data'] as Map?)?['items'];
  return items is List ? [for (final i in items) if (i is Map && i['title'] is String) _normalize(i.cast<String, dynamic>())] : const [];
}

/// Early rows used company, from and to. They read the same as new ones.
Map<String, dynamic> _normalize(Map<String, dynamic> i) {
  final from = i['from'] as String?, to = i['to'] as String?;
  final place = i['place'] ?? i['company'];
  final years = i['years'] ?? (from == null ? null : '$from to ${to ?? 'now'}');
  return {'title': i['title'], 'place': ?place, 'years': ?years};
}

/// Saves the visibility or entries of one of my sections, creating the row the first time.
Future<void> saveSection(WidgetRef ref, String kind, Map<String, dynamic>? row, Map<String, dynamic> values) async {
  final db = ref.read(supabaseProvider);
  if (row == null) {
    await db.from('profile_sections').insert({
      'profile_id': db.auth.currentUser!.id,
      'kind': kind,
      'sort': sectionLabels.keys.toList().indexOf(kind),
      ...values,
    });
  } else {
    await db.from('profile_sections').update(values).eq('id', row['id'] as String);
  }
  ref.invalidate(mySectionsProvider);
}

class SectionItemRow extends StatelessWidget {
  const SectionItemRow({super.key, required this.item, this.trailing, this.onTap});
  final Map<String, dynamic> item;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sub = [item['place'], item['years']].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(item['title'] as String),
      subtitle: sub.isEmpty ? null : Text(sub),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Add, change, reorder and remove the entries of one section.
class SectionEditorScreen extends ConsumerWidget {
  const SectionEditorScreen({super.key, required this.kind});
  final String kind;

  Future<void> _edit(BuildContext context, WidgetRef ref, Map<String, dynamic>? row, int? index) async {
    final items = [...sectionItems(row)];
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ItemSheet(kind: kind, item: index == null ? null : items[index]),
    );
    if (result == null || !context.mounted) return;
    index == null ? items.add(result) : items[index] = result;
    await _save(context, ref, row, items);
  }

  Future<void> _save(BuildContext context, WidgetRef ref, Map<String, dynamic>? row, List<Map<String, dynamic>> items) =>
      runWithFeedback(context, () => saveSection(ref, kind, row, {'data': {'items': items}}));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(mySectionsProvider);
    final row = value.value?.where((s) => s['kind'] == kind).firstOrNull;
    final items = sectionItems(row);
    return Scaffold(
      appBar: AppBar(title: Text(sectionLabels[kind] ?? 'Section')),
      floatingActionButton: value.hasValue && items.length < 20
          ? FloatingActionButton.extended(onPressed: () => _edit(context, ref, row, null), icon: const Icon(Icons.add_rounded), label: const Text('Add'))
          : null,
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(mySectionsProvider),
        builder: (_) => items.isEmpty
            ? EmptyState(icon: Icons.edit_note_rounded, title: 'Nothing here yet', message: _fields[kind]?.empty)
            : ReorderableListView(
                padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, 120),
                onReorderItem: (from, to) {
                  final next = [...items];
                  next.insert(to, next.removeAt(from));
                  _save(context, ref, row, next);
                },
                children: [
                  for (final (i, item) in items.indexed)
                    SectionItemRow(
                      key: ValueKey('$i ${item['title']}'),
                      item: item,
                      onTap: () => _edit(context, ref, row, i),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove ${item['title']}',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => _save(context, ref, row, [...items]..removeAt(i)),
                          ),
                          // Space for the drag handle desktop and web draw on top.
                          const SizedBox(width: BsSpace.lg),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.kind, this.item});
  final String kind;
  final Map<String, dynamic>? item;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late final _title = TextEditingController(text: widget.item?['title'] as String?);
  late final _place = TextEditingController(text: widget.item?['place'] as String?);
  late final _years = TextEditingController(text: widget.item?['years'] as String?);

  @override
  void dispose() {
    for (final c in [_title, _place, _years]) {
      c.dispose();
    }
    super.dispose();
  }

  void _done() {
    if (_title.text.trim().isEmpty) return;
    Navigator.pop(context, <String, dynamic>{
      'title': _title.text.trim(),
      if (_place.text.trim().isNotEmpty) 'place': _place.text.trim(),
      if (_years.text.trim().isNotEmpty) 'years': _years.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = _fields[widget.kind]!;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BsSpace.md,
        children: [
          Text(sectionLabels[widget.kind]!, style: AppTheme.display(24)),
          TextField(
            controller: _title,
            autofocus: true,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: f.title, counterText: ''),
          ),
          if (f.place != null) TextField(controller: _place, maxLength: 100, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: f.place, counterText: '')),
          if (f.years != null) TextField(controller: _years, maxLength: 40, decoration: InputDecoration(labelText: f.years, counterText: '')),
          FilledButton(onPressed: _title.text.trim().isEmpty ? null : _done, child: const Text('Save')),
        ],
      ),
    );
  }
}
