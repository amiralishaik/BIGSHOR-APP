import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'announce_sheet.dart';
import 'profile_sections.dart';
import 'profile_tools.dart';
import 'settings_screen.dart';
import 'package:bigshor_localization/words.dart';

/// Upcoming events of organizers I belong to, so staff can open the scanner.
final _myOrganizerEventsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  final db = ref.watch(supabaseProvider);
  final orgs = await db.from('organizer_members').select('organizer_id, role').eq('profile_id', me);
  if (orgs.isEmpty) return const [];
  final managed = {for (final o in orgs) if (o['role'] != 'staff' && o['role'] != 'scanner') o['organizer_id']};
  final rows = await db
      .from('events')
      .select('id, title, starts_at, status, organizer_id')
      .inFilter('organizer_id', orgs.map((o) => o['organizer_id']).toList())
      .gt('ends_at', DateTime.now().toUtc().toIso8601String())
      .order('starts_at');
  return [for (final r in rows) {...r, 'can_announce': managed.contains(r['organizer_id'])}];
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AsyncView(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          builder: (p) {
            if (p == null) return const SizedBox.shrink(); // the router sends new accounts to onboarding
            final sections = ref.watch(mySectionsProvider).value ?? const [];
            final orgEvents = ref.watch(_myOrganizerEventsProvider).value ?? const [];
            final settings = <Widget>[
              SectionTitle(words.profileWhoSeesWhat, padding: _titlePad),
              RowGroup(children: [
                for (final kind in sectionLabels.keys) _SectionRow(kind: kind, row: sections.where((s) => s['kind'] == kind).firstOrNull),
              ]),
              SectionTitle(words.profileYouAndGoingOut, padding: _titlePad),
              RowGroup(children: [
                for (final (icon, title, path) in [
                  (Icons.interests_outlined, words.profileInterests, '/profile/interests'),
                  (Icons.badge_outlined, words.profileMoreAboutYou, '/profile/more'),
                  (Icons.storefront_outlined, words.profileFollowing, '/following'),
                  (Icons.insights_rounded, words.profileYourNumbers, '/profile/numbers'),
                  (Icons.handyman_outlined, words.profileToolsForGoingOut, '/tools'),
                ])
                  ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push(path)),
              ]),
              SectionTitle(words.profilePrivacy, padding: _titlePad),
              RowGroup(children: [
                _ProfileSwitch(profile: p, column: 'default_attendee_visibility', title: words.profileShowMeInAttendeeLists, subtitle: words.profileYourDefaultForNewEvents),
                _ProfileSwitch(profile: p, column: 'discoverable', fallback: true, title: words.profileLetPeopleFindMyProfile, subtitle: words.profileOffMeansOnlyConnectionsAnd),
                _ProfileSwitch(profile: p, column: 'marketing_consent', title: words.profileNewsAndOffers, subtitle: words.profileEventTipsFromBigshorBooking),
              ]),
              if (orgEvents.isNotEmpty) ...[
                SectionTitle(words.profileOrganizerCheckIn, count: orgEvents.length, padding: _titlePad),
                RowGroup(children: [for (final e in orgEvents) _ScanRow(event: e)]),
              ],
              SectionTitle(words.profileOrganizers, padding: _titlePad),
              RowGroup(children: [
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(words.profileHostEvents),
                  subtitle: Text(words.profileMakeAnEventSellTickets),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/host'),
                ),
              ]),
              const SizedBox(height: BsSpace.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => confirmSignOut(context, ref),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(words.profileSignOut),
                ),
              ),
            ];
            return LayoutBuilder(builder: (context, c) {
              final twoColumns = c.maxWidth >= 840;
              final hero = Padding(padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg), child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BsSpace.md,
                children: [
                  _ProfileHero(profile: p),
                  Row(spacing: BsSpace.md, children: [
                    Expanded(child: OutlinedButton.icon(onPressed: () => context.push('/my-code'), icon: const Icon(Icons.qr_code_2_rounded), label: Text(words.profileMyCode))),
                    Expanded(child: OutlinedButton.icon(onPressed: () => context.push('/profile/preview'), icon: const Icon(Icons.visibility_outlined), label: Text(words.profilePreview))),
                  ]),
                  if (ref.watch(mySectionsProvider).hasValue) ProfileMeter(profile: p, sections: sections),
                ],
              ));
              return ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  ContentWidth(
                    maxWidth: twoColumns ? 1040 : 720,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ScreenHeader(
                          title: words.profileProfile,
                          trailing: IconButton(tooltip: words.profileSettings, onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings_outlined)),
                        ),
                        if (twoColumns)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 360, child: hero),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: settings)),
                            ],
                          )
                        else ...[
                          hero,
                          ...settings,
                        ],
                      ],
                    ),
                  ),
                ],
              );
            });
          },
        ),
      ),
    );
  }
}

const _titlePad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);

