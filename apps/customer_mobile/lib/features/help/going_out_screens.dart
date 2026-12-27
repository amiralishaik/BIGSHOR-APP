import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/config.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/linked_text.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_localization/words.dart';
import '../events/community_repository.dart' hide Row;
import '../tickets/orders_screen.dart' show ordersProvider;
import 'help_screens.dart';


const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
const _go = Icon(Icons.chevron_right_rounded);

/// Short reads about going out, and good manners once you're there.
class GuidesScreen extends StatelessWidget {
  const GuidesScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(title: words.goingOutGoingOut, children: [
        RowGroup(children: [
          for (final g in BsContent.guides)
            ListTile(title: Text(g.title), subtitle: Text(words.goingOutMinutesToRead(readingMinutes(g.body.join(' ')), formatCount(readingMinutes(g.body.join(' '))))), trailing: _go, onTap: () => context.push('/help/guides/${g.id}')),
        ]),
        SectionTitle(words.goingOutGoodManners, padding: _pad),
        RowGroup(children: [
          for (final e in BsContent.etiquette)
            ListTile(title: Text(BsContent.packingLists.where((l) => l.slug == e.slug).firstOrNull?.name ?? e.slug, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(e.tip)),
        ]),
      ]);
}

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final g = BsContent.guides.where((g) => g.id == id).firstOrNull;
    if (g == null) return ReadingPage(title: words.goingOutGoingOut, children: [EmptyState(icon: Icons.menu_book_outlined, title: words.goingOutThatGuideIsntHere, actionLabel: words.goingOutAllGuides, onAction: () => context.pushReplacement('/help/guides'))]);
    return ReadingPage(title: words.goingOutGoingOut, children: [
      Padding(
        padding: const EdgeInsets.all(BsSpace.lg),
        child: SelectionArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: BsSpace.lg, children: [
            Semantics(header: true, child: Text(g.title, style: AppTheme.display(BsFontSize.headline))),
            Paragraphs(g.body),
          ]),
        ),
      ),
      SectionTitle(words.goingOutReadNext, padding: _pad),
      RowGroup(children: [
        for (final o in BsContent.guides.where((o) => o.id != id).skip(BsContent.guides.indexOf(g) % (BsContent.guides.length - 3)).take(3))
          ListTile(title: Text(o.title), trailing: _go, onTap: () => context.pushReplacement('/help/guides/${o.id}')),
      ]),
    ]);
  }
}

/// Getting around and the weather in every city BIGSHOR has a guide for.
class CityGuidesScreen extends ConsumerStatefulWidget {
  const CityGuidesScreen({super.key});

  @override
  ConsumerState<CityGuidesScreen> createState() => _CityGuidesScreenState();
}

class _CityGuidesScreenState extends ConsumerState<CityGuidesScreen> {
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final shown = [for (final g in BsContent.cityGuides) if (g.name.toLowerCase().contains(_find)) g]..sort((a, b) => a.name.compareTo(b.name));
    final live = {for (final c in ((ref.watch(discoverCountsProvider).value?['cities'] as List?) ?? const [])) if (c is Map) '${c['name']}'.toLowerCase(): (c['count'] as num).toInt()};
    return ReadingPage(title: words.goingOutCityGuides, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
        child: TextField(onChanged: (v) => setState(() => _find = v.trim().toLowerCase()), decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: words.goingOutFindACity)),
      ),
      if (shown.isEmpty)
        EmptyState(icon: Icons.location_off_outlined, title: words.goingOutNoGuideForThatCityYet)
      else
        RowGroup(children: [
          for (final g in shown)
            ExpansionTile(
              key: PageStorageKey(g.name),
              title: Text(g.name),
              subtitle: live[g.name.toLowerCase()] == null ? null : Text(words.goingOutEventsComingUp(live[g.name.toLowerCase()]!, formatCount(live[g.name.toLowerCase()]!))),
              shape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(words.goingOutGettingAround, style: Theme.of(context).textTheme.labelLarge),
                Text(g.gettingAround),
                const SizedBox(height: BsSpace.md),
                Text(words.goingOutWeather, style: Theme.of(context).textTheme.labelLarge),
                Text(g.weather),
                TextButton(onPressed: () => context.go('/explore?q=${Uri.encodeQueryComponent(g.name)}'), child: Text(words.goingOutEventsIn(g.name))),
              ],
            ),
        ]),
    ]);
  }
}

