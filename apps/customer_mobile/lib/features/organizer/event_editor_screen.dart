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
import 'package:bigshor_localization/words.dart';

/// Refund choices in plain words, stored as windows on the event.
Map<String, ({String label, List<Map<String, int>> windows})> get refundChoices => {
  'flexible': (label: words.eventEditorFlexibleFullRefundUntilA, windows: [{'hours_before': 24, 'percent': 100}]),
  'standard': (label: words.eventEditorStandardFullRefundUntil7, windows: [{'hours_before': 168, 'percent': 100}, {'hours_before': 24, 'percent': 50}]),
  'strict': (label: words.eventEditorStrictHalfBackUntil7, windows: [{'hours_before': 168, 'percent': 50}]),
  'none': (label: words.eventEditorNoRefundsUnlessYouCancel, windows: []),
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
      appBar: AppBar(title: Text(eventId == null ? words.eventEditorNewEvent : words.eventEditorEditEvent)),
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
    final at = await _pick(_start, words.eventEditorStarts);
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
    if (_start == null || _end == null) return words.eventEditorChooseWhenItStartsAnd;
    if (!_end!.isAfter(_start!)) return words.eventEditorTheEndHasToBe;
    if (_online && widget.eventId == null && _link.text.trim().isEmpty) return words.eventEditorAddTheLinkPeopleJoin;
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
    }, done: widget.eventId == null ? words.eventEditorDraftSavedAddTicketsNext : words.eventEditorSaved);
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
    if (await confirm(context, icon: Icons.edit_off_outlined, title: words.eventEditorLeaveWithoutSaving, message: words.eventEditorYourChangesWillBeLost, action: words.eventEditorLeave, cancel: words.eventEditorKeepEditing)) nav.pop();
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
                    decoration: InputDecoration(labelText: words.eventEditorTitle, helperText: _title.text.length > 60 ? words.eventEditorPhonesCutTitlesOffAfter : words.eventEditorSayWhatItIsSuch),
                    validator: (v) => (v ?? '').trim().length < 3 ? words.eventEditorUseAtLeast3Letters : null,
                  ),
                  TextFormField(controller: _summary, maxLength: 280, maxLines: 2, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.eventEditorOneLineSummary, helperText: words.eventEditorShowsOnCardsAndIn)),
                  DropdownButtonFormField<int>(
                    initialValue: categories.any((c) => c.id == _category) ? _category : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: words.eventEditorCategory),
                    items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.name))],
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  if (guide != null) Text(words.eventEditorPeopleWhoComeToThese(guide.expect), style: TextStyle(color: scheme.onSurfaceVariant)),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(words.eventEditorInPerson), icon: const Icon(Icons.place_outlined)),
                      ButtonSegment(value: true, label: Text(words.eventEditorOnline), icon: const Icon(Icons.videocam_outlined)),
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
                      decoration: InputDecoration(labelText: words.eventEditorLinkToJoin, helperText: widget.eventId == null ? words.eventEditorOnlyTicketHoldersGetIt : words.eventEditorLeaveEmptyToKeepThe, helperMaxLines: 2),
                      validator: (v) => (v ?? '').trim().isEmpty || (Uri.tryParse(v!.trim())?.isScheme('https') ?? false) ? null : words.eventEditorUseALinkThatStarts,
                    )
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text((_venue?['name'] as String?) ?? words.eventEditorChooseAVenue),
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
                    Expanded(child: _TimeButton(label: words.eventEditorStarts, at: _start, onTap: _pickStart)),
                    Expanded(
                      child: _TimeButton(
                        label: words.eventEditorEnds,
                        at: _end,
                        onTap: () async {
                          final at = await _pick(_end ?? _start, words.eventEditorEnds);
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
                  if (_start != null && _end != null && _end!.isAfter(_start!)) Text(words.eventEditorLasts(durationLabel(_start!, _end!))),
                  if (_description.text.trim().isEmpty) ...[
                    Text(words.eventEditorStartTheDescriptionFromA),
                    SuggestionChips(
                      label: words.eventEditorDescriptionTemplates,
                      values: [for (final d in BsContent.descriptions) d.name],
                      onPick: (name) => setState(() => _description.text = BsContent.descriptions.firstWhere((d) => d.name == name).body),
                    ),
                  ],
                  TextFormField(controller: _description, minLines: 5, maxLines: 16, maxLength: 5000, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.eventEditorDescription, alignLabelWithHint: true)),
                  TextFormField(
                    controller: _cover,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(labelText: words.eventEditorLinkToACoverPhoto, helperText: words.eventEditorWithoutOneWeDrawArtwork, helperMaxLines: 2),
                    validator: (v) => (v ?? '').trim().isEmpty || (Uri.tryParse(v!.trim())?.isScheme('https') ?? false) ? null : words.eventEditorUseALinkThatStarts,
                  ),
                  Text(words.eventEditorRefunds, style: AppTheme.display(20)),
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
                  FilledButton(onPressed: _busy ? null : _save, child: Text(widget.eventId == null ? words.eventEditorSaveDraft : words.eventEditorSave)),
                  if (widget.eventId == null) Text(words.eventEditorOnlyYourTeamCanSee, textAlign: TextAlign.center),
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
                Text(words.eventEditorAddAVenue, style: AppTheme.display(24)),
                field(_name, words.eventEditorName),
                field(_address, words.eventEditorAddress),
                field(_city, words.eventEditorCity),
                CityChips(controller: _city, onPicked: () => setState(() {})),
                field(_capacity, words.eventEditorHowManyPeopleFitOptional, number: true),
                field(_access, words.eventEditorStepsLiftsAndToiletsOptional, helper: words.eventEditorHelpsPeopleWhoUseA),
                FilledButton(onPressed: ready && !_busy ? _add : null, child: Text(words.eventEditorAddVenue)),
                TextButton(onPressed: () => setState(() => _adding = false), child: Text(words.eventEditorBackToTheList)),
              ]
            : [
                Text(words.eventEditorChooseAVenue, style: AppTheme.display(24)),
                TextField(
                  controller: _find,
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.eventEditorNameOrCity),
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
                              if (s.data!.isEmpty) Text(words.eventEditorNoVenueWithThatName),
                              for (final v in s.data!)
                                ListTile(
                                  title: Text(v['name'] as String),
                                  subtitle: Text([words.eventEditorText(v['address'], v['city']), if (v['capacity'] != null) words.eventEditorFits(v['capacity'])].join('\n')),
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
                  label: Text(words.eventEditorAddANewVenue),
                ),
              ],
      ),
    );
  }
}
