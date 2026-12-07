import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';
import '../../core/widgets/shape_chip.dart';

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

final _sectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  return ref.watch(supabaseProvider).from('profile_sections').select().eq('profile_id', me).order('sort');
});

/// Upcoming events of organizers I belong to, so staff can open the scanner.
final _myOrganizerEventsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  if (me == null) return const [];
  final db = ref.watch(supabaseProvider);
  final orgs = await db.from('organizer_members').select('organizer_id').eq('profile_id', me);
  if (orgs.isEmpty) return const [];
  return db
      .from('events')
      .select('id, title, starts_at, status')
      .inFilter('organizer_id', orgs.map((o) => o['organizer_id']).toList())
      .gt('ends_at', DateTime.now().toUtc().toIso8601String())
      .order('starts_at');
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
            final sections = ref.watch(_sectionsProvider).value ?? const [];
            final orgEvents = ref.watch(_myOrganizerEventsProvider).value ?? const [];
            final settings = <Widget>[
              const SectionTitle('Who sees what', padding: _titlePad),
              _Group(children: [
                for (final kind in sectionLabels.keys) _SectionRow(kind: kind, row: sections.where((s) => s['kind'] == kind).firstOrNull),
              ]),
              const SectionTitle('At events', padding: _titlePad),
              _Group(children: [
                SwitchListTile(
                  title: const Text('Show me in attendee lists'),
                  subtitle: const Text('Your default for new events. You can change it for each event.'),
                  value: p['default_attendee_visibility'] as bool? ?? false,
                  onChanged: (v) async {
                    await ref.read(supabaseProvider).from('profiles').update({'default_attendee_visibility': v}).eq('id', p['id'] as String);
                    ref.invalidate(myProfileProvider);
                  },
                ),
              ]),
              if (orgEvents.isNotEmpty) ...[
                SectionTitle('Organizer check-in', count: orgEvents.length, padding: _titlePad),
                _Group(children: [for (final e in orgEvents) _ScanRow(event: e)]),
              ],
              const SizedBox(height: BsSpace.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => ref.read(supabaseProvider).auth.signOut(),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ),
            ];
            return LayoutBuilder(builder: (context, c) {
              final twoColumns = c.maxWidth >= 840;
              final hero = Padding(padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg), child: _ProfileHero(profile: p));
              return ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  ContentWidth(
                    maxWidth: twoColumns ? 1040 : 720,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ScreenHeader(title: 'Profile'),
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
          ShapeAvatar(seed: (profile['id'] as String?) ?? name, initials: ShapeAvatar.initialsOf(name), size: 84),
          const SizedBox(height: BsSpace.lg),
          Row(children: [
            Flexible(child: Text(name, style: AppTheme.display(BsFontSize.headline, color: scheme.onPrimaryContainer))),
            if (profile['is_verified'] == true) ...[
              const SizedBox(width: BsSpace.sm),
              Icon(Icons.verified_rounded, size: 22, color: scheme.primary, semanticLabel: 'Verified'),
            ],
          ]),
          const SizedBox(height: BsSpace.xs),
          Text('@${profile['username']}', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onPrimaryContainer)),
          if (profile['headline'] != null) ...[
            const SizedBox(height: BsSpace.sm),
            Text(profile['headline'] as String, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
          ],
        ],
      ),
    );
  }
}

/// A rounded card holding a list of rows, inset from the screen edge.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: BsSpace.xs),
            child: Column(children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: BsSpace.lg, endIndent: BsSpace.lg),
                children[i],
              ],
            ]),
          ),
        ),
      );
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
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push('/scan/${event['id']}'),
    );
  }
}

class _SectionRow extends ConsumerWidget {
  const _SectionRow({required this.kind, required this.row});
  final String kind;
  final Map<String, dynamic>? row;

  Future<void> _setVisibility(WidgetRef ref, String visibility) async {
    final db = ref.read(supabaseProvider);
    if (row == null) {
      await db.from('profile_sections').insert({
        'profile_id': db.auth.currentUser!.id,
        'kind': kind,
        'visibility': visibility,
        'sort': sectionLabels.keys.toList().indexOf(kind),
      });
    } else {
      await db.from('profile_sections').update({'visibility': visibility}).eq('id', row!['id'] as String);
    }
    ref.invalidate(_sectionsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = (row?['visibility'] as String?) ?? 'connections';
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(sectionLabels[kind]!),
      subtitle: row == null ? const Text('Not added yet') : null,
      trailing: PopupMenuButton<String>(
        tooltip: 'Who can see ${sectionLabels[kind]}',
        initialValue: current,
        onSelected: (v) => _setVisibility(ref, v),
        itemBuilder: (_) => [for (final e in visibilityLabels.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
        child: Container(
          padding: const EdgeInsets.fromLTRB(BsSpace.md, BsSpace.xs + 2, BsSpace.sm, BsSpace.xs + 2),
          decoration: ShapeDecoration(color: scheme.primaryContainer, shape: const StadiumBorder()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_visibilityIcons[current], size: 16, color: scheme.onPrimaryContainer),
              const SizedBox(width: BsSpace.xs),
              Text(visibilityLabels[current]!, style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: BsFontSize.label)),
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
