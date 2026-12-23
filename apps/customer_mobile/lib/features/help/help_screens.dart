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
      title: 'Help',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
          child: TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: 'Refund, QR code, password…',
              suffixIcon: typed.isEmpty
                  ? null
                  : IconButton(tooltip: 'Clear', icon: const Icon(Icons.close_rounded), onPressed: () => setState(_query.clear)),
            ),
          ),
        ),
        if (typed.length > 1) ...[
          const SizedBox(height: BsSpace.lg),
          if (found.isEmpty)
            const EmptyState(icon: Icons.search_off_rounded, title: 'No answer found', message: 'Try one simpler word, such as "refund" or "ticket".')
          else
            RowGroup(children: [for (final h in found) ArticleRow(h)]),
        ] else ...[
          const SectionTitle('Topics', padding: _pad),
          RowGroup(children: [
            for (final t in BsContent.helpTopics)
              ListTile(
                leading: Icon(_topicIcons[t.id] ?? Icons.help_outline_rounded),
                title: Text(t.name),
                subtitle: Text('${BsContent.help.where((h) => h.topic == t.id).length} answers'),
                trailing: _go,
                onTap: () => context.push('/help/topic/${t.id}'),
              ),
          ]),
          const SectionTitle('Asked most often', padding: _pad),
          RowGroup(children: [
            for (final id in const ['payment-taken-no-ticket', 'cancel-booking', 'offline-tickets', 'code-wont-scan', 'who-sees-profile'])
              ArticleRow(BsContent.help.firstWhere((h) => h.id == id)),
          ]),
          const SectionTitle('Staying safe', padding: _pad),
          RowGroup(children: [
            ListTile(leading: const Icon(Icons.health_and_safety_outlined), title: const Text('Safety tips and helplines'), trailing: _go, onTap: () => context.push('/safety')),
            ListTile(leading: const Icon(Icons.groups_outlined), title: const Text('Community guidelines'), trailing: _go, onTap: () => context.push('/guidelines')),
            ListTile(leading: const Icon(Icons.lock_outline_rounded), title: const Text('Your information'), trailing: _go, onTap: () => context.push('/your-data')),
            ListTile(leading: const Icon(Icons.menu_book_outlined), title: const Text('Words we use'), trailing: _go, onTap: () => context.push('/glossary')),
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
      title: topic?.name ?? 'Help',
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
      return ReadingPage(title: 'Help', children: [
        EmptyState(icon: Icons.help_outline_rounded, title: 'That answer has moved', actionLabel: 'All help', onAction: () => context.pushReplacement('/help')),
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
              const Text('Did this help?'),
              for (final (value, label) in const [('yes', 'Yes'), ('no', 'No')])
                ChoiceChip(label: Text(label), selected: vote == value, onSelected: (on) => ref.read(helpVotesProvider.notifier).put(h.id, on ? value : '')),
              if (vote == 'no') const Text('Sorry. One of the answers below may be closer.'),
            ],
          ),
        ),
        const SectionTitle('Related', padding: _pad),
        RowGroup(children: [for (final r in related) ArticleRow(r)]),
      ],
    );
  }
}

class GuidelinesScreen extends StatelessWidget {
  const GuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: 'Community guidelines',
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.lg),
            child: Text('BIGSHOR works because people feel fine about meeting each other. These rules apply everywhere: profiles, chats, feeds, reviews and at events.'),
          ),
          RowGroup(children: [for (final (i, g) in BsContent.guidelines.indexed) _Titled(title: '${i + 1}. ${g.title}', body: g.body)]),
          const Padding(
            padding: EdgeInsets.all(BsSpace.lg),
            child: Text('Break a rule and we may remove what you posted, limit your account or close it. Serious harm goes straight to closing.'),
          ),
        ],
      );
}

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  static const _when = {'before': 'Before you go', 'during': 'At the event', 'after': 'Afterwards'};

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: 'Staying safe',
        children: [
          const SectionTitle('In danger now? Call', padding: _pad),
          RowGroup(children: [
            for (final h in BsContent.helplines)
              ListTile(
                title: Text(h.name),
                trailing: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg)),
                  onPressed: () => callNumber(context, h.number),
                  icon: const Icon(Icons.call_rounded, size: 18),
                  label: Text(h.number, semanticsLabel: 'Call ${h.number.split('').join(' ')}'),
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
  if (!ok) messenger.showSnackBar(SnackBar(content: Text('This device can\'t make calls. The number is $number.')));
}

class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: 'Words we use',
        children: [RowGroup(children: [for (final g in BsContent.glossary) _Titled(title: g.term, body: g.meaning)])],
      );
}

class YourDataScreen extends StatelessWidget {
  const YourDataScreen({super.key});

  @override
  Widget build(BuildContext context) => ReadingPage(
        title: 'Your information',
        children: [
          RowGroup(children: [for (final d in BsContent.yourData) _Titled(title: d.title, body: d.body)]),
          Padding(
            padding: const EdgeInsets.all(BsSpace.lg),
            child: Text('This page describes how the app works today, in plain words. It isn\'t the privacy policy.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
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
      title: 'What\'s new',
      children: [
        for (final v in versions) ...[
          SectionTitle(v == AppConfig.version ? 'Version $v, this one' : 'Version $v', padding: _pad),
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
