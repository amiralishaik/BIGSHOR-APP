import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/suggestion_chips.dart';
import '../events/categories.dart';
import '../events/event_repository.dart';
import 'organizer_repository.dart';

/// Refund choices in plain words, stored as windows on the event.
const refundChoices = <String, ({String label, List<Map<String, int>> windows})>{
  'flexible': (label: 'Flexible: full refund until a day before', windows: [{'hours_before': 24, 'percent': 100}]),
  'standard': (label: 'Standard: full refund until 7 days before, half until a day before', windows: [{'hours_before': 168, 'percent': 100}, {'hours_before': 24, 'percent': 50}]),
  'strict': (label: 'Strict: half back until 7 days before', windows: [{'hours_before': 168, 'percent': 50}]),
  'none': (label: 'No refunds, unless you cancel the event', windows: []),
};

/// Which choice a stored policy matches, or null for one set another way.
String? refundChoiceOf(Map? policy) {
  final windows = ((policy?['windows'] as List?) ?? const []).cast<Map>();
  String key(List<Map> l) => l.map((w) => '${w['hours_before']}:${w['percent']}').join(',');
  for (final MapEntry(key: name, :value) in refundChoices.entries) {
    if (key(value.windows) == key(windows)) return name;
  }
  return null;
}

/// Makes a new event, or changes one. New events are saved as drafts that nobody else can see.
class EventEditorScreen extends ConsumerWidget {
  const EventEditorScreen({super.key, this.eventId, this.organizerId, this.copyOf});
  final String? eventId;
  final String? organizerId;

