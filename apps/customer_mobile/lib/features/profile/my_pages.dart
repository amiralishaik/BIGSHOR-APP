import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/words.dart';
import '../events/community_repository.dart' hide Row;




/// What I'm into. Used for the events picked for me and for what I share with people I meet.
class InterestsScreen extends ConsumerStatefulWidget {
  const InterestsScreen({super.key});

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  Set<int>? _picked;
  String _find = '';
  bool _busy = false;

  Future<void> _save(Set<int> before) async {
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).setInterests(ref.read(currentUserIdProvider)!, before, _picked!), done: words.myInterestsSaved);
    ref.invalidate(myInterestsProvider);
    ref.invalidate(recommendedProvider);
    if (ok) return nav.pop();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final mine = ref.watch(myInterestsProvider);
    final before = mine.value ?? const <int>{};
    final picked = _picked ?? before;
    return Scaffold(
      appBar: AppBar(title: Text(words.myInterests)),
      body: AsyncView(
        value: ref.watch(interestListProvider),
        onRetry: () {
          ref.invalidate(interestListProvider);
          ref.invalidate(myInterestsProvider);
        },
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(icon: Icons.interests_outlined, title: words.myNoInterestsToChooseFromYet),
        builder: (all) {
          final shown = [for (final i in all) if (i.name.toLowerCase().contains(_find.toLowerCase())) i];
          final groups = {for (final i in shown) i.group};
          return ListView(padding: const EdgeInsets.all(BsSpace.lg), children: [
            ContentWidth(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(words.myPickWhatYouEnjoyWeUse),
                const SizedBox(height: BsSpace.md),
                TextField(onChanged: (v) => setState(() => _find = v.trim()), decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.myFindAnInterest)),
                for (final g in groups) ...[
                  SectionTitle(g, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
                  Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
                    for (final i in shown)
                      if (i.group == g)
                        FilterChip(
                          label: Text(i.name),
                          selected: picked.contains(i.id),
                          onSelected: !mine.hasValue ? null : (on) => setState(() => _picked = on ? {...picked, i.id} : ({...picked}..remove(i.id))),
                        ),
                  ]),
                ],
                if (shown.isEmpty) EmptyState(icon: Icons.search_off_rounded, title: words.myNothingMatchesThat),
              ]),
            ),
          ]);
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BsSpace.lg),
          child: FilledButton(
            onPressed: _busy || _picked == null || (picked.length == before.length && picked.containsAll(before)) ? null : () => _save(before),
            child: Text(picked.isEmpty ? words.mySave : words.mySaveInterests(picked.length, formatCount(picked.length))),
          ),
        ),
      ),
    );
  }
}

/// How much I've been out: counts only, seen by nobody else.
class MyNumbersScreen extends ConsumerWidget {
  const MyNumbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int n(Map<String, dynamic> s, String k) => (s[k] as num?)?.toInt() ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(words.myYourNumbers)),
      body: AsyncView(
        value: ref.watch(myStatsProvider),
        onRetry: () => ref.invalidate(myStatsProvider),
        isEmpty: (s) => s.isEmpty,
        empty: EmptyState(icon: Icons.insights_rounded, title: words.myNothingToCountYet, message: words.myGoToAnEventAndIt),
        builder: (s) => ListView(padding: const EdgeInsets.symmetric(vertical: BsSpace.lg), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              RowGroup(children: [
                for (final (icon, label, value) in [
                  (Icons.event_available_outlined, words.myEventsYouWentTo, n(s, 'attended')),
                  (Icons.upcoming_outlined, words.myEventsComingUp, n(s, 'upcoming')),
                  (Icons.location_city_rounded, words.myCitiesYouWentOutIn, n(s, 'cities')),
                  (Icons.people_outline_rounded, words.myPeopleYouConnectedWith, n(s, 'connections')),
                  (Icons.rate_review_outlined, words.myReviewsYouWrote, n(s, 'reviews')),
                  (Icons.storefront_outlined, words.myOrganizersYouFollow, n(s, 'following')),
                ])
                  ListTile(leading: Icon(icon), title: Text(label), trailing: Text(formatCount(value), style: AppTheme.display(22))),
              ]),
              Padding(padding: const EdgeInsets.all(BsSpace.lg), child: Text(words.myOnlyYouCanSeeThisPage, style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Which notifications to get. Bookings, refunds and cancelled events always come through.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  final _changed = <String, bool>{};

  Future<void> _set(String column, bool on) async {
    setState(() => _changed[column] = on);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).saveNotificationPreferences(ref.read(currentUserIdProvider)!, {column: on}));
    if (!ok && mounted) setState(() => _changed.remove(column));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(words.myNotifications)),
        body: AsyncView(
          value: ref.watch(notificationPreferencesProvider),
          onRetry: () => ref.invalidate(notificationPreferencesProvider),
          builder: (saved) => ListView(padding: const EdgeInsets.symmetric(vertical: BsSpace.lg), children: [
            ContentWidth(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                RowGroup(children: [
                  for (final (column, title, about) in [
                    ('announcements', words.myMessagesFromOrganizers, words.myNewsAboutEventsYouHaveA),
                    ('reminders', words.myReminders, words.myTheDayBeforeShortlyBeforeThe),
                    ('social', words.myPeople, words.myCommentsAnswersAndConnectionRequests),
                    ('organizers', words.myOrganizersYouFollow, words.myWhenTheyPublishANewEvent),
                    ('waitlist', words.myWaitingLists, words.myWhenATicketComesBackFor),
                  ])
                    SwitchListTile(title: Text(title), subtitle: Text(about), value: _changed[column] ?? saved[column] != false, onChanged: (on) => _set(column, on)),
                ]),
                Padding(
                  padding: const EdgeInsets.all(BsSpace.lg),
                  child: NoticeBox(icon: Icons.info_outline_rounded, text: words.myBookingsRefundsChangedTimesAndCancelled),
                ),
              ]),
            ),
          ]),
        ),
      );
}

