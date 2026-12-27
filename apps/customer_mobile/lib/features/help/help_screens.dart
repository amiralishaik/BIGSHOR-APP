import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bigshor_core/config.dart';
import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/words.dart';

typedef HelpArticle = ({String id, String topic, String question, List<String> answer});

/// Articles that contain every word typed, best matches first: words in the question count more than words in the answer.
List<HelpArticle> searchHelp(String query) {
  final words = query.toLowerCase().split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)).where((w) => w.length > 1).toList();
  if (words.isEmpty) return const [];
  final scored = <(int, HelpArticle)>[];
  for (final h in BsContent.help) {
    final q = h.question.toLowerCase(), a = h.answer.join(' ').toLowerCase();
    if (!words.every((w) => q.contains(w) || a.contains(w))) continue;
    scored.add((words.where(q.contains).length, h));
  }
  scored.sort((x, y) => y.$1.compareTo(x.$1));
  return [for (final s in scored) s.$2];
}

const _topicIcons = {
  'start': Icons.flag_outlined,
  'find': Icons.search_rounded,
  'book': Icons.payments_outlined,
  'tickets': Icons.qr_code_2_rounded,
  'refunds': Icons.undo_rounded,
  'people': Icons.people_outline_rounded,
  'privacy': Icons.shield_outlined,
  'account': Icons.person_outline_rounded,
  'host': Icons.storefront_outlined,
};

const _pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
const _go = Icon(Icons.chevron_right_rounded);

/// A plain reading page: app bar, then content at a comfortable width.
class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.only(top: BsSpace.sm, bottom: BsSpace.xxl),
          children: [for (final c in children) ContentWidth(child: SizedBox(width: double.infinity, child: c))],
        ),
      );
}

/// Paragraphs, where lines that start with "- " become bullets.
class Paragraphs extends StatelessWidget {
  const Paragraphs(this.lines, {super.key});
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: BsSpace.md,
      children: [
        for (final l in lines)
          if (l.startsWith('- '))
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExcludeSemantics(child: Text('•  ', style: style)),
              Expanded(child: Text(l.substring(2), style: style)),
            ])
          else
            Text(l, style: style),
      ],
    );
  }
}

/// The help centre. Everything here ships with the app, so it opens with no signal.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typed = _query.text.trim();
    final found = searchHelp(typed);
    return ReadingPage(
      title: words.helpHelp,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: words.helpRefundQrCodePassword,
              suffixIcon: typed.isEmpty
                  ? null
                  : IconButton(tooltip: words.helpClear, icon: const Icon(Icons.close_rounded), onPressed: () => setState(_query.clear)),
            ),
          ),
        ),
        if (typed.length > 1) ...[
          const SizedBox(height: BsSpace.lg),
          if (found.isEmpty)
            EmptyState(icon: Icons.search_off_rounded, title: words.helpNoAnswerFound, message: words.helpTryOneSimplerWordSuch, actionLabel: words.helpAskUs, onAction: () => context.push('/help/contact'))
          else
            RowGroup(children: [for (final h in found) ArticleRow(h)]),
        ] else ...[
          SectionTitle(words.helpTopics, padding: _pad),
          RowGroup(children: [
            for (final t in BsContent.helpTopics)
              ListTile(
                leading: Icon(_topicIcons[t.id] ?? Icons.help_outline_rounded),
                title: Text(t.name),
                subtitle: Text(words.helpAnswers(BsContent.help.where((h) => h.topic == t.id).length)),
                trailing: _go,
                onTap: () => context.push('/help/topic/${t.id}'),
              ),
          ]),
          SectionTitle(words.helpAskedMostOften, padding: _pad),
          RowGroup(children: [
            for (final id in const ['payment-taken-no-ticket', 'cancel-booking', 'offline-tickets', 'code-wont-scan', 'who-sees-profile'])
              ArticleRow(BsContent.help.firstWhere((h) => h.id == id)),
          ]),
          SectionTitle(words.helpMoreHelp, padding: _pad),
          RowGroup(children: [
            for (final (icon, title, path) in [
              (Icons.support_agent_rounded, words.helpContactUs, '/help/contact'),
              (Icons.bolt_rounded, words.helpWhatToDoIf, '/help/what-if'),
              (Icons.nightlife_rounded, words.helpGoingOut, '/help/guides'),
              (Icons.location_city_rounded, words.helpCityGuides, '/help/cities'),
            ])
              ListTile(leading: Icon(icon), title: Text(title), trailing: _go, onTap: () => context.push(path)),
          ]),
          SectionTitle(words.helpStayingSafe, padding: _pad),
          RowGroup(children: [
            ListTile(leading: const Icon(Icons.health_and_safety_outlined), title: Text(words.helpSafetyTipsAndHelplines), trailing: _go, onTap: () => context.push('/safety')),
            ListTile(leading: const Icon(Icons.groups_outlined), title: Text(words.helpCommunityGuidelines), trailing: _go, onTap: () => context.push('/guidelines')),
            ListTile(leading: const Icon(Icons.lock_outline_rounded), title: Text(words.helpYourInformation), trailing: _go, onTap: () => context.push('/your-data')),
            ListTile(leading: const Icon(Icons.menu_book_outlined), title: Text(words.helpWordsWeUse), trailing: _go, onTap: () => context.push('/glossary')),
          ]),
        ],
      ],
    );
  }
}

