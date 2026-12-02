import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';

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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AsyncView(
        value: ref.watch(myProfileProvider),
        onRetry: () => ref.invalidate(myProfileProvider),
        builder: (p) {
          if (p == null) return const SizedBox.shrink(); // the router sends new accounts to onboarding
          final sections = ref.watch(_sectionsProvider).value ?? const [];
          final orgEvents = ref.watch(_myOrganizerEventsProvider).value ?? const [];
          return ListView(
            padding: const EdgeInsets.all(BsSpace.lg),
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 32, child: Text((p['full_name'] as String).characters.first.toUpperCase())),
                  const SizedBox(width: BsSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(child: Text(p['full_name'] as String, style: theme.textTheme.titleLarge)),
                          if (p['is_verified'] == true) ...[
                            const SizedBox(width: BsSpace.xs),
                            Icon(Icons.verified, size: 18, color: theme.colorScheme.primary, semanticLabel: 'Verified'),
                          ],
                        ]),
                        Text('@${p['username']}'),
                        if (p['headline'] != null) Text(p['headline'] as String, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BsSpace.xl),
              Text('Profile sections', style: theme.textTheme.titleMedium),
              const SizedBox(height: BsSpace.xs),
              Text('Choose who sees each part of your profile.', style: theme.textTheme.bodySmall),
              for (final kind in sectionLabels.keys)
                _SectionRow(kind: kind, row: sections.where((s) => s['kind'] == kind).firstOrNull),
              const Divider(height: BsSpace.xxl),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show me in attendee lists by default'),
                subtitle: const Text('You can still change this for each event.'),
                value: p['default_attendee_visibility'] as bool? ?? false,
                onChanged: (v) async {
                  await ref.read(supabaseProvider).from('profiles').update({'default_attendee_visibility': v}).eq('id', p['id'] as String);
                  ref.invalidate(myProfileProvider);
                },
              ),
              if (orgEvents.isNotEmpty) ...[
                const Divider(height: BsSpace.xxl),
                Text('Organizer: check-in', style: theme.textTheme.titleMedium),
                for (final e in orgEvents)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.qr_code_scanner),
                    title: Text(e['title'] as String),
                    subtitle: Text(formatEventDate(DateTime.parse(e['starts_at'] as String))),
                    onTap: () => context.push('/scan/${e['id']}'),
                  ),
              ],
              const Divider(height: BsSpace.xxl),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                onTap: () => ref.read(supabaseProvider).auth.signOut(),
              ),
            ],
          );
        },
      ),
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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(sectionLabels[kind]!),
      subtitle: Text(row == null ? 'Not added yet' : 'Visible to: ${visibilityLabels[current]}'),
      trailing: PopupMenuButton<String>(
        tooltip: 'Who can see ${sectionLabels[kind]}',
        initialValue: current,
        onSelected: (v) => _setVisibility(ref, v),
        itemBuilder: (_) => [for (final e in visibilityLabels.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
        child: const Padding(padding: EdgeInsets.all(BsSpace.sm), child: Icon(Icons.visibility_outlined)),
      ),
    );
  }
}