  /// Start from the words and settings of this event.
  final String? copyOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = eventId ?? copyOf;
    return Scaffold(
      appBar: AppBar(title: Text(eventId == null ? 'New event' : 'Edit event')),
      body: source == null
          ? _Editor(organizerId: organizerId)
          : AsyncView(value: ref.watch(hostedEventProvider(source)), onRetry: () => ref.invalidate(hostedEventProvider(source)), builder: (row) => _Editor(eventId: eventId, organizerId: row['organizer_id'] as String, from: row)),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({this.eventId, this.organizerId, this.from});
  final String? eventId;
  final String? organizerId;
  final Map<String, dynamic>? from;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.from?['title'] as String?);
  late final _summary = TextEditingController(text: widget.from?['summary'] as String?);
  late final _description = TextEditingController(text: widget.from?['description'] as String?);
  late final _cover = TextEditingController(text: widget.from?['cover_url'] as String?);
  final _link = TextEditingController();
  late int? _category = widget.from?['category_id'] as int?;
  late bool _online = widget.from?['mode'] == 'online';
  late String? _refund = widget.from == null ? 'standard' : refundChoiceOf(widget.from!['refund_policy'] as Map?);
  late Map<String, dynamic>? _venue = widget.from?['venue_id'] == null ? null : {...(widget.from!['venues'] as Map).cast<String, dynamic>(), 'id': widget.from!['venue_id'], 'city': widget.from!['city']};
  late DateTime? _start;
  late DateTime? _end;
  bool _busy = false;
  bool _touched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // A copy keeps everything but the date.
    final keep = widget.eventId != null;
    _start = keep ? DateTime.parse(widget.from!['starts_at'] as String).toLocal() : null;
    _end = keep ? DateTime.parse(widget.from!['ends_at'] as String).toLocal() : null;
  }

  @override
  void dispose() {
    for (final c in [_title, _summary, _description, _cover, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime? now, String help) async {
    final today = DateTime.now();
    final day = await showDatePicker(context: context, firstDate: today.subtract(const Duration(days: 1)), lastDate: DateTime(today.year + 3), initialDate: now ?? today.add(const Duration(days: 14)), helpText: help);
    if (day == null || !mounted) return null;
    final time = await showTimePicker(context: context, initialTime: now == null ? const TimeOfDay(hour: 18, minute: 0) : TimeOfDay.fromDateTime(now), helpText: help);
    return time == null ? null : DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  Future<void> _pickStart() async {
    final at = await _pick(_start, 'Starts');
    if (at == null) return;
    setState(() {
      _touched = true;
      // Moving the start keeps the length.
      final length = _start != null && _end != null ? _end!.difference(_start!) : const Duration(hours: 2);
      _start = at;
      _end = at.add(length);
    });
  }

  String? _problem() {
    if (_start == null || _end == null) return 'Choose when it starts and ends';
    if (!_end!.isAfter(_start!)) return 'The end has to be after the start';
    if (_online && widget.eventId == null && _link.text.trim().isEmpty) return 'Add the link people join with';
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final problem = _problem();
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final repo = ref.read(organizerRepositoryProvider);
    final values = <String, dynamic>{
      'title': _title.text.trim(),
      'summary': text(_summary),
      'description': text(_description),
      'cover_url': text(_cover),
      'category_id': _category,
      'mode': _online ? 'online' : 'offline',
      'venue_id': _online ? null : _venue?['id'],
      'city': _online ? null : _venue?['city'],
      'starts_at': _start!.toUtc().toIso8601String(),
      'ends_at': _end!.toUtc().toIso8601String(),
      if (_refund != null) 'refund_policy': {'windows': refundChoices[_refund]!.windows},
      if (_online && text(_link) != null) 'online_url': text(_link),
    };
    var id = widget.eventId;
    final ok = await runWithFeedback(context, () async {
      if (id == null) {
        // The time keeps two events with the same name apart.
        final slug = '${slugify(_title.text)}-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
        id = await repo.createEvent({...values, 'organizer_id': widget.organizerId, 'slug': slug});
      } else {
        await repo.updateEvent(id!, values);
      }
    }, done: widget.eventId == null ? 'Draft saved. Add tickets next.' : 'Saved.');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _touched = false;
    });
    if (!ok) return;
    ref.invalidate(hostedEventsProvider);
    ref.invalidate(hostedEventProvider(id!));
    ref.invalidate(eventProvider(id!));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // An editor opened from a link has no page behind it.
      widget.eventId != null && context.canPop() ? context.pop() : context.pushReplacement('/host/event/$id');
    });
  }

  Future<void> _leave() async {
    final nav = Navigator.of(context);
    if (await confirm(context, icon: Icons.edit_off_outlined, title: 'Leave without saving?', message: 'Your changes will be lost.', action: 'Leave', cancel: 'Keep editing')) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final chosen = categories.where((c) => c.id == _category).firstOrNull;
    final guide = chosen == null ? null : categoryGuide(slug: chosen.slug, name: chosen.name);
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_touched,
      onPopInvokedWithResult: (popped, _) => popped ? null : _leave(),
      child: Form(
        key: _form,
        onChanged: () => setState(() => _touched = true),
        child: ListView(
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BsSpace.lg,
                children: [
                  TextFormField(
                    controller: _title,
                    maxLength: 140,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: 'Title', helperText: _title.text.length > 60 ? 'Phones cut titles off after about 60 letters' : 'Say what it is, such as "Beginner pottery class"'),
                    validator: (v) => (v ?? '').trim().length < 3 ? 'Use at least 3 letters' : null,
                  ),
                  TextFormField(controller: _summary, maxLength: 280, maxLines: 2, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'One-line summary', helperText: 'Shows on cards and in shared links')),
                  DropdownButtonFormField<int>(
                    initialValue: categories.any((c) => c.id == _category) ? _category : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.name))],
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  if (guide != null) Text('People who come to these expect: ${guide.expect}', style: TextStyle(color: scheme.onSurfaceVariant)),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('In person'), icon: Icon(Icons.place_outlined)),
                      ButtonSegment(value: true, label: Text('Online'), icon: Icon(Icons.videocam_outlined)),
                    ],
                    selected: {_online},
                    onSelectionChanged: (s) => setState(() {
                      _online = s.first;
                      _touched = true;
                    }),
                  ),
                  if (_online)
                    TextFormField(
                      controller: _link,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: 'Link to join', helperText: widget.eventId == null ? 'Only ticket holders get it, 30 minutes before the start' : 'Leave empty to keep the link you saved', helperMaxLines: 2),
                      validator: (v) => (v ?? '').trim().isEmpty || (Uri.tryParse(v!.trim())?.isScheme('https') ?? false) ? null : 'Use a link that starts with https://',
                    )
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text((_venue?['name'] as String?) ?? 'Choose a venue'),
                        subtitle: _venue == null ? null : Text([_venue!['address'], _venue!['city']].whereType<String>().join(', ')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          final v = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _VenueSheet());
                          if (v != null) {
                            setState(() {
                              _venue = v;
                              _touched = true;
                            });
                          }
                        },
                      ),
                    ),
                  Row(spacing: BsSpace.md, children: [
                    Expanded(child: _TimeButton(label: 'Starts', at: _start, onTap: _pickStart)),
                    Expanded(
                      child: _TimeButton(
                        label: 'Ends',
                        at: _end,
                        onTap: () async {
                          final at = await _pick(_end ?? _start, 'Ends');
                          if (at != null) {
                            setState(() {
                              _end = at;
                              _touched = true;
                            });
                          }
                        },
                      ),
                    ),
                  ]),
                  if (_start != null && _end != null && _end!.isAfter(_start!)) Text('Lasts ${durationLabel(_start!, _end!)}'),
                  if (_description.text.trim().isEmpty) ...[
                    const Text('Start the description from a template:'),
                    SuggestionChips(
                      label: 'Description templates',
                      values: [for (final d in BsContent.descriptions) d.name],
                      onPick: (name) => setState(() => _description.text = BsContent.descriptions.firstWhere((d) => d.name == name).body),
                    ),
                  ],
                  TextFormField(controller: _description, minLines: 5, maxLines: 16, maxLength: 5000, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true)),
                  TextFormField(
                    controller: _cover,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Link to a cover photo (optional)', helperText: 'Without one, we draw artwork for your event. Use a photo you may share.', helperMaxLines: 2),
                    validator: (v) => (v ?? '').trim().isEmpty || (Uri.tryParse(v!.trim())?.isScheme('https') ?? false) ? null : 'Use a link that starts with https://',
                  ),
                  Text('Refunds', style: AppTheme.display(20)),
                  RadioGroup<String>(
                    groupValue: _refund,
                    onChanged: (v) => setState(() {
                      _refund = v;
                      _touched = true;
                    }),
                    child: Column(children: [
                      for (final MapEntry(:key, :value) in refundChoices.entries) RadioListTile(value: key, title: Text(value.label), contentPadding: EdgeInsets.zero),
                    ]),
                  ),
                  if (_error != null) Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: scheme.error))),
                  FilledButton(onPressed: _busy ? null : _save, child: Text(widget.eventId == null ? 'Save draft' : 'Save')),
                  if (widget.eventId == null) const Text('Only your team can see a draft.', textAlign: TextAlign.center),
                  const SizedBox(height: BsSpace.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.at, required this.onTap});
  final String label;
  final DateTime? at;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(BsSpace.lg),
          alignment: AlignmentDirectional.centerStart,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.field)),
        ),
        onPressed: onTap,
        child: Text(at == null ? label : [label, ...formatEventDate(at!).split(' · ')].join('\n')),
      );
}

