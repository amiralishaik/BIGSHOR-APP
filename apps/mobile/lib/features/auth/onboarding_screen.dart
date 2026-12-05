import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';

/// Creates the profile row: name, username, date of birth (18+), city.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _city = TextEditingController(text: 'Bengaluru');
  DateTime? _dob;
  bool _busy = false;
  String? _error;

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_dob == null) return setState(() => _error = 'Add your date of birth');
    if (!isAdult(_dob!)) return setState(() => _error = 'BIGSHOR is for people aged 18 and over.');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final db = ref.read(supabaseProvider);
      await db.from('profiles').insert({
        'id': db.auth.currentUser!.id,
        'full_name': _name.text.trim(),
        'username': _username.text.trim(),
        'date_of_birth': _dob!.toIso8601String().substring(0, 10),
        'city': _city.text.trim(),
      });
      ref.invalidate(myProfileProvider);
      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _error = e.toString().contains('duplicate') ? 'That username is taken' : friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your profile')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(BsSpace.xl),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: BsSpace.lg),
            TextFormField(controller: _username, decoration: const InputDecoration(labelText: 'Username'), validator: validateUsername),
            const SizedBox(height: BsSpace.lg),
            TextFormField(controller: _city, decoration: const InputDecoration(labelText: 'City')),
            const SizedBox(height: BsSpace.lg),
            OutlinedButton.icon(
              onPressed: _pickDob,
              icon: const Icon(Icons.cake_outlined),
              label: Text(_dob == null ? 'Date of birth' : _dob!.toIso8601String().substring(0, 10)),
            ),
            if (_error != null) ...[
              const SizedBox(height: BsSpace.md),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: BsSpace.xl),
            FilledButton(onPressed: _busy ? null : _save, child: const Text('Continue')),
          ],
        ),
      ),
    );
  }
}
