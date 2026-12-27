import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/shape_chip.dart';
import 'package:bigshor_localization/words.dart';
import '../../core/widgets/report_sheet.dart';
import 'community_repository.dart' hide Row;
import 'event_card.dart';
import 'event_repository.dart';


const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);

/// Follow or unfollow, wherever an organizer is shown.
class FollowButton extends ConsumerStatefulWidget {
  const FollowButton({super.key, required this.organizerId, required this.following, required this.onChanged});
  final String organizerId;
  final bool following;
  final VoidCallback onChanged;

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool _busy = false;

  Future<void> _toggle() async {
    final me = ref.read(currentUserIdProvider);
    if (me == null) return;
    setState(() => _busy = true);
    final ok = await runWithFeedback(context, () => ref.read(communityProvider).setFollowing(widget.organizerId, me, !widget.following));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref.invalidate(followedOrganizersProvider);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) => widget.following
      ? OutlinedButton.icon(onPressed: _busy ? null : _toggle, icon: const Icon(Icons.check_rounded, size: 18), label: Text(words.organizerPageFollowing))
      : FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: BsSpace.xl)),
          onPressed: _busy ? null : _toggle,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(words.organizerPageFollow),
        );
}

/// Who runs an event: what they say about themselves, their record and what's coming up.
class OrganizerPageScreen extends ConsumerWidget {
  const OrganizerPageScreen({super.key, required this.organizer});

  /// The id, or the short name used in web links.
  final String organizer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(organizerPageProvider(organizer));
    final o = page.value ?? const {};
    final name = (o['name'] as String?) ?? '';
    return Scaffold(
      appBar: AppBar(actions: [
        if (o.isNotEmpty)
          PopupMenuButton<String>(
            tooltip: words.organizerPageMore,
            onSelected: (v) => v == 'share'
                ? shareTextFrom(context, words.organizerPageOnBIGSHOR(name, 'https://bigshor.com/o/${o['slug']}'))
                : showReportSheet(context, type: 'organizer', id: o['id'] as String, title: words.organizerPageReport2(name)),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'share', child: Text(words.organizerPageShareThisPage)),
              PopupMenuItem(value: 'report', child: Text(words.organizerPageReport)),
            ],
          ),
      ]),
      body: AsyncView(
        value: page,
        onRetry: () => ref.invalidate(organizerPageProvider(organizer)),
        isEmpty: (v) => v.isEmpty,
        empty: EmptyState(icon: Icons.storefront_outlined, title: words.organizerPageThisOrganizerIsntAvailable, message: words.organizerPageTheyMayHaveLeftBIGSHOR),
        builder: (v) => RefreshIndicator(
          onRefresh: () => ref.refresh(organizerPageProvider(organizer).future),
          child: ListView(padding: const EdgeInsets.only(bottom: BsSpace.xxl), children: [ContentWidth(child: _Body(organizer: v, onFollow: () => ref.invalidate(organizerPageProvider(organizer))))]),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.organizer, required this.onFollow});
  final Map<String, dynamic> organizer;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final o = organizer;
    final name = o['name'] as String;
    final events = [for (final e in ref.watch(upcomingEventsProvider).value ?? const []) if (e.organizerId == o['id']) e];
    final since = DateTime.tryParse((o['since'] as String?) ?? '');
    final held = (o['events_held'] as num?)?.toInt() ?? 0, reviews = (o['reviews'] as num?)?.toInt() ?? 0, followers = (o['followers'] as num?)?.toInt() ?? 0;
    final about = (o['description'] as String?)?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: BsSpace.md, children: [
            ShapeAvatar(seed: o['id'] as String, initials: ShapeAvatar.initialsOf(name), size: 84),
            Row(children: [
              Flexible(child: Semantics(header: true, child: Text(name, style: AppTheme.display(BsFontSize.headline)))),
              if (o['verified'] == true) ...[const SizedBox(width: BsSpace.sm), Icon(Icons.verified_rounded, color: theme.colorScheme.primary, semanticLabel: words.organizerPageVerifiedOrganizer)],
            ]),
            if (since != null) Text(words.organizerPageOnBIGSHORSince(formatDay(since)), style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            FollowButton(organizerId: o['id'] as String, following: o['following'] == true, onChanged: onFollow),
            if (about.isNotEmpty) LinkedText(about, foldAfter: 8),
          ]),
        ),
        SectionTitle(words.organizerPageTheirRecord, padding: _pad),
        RowGroup(children: [
          ListTile(leading: const Icon(Icons.event_available_outlined), title: Text(words.organizerPageEventsHeld(held, formatCount(held)))),
          ListTile(leading: const Icon(Icons.group_outlined), title: Text(words.organizerPageFollowers(followers, formatCount(followers)))),
          ListTile(
            leading: const Icon(Icons.star_outline_rounded),
            title: Text(reviews == 0 ? words.organizerPageNoReviewsYet : words.organizerPageOutOf5((o['rating'] as num).toStringAsFixed(1))),
            subtitle: reviews == 0 ? null : Text(words.organizerPageFromReviewsByPeopleWhoWere(reviews, formatCount(reviews))),
          ),
        ]),
        SectionTitle(words.organizerPageComingUp, count: events.isEmpty ? null : events.length, padding: _pad),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: events.isEmpty
              ? Text(words.organizerPageNothingOnSaleRightNowFollow)
              : Column(spacing: BsSpace.lg, children: [for (final e in events) EventCard(event: e)]),
        ),
      ],
    );
  }
}

/// The organizers I follow, and how much each has coming up.
class FollowingScreen extends ConsumerWidget {
  const FollowingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.organizerPageOrganizersYouFollow)),
        body: AsyncView(
          value: ref.watch(followedOrganizersProvider),
          onRetry: () => ref.invalidate(followedOrganizersProvider),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(
            icon: Icons.storefront_outlined,
            title: words.organizerPageYouDontFollowAnyoneYet,
            message: words.organizerPageTapFollowOnAnEventOr,
            actionLabel: words.organizerPageFindEvents,
            onAction: () => context.go('/explore'),
          ),
          builder: (list) => ListView(padding: const EdgeInsets.symmetric(vertical: BsSpace.lg), children: [
            ContentWidth(
              child: RowGroup(children: [
                for (final o in list)
                  ListTile(
                    leading: ShapeAvatar(seed: o['id'] as String, initials: ShapeAvatar.initialsOf(o['name'] as String), size: 44),
                    title: Text(o['name'] as String),
                    subtitle: Text(((o['upcoming'] as num?)?.toInt() ?? 0) == 0 ? words.organizerPageNothingComingUp : words.organizerPageEventsComingUp((o['upcoming'] as num).toInt(), formatCount((o['upcoming'] as num).toInt()))),
                    trailing: IconButton(
                      tooltip: words.organizerPageUnfollow(o['name']),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () async {
                        final me = ref.read(currentUserIdProvider);
                        if (me == null) return;
                        if (await runWithFeedback(context, () => ref.read(communityProvider).setFollowing(o['id'] as String, me, false), done: words.organizerPageUnfollowed)) ref.invalidate(followedOrganizersProvider);
                      },
                    ),
                    onTap: () => context.push('/o/${o['id']}'),
                  ),
              ]),
            ),
          ]),
        ),
      );
}