/// Finds a venue already on BIGSHOR, or adds one.
class _VenueSheet extends ConsumerStatefulWidget {
  const _VenueSheet();

  @override
  ConsumerState<_VenueSheet> createState() => _VenueSheetState();
}

class _VenueSheetState extends ConsumerState<_VenueSheet> {
  final _find = TextEditingController();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _capacity = TextEditingController();
  final _access = TextEditingController();
  Timer? _debounce;
  bool _adding = false;
  bool _busy = false;
  late Future<List<Map<String, dynamic>>> _results = ref.read(organizerRepositoryProvider).venues('');

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_find, _name, _address, _city, _capacity, _access]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    Map<String, dynamic>? made;
    final ok = await runWithFeedback(context, () async {
      made = await ref.read(organizerRepositoryProvider).addVenue({
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'capacity': int.tryParse(_capacity.text),
        if (_access.text.trim().isNotEmpty) 'accessibility_notes': _access.text.trim(),
      });
    });
    if (ok) return nav.pop(made);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final ready = [_name, _address, _city].every((c) => c.text.trim().length > 1);
    TextField field(TextEditingController c, String label, {String? helper, bool number = false}) => TextField(
          controller: c,
          keyboardType: number ? TextInputType.number : null,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label, helperText: helper),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BsSpace.md,
        children: _adding
            ? [
                Text('Add a venue', style: AppTheme.display(24)),
                field(_name, 'Name'),
                field(_address, 'Address'),
                field(_city, 'City'),
                CityChips(controller: _city, onPicked: () => setState(() {})),
                field(_capacity, 'How many people fit (optional)', number: true),
                field(_access, 'Steps, lifts and toilets (optional)', helper: 'Helps people who use a wheelchair decide'),
                FilledButton(onPressed: ready && !_busy ? _add : null, child: const Text('Add venue')),
                TextButton(onPressed: () => setState(() => _adding = false), child: const Text('Back to the list')),
              ]
            : [
                Text('Choose a venue', style: AppTheme.display(24)),
                TextField(
                  controller: _find,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Name or city'),
                  onChanged: (v) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 300), () {
                      if (mounted) setState(() => _results = ref.read(organizerRepositoryProvider).venues(v));
                    });
                  },
                ),
                FutureBuilder(
                  future: _results,
                  builder: (_, s) => s.hasError
                      ? Text(friendlyError(s.error!))
                      : !s.hasData
                          ? const Center(child: CircularProgressIndicator())
                          : Column(children: [
                              if (s.data!.isEmpty) const Text('No venue with that name yet.'),
                              for (final v in s.data!)
                                ListTile(
                                  title: Text(v['name'] as String),
                                  subtitle: Text(['${v['address']}, ${v['city']}', if (v['capacity'] != null) 'Fits ${v['capacity']}'].join('\n')),
                                  onTap: () => Navigator.pop(context, v),
                                ),
                            ]),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _adding = true;
                    _name.text = _find.text;
                  }),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a new venue'),
                ),
              ],
      ),
    );
  }
}