/// Avatar, name and headline on an indigo container card.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile});
  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = profile['full_name'] as String;
    return Container(
      padding: const EdgeInsets.all(BsSpace.xl),
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(BsRadius.sheet)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShapeAvatar.of(profile, size: 84),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: scheme.onPrimaryContainer),
                onPressed: () => context.push('/profile/edit'),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(words.profileEdit),
              ),
            ],
          ),
          const SizedBox(height: BsSpace.lg),
          Row(children: [
            Flexible(child: Text(name, style: AppTheme.display(BsFontSize.headline, color: scheme.onPrimaryContainer))),
            if (profile['is_verified'] == true) ...[
              const SizedBox(width: BsSpace.sm),
              Icon(Icons.verified_rounded, size: 22, color: scheme.primary, semanticLabel: words.profileVerified),
            ],
          ]),
          const SizedBox(height: BsSpace.xs),
          Text('@${profile['username']}', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onPrimaryContainer)),
          if ((profile['city'] as String?)?.isNotEmpty ?? false) Text(profile['city'] as String, style: TextStyle(color: scheme.onPrimaryContainer)),
          if (profile['headline'] != null) ...[
            const SizedBox(height: BsSpace.sm),
            Text(profile['headline'] as String, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
          ],
        ],
      ),
    );
  }
}

class _ScanRow extends StatelessWidget {
  const _ScanRow({required this.event});
  final Map<String, dynamic> event;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: ShapeDecoration(color: BsLightColors.highlight, shape: MaterialShapeBorder(shape: MaterialShapes.gem)),
        child: const Icon(Icons.qr_code_scanner_rounded, color: BsLightColors.onHighlight),
      ),
      title: Text(event['title'] as String, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(formatEventDate(DateTime.parse(event['starts_at'] as String))),
      trailing: event['can_announce'] == true
          ? IconButton(tooltip: words.profileMessageTicketHolders, icon: const Icon(Icons.campaign_outlined), onPressed: () => showAnnounceSheet(context, event))
          : const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push('/scan/${event['id']}'),
    );
  }
}

class _SectionRow extends ConsumerWidget {
  const _SectionRow({required this.kind, required this.row});
  final String kind;
  final Map<String, dynamic>? row;

  Future<void> _setVisibility(BuildContext context, WidgetRef ref, String visibility) =>
      runWithFeedback(context, () => saveSection(ref, kind, row, {'visibility': visibility}));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = (row?['visibility'] as String?) ?? 'connections';
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(sectionLabels[kind]!),
      subtitle: Text(switch (sectionItems(row).length) {
        0 => words.profileTapToAdd,
        1 => sectionItems(row).first['title'] as String,
        final n => words.profileAndMore(sectionItems(row).first['title'], n - 1),
      }, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => context.push('/profile/section/$kind'),
      trailing: PopupMenuButton<String>(
        tooltip: words.profileWhoCanSee(sectionLabels[kind]),
        initialValue: current,
        onSelected: (v) => _setVisibility(context, ref, v),
        itemBuilder: (_) => [for (final e in visibilityLabels.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
        child: Container(
          constraints: const BoxConstraints(maxWidth: 200),
          padding: const EdgeInsets.fromLTRB(BsSpace.md, BsSpace.xs + 2, BsSpace.sm, BsSpace.xs + 2),
          decoration: ShapeDecoration(color: scheme.primaryContainer, shape: const StadiumBorder()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_visibilityIcons[current], size: 16, color: scheme.onPrimaryContainer),
              const SizedBox(width: BsSpace.xs),
              Flexible(
                child: Text(
                  visibilityLabels[current]!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: BsFontSize.label),
                ),
              ),
              Icon(Icons.arrow_drop_down_rounded, color: scheme.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

const _visibilityIcons = {
  'public': Icons.public_rounded,
  'connections': Icons.people_rounded,
  'event_attendees': Icons.confirmation_number_rounded,
  'only_me': Icons.lock_rounded,
};

/// A yes/no setting on my profile. Moves at once, and moves back if saving fails.
class _ProfileSwitch extends ConsumerStatefulWidget {
  const _ProfileSwitch({required this.profile, required this.column, required this.title, required this.subtitle, this.fallback = false});
  final Map<String, dynamic> profile;
  final String column;
  final String title;
  final String subtitle;
  final bool fallback;

  @override
  ConsumerState<_ProfileSwitch> createState() => _ProfileSwitchState();
}

class _ProfileSwitchState extends ConsumerState<_ProfileSwitch> {
  bool? _pending;

  Future<void> _set(bool v) async {
    setState(() => _pending = v);
    final ok = await runWithFeedback(
      context,
      () => ref.read(supabaseProvider).from('profiles').update({widget.column: v}).eq('id', widget.profile['id'] as String),
    );
    if (ok) {
      ref.invalidate(myProfileProvider);
      try {
        await ref.read(myProfileProvider.future);
      } catch (_) {
        return; // saved, but couldn't reload: keep showing the new value
      }
    }
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
        title: Text(widget.title),
        subtitle: Text(widget.subtitle),
        value: _pending ?? widget.profile[widget.column] as bool? ?? widget.fallback,
        onChanged: _pending == null ? _set : null,
      );
}