/// Steps for when something goes wrong. Ships with the app, so it opens with no signal.
class WhatIfScreen extends StatelessWidget {
  const WhatIfScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(title: words.goingOutWhatToDoIf, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
          child: NoticeBox(icon: Icons.call_rounded, urgent: true, text: words.goingOutInDangerCall112First, action: TextButton(onPressed: () => callNumber(context, '112'), child: Text(words.goingOutCall))),
        ),
        RowGroup(children: [
          for (final w in BsContent.whatIf)
            ExpansionTile(
              key: PageStorageKey(w.id),
              title: Text(w.title),
              shape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
              children: [
                for (final (i, s) in w.steps.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: BsSpace.sm),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 28, child: Text('${i + 1}.')), Expanded(child: Text(s))]),
                  ),
              ],
            ),
        ]),
      ]);
}

Map<String, String> get supportTopics => {
      'booking': words.goingOutABookingOrTicket,
      'refund': words.goingOutARefund,
      'account': words.goingOutMyAccount,
      'safety': words.goingOutSafety,
      'organizer': words.goingOutHostingEvents,
      'bug': words.goingOutSomethingIsBroken,
      'other': words.goingOutSomethingElse,
    };

/// Write to the BIGSHOR team and read their answers.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key, this.topic});
  final String? topic;

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  late String? _topic = supportTopics.containsKey(widget.topic) ? widget.topic : null;
  String? _order;
  final _body = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send(String me) async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(communityProvider).contactSupport(me, topic: _topic!, body: _body.text, orderId: _order, appVersion: AppConfig.version),
      done: words.goingOutSentTheAnswerShowsUpOn,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) return;
      _body.clear();
      _topic = null;
      _order = null;
    });
    if (ok) ref.invalidate(supportRequestsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserIdProvider);
    if (me == null) {
      return ReadingPage(title: words.goingOutContactUs, children: [
        EmptyState(icon: Icons.login_rounded, title: words.goingOutSignInToWriteToUs, message: words.goingOutCantSignInTheHelpPages, actionLabel: words.goingOutAccountHelp, onAction: () => context.push('/help/topic/account')),
      ]);
    }
    final orders = ref.watch(ordersProvider).value ?? const [];
    final sent = ref.watch(supportRequestsProvider).value ?? const [];
    return ReadingPage(title: words.goingOutContactUs, children: [
      if (_topic == 'safety')
        Padding(padding: const EdgeInsets.all(BsSpace.lg), child: NoticeBox(icon: Icons.call_rounded, urgent: true, text: words.goingOutInDangerRightNowDontWait, action: TextButton(onPressed: () => callNumber(context, '112'), child: Text(words.goingOutCall)))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.md, children: [
          Text(words.goingOutWhatsItAbout, style: Theme.of(context).textTheme.titleMedium),
          Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [for (final t in supportTopics.entries) ChoiceChip(label: Text(t.value), selected: _topic == t.key, onSelected: (_) => setState(() => _topic = t.key))]),
          if ((_topic == 'booking' || _topic == 'refund') && orders.isNotEmpty)
            DropdownButtonFormField<String?>(
              initialValue: _order,
              isExpanded: true,
              decoration: InputDecoration(labelText: words.goingOutWhichOrder),
              items: [
                DropdownMenuItem(value: null, child: Text(words.goingOutNoneOfThese)),
                for (final o in orders) DropdownMenuItem(value: o['id'] as String, child: Text('${(o['events'] as Map?)?['title'] ?? ''} · ${(o['id'] as String).substring(0, 8).toUpperCase()}', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => _order = v,
            ),
          TextField(
            controller: _body,
            minLines: 4,
            maxLines: 10,
            maxLength: 2000,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: words.goingOutWhatHappened, helperText: words.goingOutDontSendPasswordsCardNumbersOr, helperMaxLines: 2, alignLabelWithHint: true),
          ),
          if (asksForSecrets(_body.text)) Text(words.goingOutLeaveOutCodesAndCardNumbers, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          FilledButton(onPressed: _busy || _topic == null || _body.text.trim().length < 10 ? null : () => _send(me), child: Text(words.goingOutSend)),
          Text(words.goingOutWeAddYourAppVersionSo(AppConfig.version), style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      if (sent.isNotEmpty) ...[
        SectionTitle(words.goingOutWhatYouAskedBefore, padding: _pad),
        RowGroup(children: [
          for (final r in sent)
            Padding(
              padding: const EdgeInsets.all(BsSpace.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: BsSpace.sm, children: [
                Text('${supportTopics[r['topic']] ?? supportTopics['other']} · ${timeAgo(DateTime.parse(r['created_at'] as String))}', style: Theme.of(context).textTheme.labelLarge),
                LinkedText(r['body'] as String, foldAfter: 4),
                if (r['reply'] case final String reply)
                  Container(
                    padding: const EdgeInsets.all(BsSpace.md),
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(BsRadius.field)),
                    child: LinkedText(words.goingOutBIGSHOR(reply), style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
                  )
                else
                  Text(r['status'] == 'closed' ? words.goingOutClosed : words.goingOutWaitingForAnAnswer, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
        ]),
      ],
    ]);
  }
}