class ArticleRow extends StatelessWidget {
  const ArticleRow(this.article, {super.key});
  final HelpArticle article;

  @override
  Widget build(BuildContext context) => ListTile(title: Text(article.question), trailing: _go, onTap: () => context.push('/help/a/${article.id}'));
}

class HelpTopicScreen extends StatelessWidget {
  const HelpTopicScreen({super.key, required this.topicId});
  final String topicId;

  @override
  Widget build(BuildContext context) {
    final topic = BsContent.helpTopics.where((t) => t.id == topicId).firstOrNull;
    return ReadingPage(
      title: topic?.name ?? words.helpHelp,
      children: [
        RowGroup(children: [
          for (final h in BsContent.help)
            if (topic == null || h.topic == topic.id) ArticleRow(h),
        ]),
      ],
    );
  }
}

class HelpArticleScreen extends ConsumerWidget {
  const HelpArticleScreen({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = BsContent.help.where((h) => h.id == articleId).firstOrNull;
    if (h == null) {
      return ReadingPage(title: words.helpHelp, children: [
        EmptyState(icon: Icons.help_outline_rounded, title: words.helpThatAnswerHasMoved, actionLabel: words.helpAllHelp, onAction: () => context.pushReplacement('/help')),
      ]);
    }
    final vote = ref.watch(helpVotesProvider)[h.id];
    final related = BsContent.help.where((o) => o.topic == h.topic && o.id != h.id).take(4).toList();
    return ReadingPage(
      title: BsContent.helpTopics.firstWhere((t) => t.id == h.topic).name,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.sm, BsSpace.lg, BsSpace.lg),
          child: SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(h.question, style: AppTheme.display(BsFontSize.headline))),
                const SizedBox(height: BsSpace.lg),
                Paragraphs(h.answer),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: Wrap(
            spacing: BsSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(words.helpDidThisHelp),
              for (final (value, label) in [('yes', words.helpYes), ('no', words.helpNo)])
                ChoiceChip(label: Text(label), selected: vote == value, onSelected: (on) => ref.read(helpVotesProvider.notifier).put(h.id, on ? value : '')),
              if (vote == 'no') ...[Text(words.helpSorryOneOfTheAnswers), TextButton(onPressed: () => context.push('/help/contact'), child: Text(words.helpAskUs))],
            ],
          ),
        ),
        SectionTitle(words.helpRelated, padding: _pad),
        RowGroup(children: [for (final r in related) ArticleRow(r)]),
      ],
    );
  }
}

class GuidelinesScreen extends StatelessWidget {
  const GuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: words.helpCommunityGuidelines,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
            child: Text(words.helpBigshorWorksBecausePeopleFeel),
          ),
          RowGroup(children: [for (final (i, g) in BsContent.guidelines.indexed) _Titled(title: words.helpText(i + 1, g.title), body: g.body)]),
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Text(words.helpBreakARuleAndWe),
          ),
        ],
      );
}

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  static Map<String, String> get _when => {'before': words.helpBeforeYouGo, 'during': words.helpAtTheEvent, 'after': words.helpAfterwards};

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: words.helpStayingSafe,
        children: [
          SectionTitle(words.helpInDangerNowCall, padding: _pad),
          RowGroup(children: [
            for (final h in BsContent.helplines)
              ListTile(
                title: Text(h.name),
                trailing: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg)),
                  onPressed: () => callNumber(context, h.number),
                  icon: const Icon(Icons.call_rounded, size: 18),
                  label: Text(h.number, semanticsLabel: words.helpCall(h.number.split('').join(' '))),
                ),
              ),
          ]),
          for (final w in _when.entries) ...[
            SectionTitle(w.value, padding: _pad),
            RowGroup(children: [
              for (final t in BsContent.safetyTips)
                if (t.when == w.key) _Titled(title: t.title, body: t.body),
            ]),
          ],
        ],
      );
}

/// Opens the phone's dialler with the number filled in. The person still presses call.
Future<void> callNumber(BuildContext context, String number) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(Uri(scheme: 'tel', path: number));
  } catch (_) {
    ok = false;
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(words.helpThisDeviceCantMakeCalls(number))));
}

class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: words.helpWordsWeUse,
        children: [RowGroup(children: [for (final g in BsContent.glossary) _Titled(title: g.term, body: g.meaning)])],
      );
}

class YourDataScreen extends StatelessWidget {
  const YourDataScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: words.helpYourInformation,
        children: [
          RowGroup(children: [for (final d in BsContent.yourData) _Titled(title: d.title, body: d.body)]),
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Text(words.helpThisPageDescribesHowThe, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
        ],
      );
}

class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final versions = {for (final w in BsContent.whatsNew) w.version};
    return ReadingPage(
      title: words.helpWhatsNew,
      children: [
        for (final v in versions) ...[
          SectionTitle(v == AppConfig.version ? words.helpVersionThisOne(v) : words.helpVersion(v), padding: _pad),
          RowGroup(children: [
            for (final w in BsContent.whatsNew)
              if (w.version == v) _Titled(title: w.title, body: w.body),
          ]),
        ],
      ],
    );
  }
}

class _Titled extends StatelessWidget {
  const _Titled({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg, vertical: BsSpace.xs),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(padding: const EdgeInsets.only(top: BsSpace.xs), child: Text(body)),
      );
}
