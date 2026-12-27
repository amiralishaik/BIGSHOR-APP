import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/suggestion_chips.dart';
import 'package:bigshor_localization/words.dart';

/// Name, headline, city and bio. The username can't change here, because it's also the sign-in name.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.editProfileEditProfile)),
        body: AsyncView(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          builder: (p) => p == null ? const SizedBox.shrink() : _Form(profile: p),
        ),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile});
  final Map<String, dynamic> profile;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile['full_name'] as String?);
  late final _headline = TextEditingController(text: widget.profile['headline'] as String?);
  late final _city = TextEditingController(text: widget.profile['city'] as String?);
  late final _bio = TextEditingController(text: widget.profile['bio'] as String?);
  bool _busy = false;
  bool _saved = false;

  bool get _changed {
    bool differs(TextEditingController c, String column) => c.text.trim() != ((widget.profile[column] as String?) ?? '').trim();
    return !_saved && (differs(_name, 'full_name') || differs(_headline, 'headline') || differs(_city, 'city') || differs(_bio, 'bio'));
  }

  /// Closing with unsaved words asks first.
  Future<void> _leave() async {
    final nav = Navigator.of(context);
    final sure = await confirm(context, icon: Icons.edit_off_outlined, title: words.editProfileLeaveWithoutSaving, message: words.editProfileYourChangesWillBeLost, action: words.editProfileLeave, cancel: words.editProfileKeepEditing);
    if (sure) nav.pop();
  }

  @override
  void dispose() {
    for (final c in [_name, _headline, _city, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    String? value(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    setState(() => _busy = true);
    final ok = await runWithFeedback(
      context,
      () => ref.read(supabaseProvider).from('profiles').update({
        'full_name': _name.text.trim(),
        'headline': value(_headline),
        'city': value(_city),
        'bio': value(_bio),
      }).eq('id', widget.profile['id'] as String),
      done: words.editProfileProfileSaved,
    );
    if (ok) {
      ref.invalidate(myProfileProvider);
      if (mounted) setState(() => _saved = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => nav.pop());
      return;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_changed,
        onPopInvokedWithResult: (popped, _) => popped ? null : _leave(),
        child: Form(
        key: _form,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(BsSpace.lg),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BsSpace.md,
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: words.editProfileFullName),
                    validator: (v) => (v ?? '').trim().isEmpty ? words.editProfileEnterYourName : null,
                  ),
                  TextFormField(controller: _headline, maxLength: 120, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.editProfileHeadline, hintText: words.editProfileFounderBigshor)),
                  if (_headline.text.trim().isEmpty) SuggestionChips(label: words.editProfileIdeas, values: BsContent.headlineIdeas, onPick: (v) => setState(() => _headline.text = v)),
                  TextFormField(controller: _city, maxLength: 60, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: words.editProfileCity, counterText: '')),
                  CityChips(controller: _city, onPicked: () => setState(() {})),
                  TextFormField(controller: _bio, maxLength: 500, minLines: 3, maxLines: 6, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: words.editProfileAboutYou, helperText: _bio.text.trim().isEmpty ? BsContent.aboutPrompts[DateTime.now().day % BsContent.aboutPrompts.length] : null)),
                  FilledButton(onPressed: _busy ? null : _save, child: Text(words.editProfileSave)),
                  TextButton.icon(onPressed: () => context.push('/profile/more'), icon: const Icon(Icons.badge_outlined), label: Text(words.editProfilePronounsLanguagesAndLinks)),
                ],
              ),
            ),
          ],
        ),
        ),
      );
}