/// Collects everything stored about me into one file and opens the share sheet.
class DownloadDataScreen extends ConsumerStatefulWidget {
  const DownloadDataScreen({super.key});

  @override
  ConsumerState<DownloadDataScreen> createState() => _DownloadDataScreenState();
}

class _DownloadDataScreenState extends ConsumerState<DownloadDataScreen> {
  bool _busy = false;
  Map<String, dynamic>? _data;

  Future<void> _collect() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final data = await ref.read(communityProvider).exportMyData();
      if (mounted) setState(() => _data = data);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(const JsonEncoder.withIndent('  ').convert(_data)), mimeType: 'application/json')],
      fileNameOverrides: const ['bigshor-my-data.json'],
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: Text(words.myDownloadMyData)),
      body: ListView(padding: const EdgeInsets.all(BsSpace.lg), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.lg, children: [
            Text(words.myOneFileWithWhatBIGSHORKeeps),
            NoticeBox(icon: Icons.lock_outline_rounded, text: words.myTheFileIsPrivateOnlyShare),
            if (data == null)
              FilledButton.icon(onPressed: _busy ? null : _collect, icon: const Icon(Icons.inventory_2_outlined), label: Text(_busy ? words.myCollecting : words.myCollectMyData))
            else ...[
              Text(words.myReadyTheFileHolds),
              RowGroup(children: [
                for (final e in data.entries)
                  if (e.value is List) ListTile(dense: true, title: Text(_heading(e.key)), trailing: Text(formatCount((e.value as List).length))),
              ]),
              FilledButton.icon(onPressed: _share, icon: const Icon(Icons.ios_share_rounded), label: Text(words.mySaveOrShareTheFile)),
            ],
          ]),
        ),
      ]),
    );
  }

  static String _heading(String key) => key.isEmpty ? key : '${key[0].toUpperCase()}${key.substring(1).replaceAll('_', ' ')}';
}

/// Rows about a person: pronouns, languages, what to ask them, and their links.
class ExtrasView extends ConsumerWidget {
  const ExtrasView({super.key, required this.profileId});
  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final x = ref.watch(profileExtrasProvider(profileId)).value ?? const {};
    String? v(String k) => (x[k] as String?)?.trim().isEmpty ?? true ? null : x[k] as String;
    final facts = [
      (Icons.badge_outlined, words.myPronouns, v('pronouns')),
      (Icons.translate_rounded, words.mySpeaks, v('languages')),
      (Icons.forum_outlined, words.myAskMeAbout, v('ask_me_about')),
      (Icons.search_rounded, words.myLookingFor, v('looking_for')),
      (Icons.volunteer_activism_outlined, words.myCanHelpWith, v('can_help_with')),
    ].where((f) => f.$3 != null);
    final links = [
      if (v('website') case final site?) (Icons.language_rounded, prettyUrl(site), site),
      if (v('linkedin') case final id?) (Icons.work_outline_rounded, words.myLinkedIn(id), 'https://www.linkedin.com/in/$id'),
      if (v('instagram') case final id?) (Icons.photo_camera_outlined, words.myInstagram(id), 'https://www.instagram.com/$id'),
    ];
    if (facts.isEmpty && links.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(words.myMoreAboutThem, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (final (icon, label, value) in facts) ListTile(leading: Icon(icon), title: Text(label, style: Theme.of(context).textTheme.labelLarge), subtitle: Text(value!, style: Theme.of(context).textTheme.bodyMedium)),
          for (final (icon, label, url) in links) ListTile(leading: Icon(icon), title: Text(label), trailing: const Icon(Icons.open_in_new_rounded, size: 18), onTap: () => openLink(context, url)),
        ]),
      ),
    ]);
  }
}

