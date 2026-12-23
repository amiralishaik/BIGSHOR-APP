import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/screen_header.dart';

/// Name, headline, city and bio. The username can't change here, because it's also the sign-in name.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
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
      done: 'Profile saved.',
    );
    if (ok) {
      ref.invalidate(myProfileProvider);
      return nav.pop();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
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
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null,
                  ),
                  TextFormField(controller: _headline, maxLength: 120, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Headline', hintText: 'Founder, BIGSHOR')),
                  TextFormField(controller: _city, maxLength: 60, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'City', counterText: '')),
                  TextFormField(controller: _bio, maxLength: 500, minLines: 3, maxLines: 6, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'About you')),
                  FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
                ],
              ),
            ),
          ],
        ),
      );
}
