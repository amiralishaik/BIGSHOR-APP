import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'profile_sections.dart';
import 'package:bigshor_localization/words.dart';

/// The parts that make a profile worth reading, whether each is done, and where to fill it in.
List<({String label, bool done, String path})> profileSteps(Map<String, dynamic> profile, List<Map<String, dynamic>> sections) {
  bool has(String column) => ((profile[column] as String?) ?? '').trim().isNotEmpty;
  bool filled(String kind) => sectionItems(sections.where((s) => s['kind'] == kind).firstOrNull).isNotEmpty;
  return [
    (label: words.profileToolsWriteAHeadline, done: has('headline'), path: '/profile/edit'),
    (label: words.profileToolsAddYourCity, done: has('city'), path: '/profile/edit'),
    (label: words.profileToolsSaySomethingAboutYou, done: has('bio'), path: '/profile/edit'),
    (label: words.profileToolsAddAnInterestOrA, done: filled('personal'), path: '/profile/section/personal'),
    (label: words.profileToolsAddYourWorkOrYour, done: filled('work') || filled('education'), path: '/profile/section/work'),
    (label: words.profileToolsAddASkill, done: filled('skills'), path: '/profile/section/skills'),
  ];
}

/// How complete the profile is, with the next thing to add. Gone once everything is there.
class ProfileMeter extends StatelessWidget {
  const ProfileMeter({super.key, required this.profile, required this.sections});
  final Map<String, dynamic> profile;
  final List<Map<String, dynamic>> sections;

  @override
  Widget build(BuildContext context) {
    final steps = profileSteps(profile, sections);
    final done = steps.where((s) => s.done).length;
    if (done == steps.length) return const SizedBox.shrink();
    final next = steps.firstWhere((s) => !s.done);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(next.path),
        child: Padding(
          padding: const EdgeInsets.all(BsSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: BsSpace.sm,
            children: [
              Text(words.profileToolsYourProfileIsOfDone(done, steps.length), style: Theme.of(context).textTheme.titleMedium),
              LinearProgressIndicator(value: done / steps.length, minHeight: 8, borderRadius: BorderRadius.circular(4), semanticsLabel: words.profileToolsProfileProgress),
              Row(children: [Expanded(child: Text(words.profileToolsNext(next.label.toLowerCase()))), const Icon(Icons.chevron_right_rounded)]),
            ],
          ),
        ),
      ),
    );
  }
}

enum Viewer {
  anyone({'public'}),
  attendee({'public', 'event_attendees'}),
  connection({'public', 'event_attendees', 'connections'});

  const Viewer(this.sees);
  String get label => switch (this) {
        Viewer.anyone => words.profileToolsAnyone,
        Viewer.attendee => words.profileToolsPeopleAtMyEvents,
        Viewer.connection => words.profileToolsConnections,
      };

  /// The visibility settings this person gets past. The same rule as on the server.
  final Set<String> sees;
}

/// The sections [viewer] can read. A section nobody chose a setting for is for connections.
List<Map<String, dynamic>> sectionsFor(Viewer viewer, List<Map<String, dynamic>> sections) =>
    [for (final s in sections) if (viewer.sees.contains(s['visibility'] ?? 'connections') && sectionItems(s).isNotEmpty) s];

/// My profile as a stranger, someone at my events, or a connection sees it.
class ProfilePreviewScreen extends ConsumerStatefulWidget {
  const ProfilePreviewScreen({super.key});

  @override
  ConsumerState<ProfilePreviewScreen> createState() => _ProfilePreviewScreenState();
}

class _ProfilePreviewScreenState extends ConsumerState<ProfilePreviewScreen> {
  Viewer _viewer = Viewer.anyone;

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(mySectionsProvider).value ?? const [];
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: Text(words.profileToolsHowOthersSeeYou)),
      body: AsyncView(
        value: ref.watch(myProfileProvider),
        onRetry: () => ref.invalidate(myProfileProvider),
        isEmpty: (p) => p == null,
        empty: EmptyState(icon: Icons.person_outline_rounded, title: words.profileToolsSetUpYourProfileFirst),
        builder: (p) {
          final hidden = _viewer == Viewer.anyone && p!['discoverable'] == false;
          final shown = sectionsFor(_viewer, sections);
          return ListView(
            padding: const EdgeInsets.all(BsSpace.lg),
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
                      for (final v in Viewer.values) ChoiceChip(label: Text(v.label), selected: _viewer == v, onSelected: (_) => setState(() => _viewer = v)),
                    ]),
                    const SizedBox(height: BsSpace.xl),
                    if (hidden)
                      EmptyState(icon: Icons.visibility_off_outlined, title: words.profileToolsTheyCantOpenYourProfile, message: words.profileToolsYouTurnedOffLetPeople)
                    else ...[
                      Align(alignment: AlignmentDirectional.centerStart, child: ShapeAvatar.of(p!, size: 84)),
                      const SizedBox(height: BsSpace.md),
                      Text(p['full_name'] as String, style: AppTheme.display(BsFontSize.headline)),
                      Text(['@${p['username']}', ?p['city'] as String?].join(' · '), style: muted),
                      if (p['headline'] != null) Text(p['headline'] as String, style: Theme.of(context).textTheme.bodyLarge),
                      if (p['bio'] != null) ...[const SizedBox(height: BsSpace.lg), LinkedText(p['bio'] as String)],
                      for (final s in shown) ...[
                        SectionTitle(sectionLabels[s['kind']] ?? '', padding: const EdgeInsets.fromLTRB(0, BsSpace.xl, 0, BsSpace.sm)),
                        for (final i in sectionItems(s)) SectionItemRow(item: i),
                      ],
                      const SizedBox(height: BsSpace.xl),
                      Text(words.profileToolsNeverShownToAnyoneYour, style: muted),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