/// Events, interests and people I share with someone. Empty while there is nothing.
class InCommon extends ConsumerWidget {
  const InCommon({super.key, required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(personContextProvider(personId)).value ?? const {};
    final events = ((c['events'] as List?) ?? const []).map((e) => (e as Map)['title'] as String).toList();
    final interests = ((c['interests'] as List?) ?? const []).map((e) => '$e').toList();
    final mutual = (c['mutual'] as num?)?.toInt() ?? 0;
    if (events.isEmpty && interests.isEmpty && mutual == 0) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(words.myInCommon, padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
      Card(
        child: Column(children: [
          if (events.isNotEmpty) ListTile(leading: const Icon(Icons.event_outlined), title: Text(words.myEventsYouBothKnow(events.length, formatCount(events.length))), subtitle: Text(events.join(', '))),
          if (interests.isNotEmpty) ListTile(leading: const Icon(Icons.interests_outlined), title: Text(words.mySharedInterests(interests.length, formatCount(interests.length))), subtitle: Text(interests.join(', '))),
          if (mutual > 0) ListTile(leading: const Icon(Icons.people_outline_rounded), title: Text(words.myConnectionsYouShare(mutual, formatCount(mutual)))),
        ]),
      ),
    ]);
  }
}

/// Pronouns, languages, what people can ask me, and links. Everything is optional.
class EditExtrasScreen extends ConsumerWidget {
  const EditExtrasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(words.myMoreAboutYou)),
      body: AsyncView(value: ref.watch(profileExtrasProvider(me)), onRetry: () => ref.invalidate(profileExtrasProvider(me)), builder: (x) => _ExtrasForm(me: me, saved: x)),
    );
  }
}

class _ExtrasForm extends ConsumerStatefulWidget {
  const _ExtrasForm({required this.me, required this.saved});
  final String me;
  final Map<String, dynamic> saved;

  @override
  ConsumerState<_ExtrasForm> createState() => _ExtrasFormState();
}

class _ExtrasFormState extends ConsumerState<_ExtrasForm> {
  final _form = GlobalKey<FormState>();
  static const _columns = ['pronouns', 'languages', 'ask_me_about', 'looking_for', 'can_help_with', 'website', 'linkedin', 'instagram'];
  late final _text = {for (final c in _columns) c: TextEditingController(text: widget.saved[c] as String?)};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// What gets stored for a field, or null when it's empty or can't be read.
  String? _value(String column) {
    final t = _text[column]!.text.trim();
    if (t.isEmpty) return null;
    return switch (column) { 'website' => normalizeWebsite(t), 'linkedin' => t.contains('.') && !t.contains('/') ? null : normalizeHandle(t), 'instagram' => normalizeHandle(t), _ => t };
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).saveExtras(widget.me, {for (final c in _columns) c: _value(c)}), done: words.mySaved);
    if (ok) {
      ref.invalidate(profileExtrasProvider(widget.me));
      return nav.pop();
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _field(String column, String label, int max, {String? hint, bool link = false}) => TextFormField(
        controller: _text[column],
        maxLength: link ? null : max,
        autocorrect: !link,
        keyboardType: link ? TextInputType.url : null,
        textCapitalization: link ? TextCapitalization.none : TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: link ? (v) => (v ?? '').trim().isNotEmpty && _value(column) == null ? words.myThatDoesntLookRightCheckIt : null : null,
      );

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(BsSpace.lg), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
              Text(words.myAllOfThisIsOptionalPeople),
              _field('pronouns', words.myPronouns, 30),
              _field('languages', words.myLanguagesYouSpeak, 120, hint: words.myHindiKannadaEnglish),
              _field('ask_me_about', words.myAskMeAbout, 160, hint: words.myFilmPhotographyMovingCities),
              _field('looking_for', words.myLookingFor, 160, hint: words.myACoFounderATrekkingGroup),
              _field('can_help_with', words.myCanHelpWith, 160, hint: words.myProductDesignPublicSpeaking),
              _field('website', words.myWebsite, 200, hint: 'example.com', link: true),
              _field('linkedin', words.myLinkedInName, 100, link: true),
              _field('instagram', words.myInstagramName, 30, link: true),
              FilledButton(onPressed: _busy ? null : _save, child: Text(words.mySave)),
            ]),
          ),
        ]),
      );
}
