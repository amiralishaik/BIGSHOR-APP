import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_design_system/widgets/suggestion_chips.dart';
import '../profile/settings_screen.dart';
import 'package:bigshor_localization/words.dart';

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
  final _city = TextEditingController();
  Timer? _debounce;
  DateTime? _dob;
  bool _busy = false;
  String? _error;

  /// Whether the typed username is free. Null while unknown.
  bool? _free;

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_name, _username, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onUsername(String value) {
    _debounce?.cancel();
    setState(() => _free = null);
    if (validateUsername(value) != null) return;
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final free = await ref.read(supabaseProvider).rpc('username_available', params: {'p_username': value.trim()}) as bool;
        if (mounted && _username.text == value) setState(() => _free = free);
      } catch (_) {
        // Only a hint. Saving checks again.
      }
    });
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: words.onboardingDateOfBirth,
    );
    if (picked != null && mounted) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_dob == null) return setState(() => _error = words.onboardingAddYourDateOfBirth);
    if (!isAdult(_dob!)) return setState(() => _error = words.onboardingBigshorIsForPeopleAged);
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
        'city': _city.text.trim().isEmpty ? null : _city.text.trim(),
      });
      ref.invalidate(myProfileProvider);
      await ref.read(myProfileProvider.future);
      if (mounted) context.go('/home');
    } catch (e) {
      if (!mounted) return;
      final taken = e is PostgrestException && e.code == '23505' && e.message.contains('username');
      setState(() {
        _error = taken ? words.onboardingThatUsernameIsTaken : friendlyError(e);
        if (taken) _free = false;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [TextButton(onPressed: () => signOut(ref), child: Text(words.onboardingSignOut)), const SizedBox(width: BsSpace.sm)],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, BsSpace.xl),
          children: [
            ContentWidth(
              maxWidth: 440,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BsSpace.lg,
                children: [
                  Text(words.onboardingSetUpYourProfile, style: AppTheme.display(BsFontSize.headline)),
                  Text(words.onboardingFourThingsAboutAMinute),
                  TextFormField(
                    controller: _name,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: words.onboardingFullName, counterText: ''),
                    validator: (v) => (v ?? '').trim().isEmpty ? words.onboardingEnterYourName : null,
                  ),
                  TextFormField(
                    controller: _username,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    onChanged: _onUsername,
                    decoration: InputDecoration(
                      labelText: words.onboardingUsername,
                      prefixText: '@',
                      helperText: switch (_free) { true => words.onboardingAvailable, false => words.onboardingThatUsernameIsTaken, null => words.onboardingLettersNumbersDotsAndUnderscores },
                      helperStyle: _free == null ? null : TextStyle(color: _free! ? BsLightColors.success : scheme.error),
                      suffixIcon: _free == null ? null : Icon(_free! ? Icons.check_circle_rounded : Icons.cancel_rounded, color: _free! ? BsLightColors.success : scheme.error),
                    ),
                    validator: (v) => validateUsername(v) ?? (_free == false ? words.onboardingThatUsernameIsTaken : null),
                  ),
                  if ((_username.text.isEmpty || _free == false) && usernameIdeas(_name.text).isNotEmpty)
                    SuggestionChips(
                      label: words.onboardingUsernameIdeas,
                      values: [for (final i in usernameIdeas(_name.text)) if (i != _username.text) i],
                      onPick: (v) {
                        _username.text = v;
                        _onUsername(v);
                      },
                    ),
                  TextFormField(
                    controller: _city,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.addressCity],
                    decoration: InputDecoration(labelText: words.onboardingCity, helperText: words.onboardingHomeShowsEventsHereFirst, counterText: ''),
                  ),
                  CityChips(controller: _city, onPicked: () {}),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: _pickDob,
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(_dob == null ? words.onboardingDateOfBirth : formatDay(_dob!)),
                  ),
                  Text(words.onboardingOnlyYouCanSeeYour, style: TextStyle(color: scheme.onSurfaceVariant)),
                  if (_error != null) Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: scheme.error))),
                  FilledButton(onPressed: _busy ? null : _save, child: Text(words.onboardingContinue)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
