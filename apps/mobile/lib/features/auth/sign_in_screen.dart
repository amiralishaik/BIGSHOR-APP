import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';

/// Username + password, or phone / email + one-time code.
/// Phone needs an SMS provider in Supabase; email works on the free plan.
/// Google and Apple sign-in buttons go here once their keys are set up.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _username = TextEditingController();
  final _secret = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _code = TextEditingController();
  _Method _method = _Method.username;
  bool _hideSecret = true;
  String? _sentTo;
  bool _busy = false;
  bool _agreed = false;
  String? _error;

  bool get _useEmail => _method == _Method.email;

  @override
  void dispose() {
    for (final c in [_username, _secret, _phone, _email, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _signInWithUsername() async {
    final username = _username.text.trim();
    if (username.isEmpty) return setState(() => _error = 'Enter your username');
    if (_secret.text.isEmpty) return setState(() => _error = 'Enter your password');
    await _run(() => ref
        .read(supabaseProvider)
        .auth
        .signInWithPassword(email: usernameSignInEmail(username), password: _secret.text));
    // The router sends signed-in users on; new users are taken to onboarding.
  }

  Future<void> _sendCode() async {
    if (_useEmail) {
      final email = _email.text.trim();
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return setState(() => _error = 'Enter a valid email address');
      if (!_agreed) return setState(() => _error = 'Please confirm you are 18 or older and accept the terms');
      return _run(() async {
        await ref.read(supabaseProvider).auth.signInWithOtp(email: email);
        setState(() => _sentTo = email);
      });
    }
    final phone = normalizeIndianPhone(_phone.text);
    if (phone == null) return setState(() => _error = 'Enter a 10-digit Indian mobile number');
    if (!_agreed) return setState(() => _error = 'Please confirm you are 18 or older and accept the terms');
    await _run(() async {
      await ref.read(supabaseProvider).auth.signInWithOtp(phone: phone);
      setState(() => _sentTo = phone);
    });
  }

  Future<void> _verify() async {
    final auth = ref.read(supabaseProvider).auth;
    final token = _code.text.trim();
    await _run(() => _useEmail
        ? auth.verifyOTP(type: OtpType.email, email: _sentTo!, token: token)
        : auth.verifyOTP(type: OtpType.sms, phone: _sentTo!, token: token));
    // The router sends signed-in users on; new users are taken to onboarding.
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is AuthException ? _authMessage(e) : friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authMessage(AuthException e) =>
      e.message.toLowerCase().contains('invalid login credentials') ? 'Wrong username or password' : e.message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(BsSpace.xl),
          children: [
            const SizedBox(height: BsSpace.xxl),
            Text('BIGSHOR', style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.primary, letterSpacing: 2)),
            const SizedBox(height: BsSpace.sm),
            Text('Life, Connected.', style: theme.textTheme.titleLarge),
            const SizedBox(height: BsSpace.xxl),
            if (_sentTo == null) ...[
              SegmentedButton<_Method>(
                segments: const [
                  ButtonSegment(value: _Method.username, label: Text('Username'), icon: Icon(Icons.person_outline)),
                  ButtonSegment(value: _Method.phone, label: Text('Phone'), icon: Icon(Icons.phone_android)),
                  ButtonSegment(value: _Method.email, label: Text('Email'), icon: Icon(Icons.mail_outline)),
                ],
                selected: {_method},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() {
                  _method = v.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: BsSpace.lg),
              if (_method == _Method.username) ...[
                TextField(
                  controller: _username,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.none,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: BsSpace.md),
                TextField(
                  controller: _secret,
                  obscureText: _hideSecret,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _busy ? null : _signInWithUsername(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      tooltip: _hideSecret ? 'Show password' : 'Hide password',
                      icon: Icon(_hideSecret ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _hideSecret = !_hideSecret),
                    ),
                  ),
                ),
                const SizedBox(height: BsSpace.lg),
                FilledButton(onPressed: _busy ? null : _signInWithUsername, child: const Text('Sign in')),
              ] else ...[
                if (_useEmail)
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email address'),
                  )
                else
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
                  ),
                const SizedBox(height: BsSpace.md),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I am 18 or older and accept the Terms, Privacy Policy and Community Guidelines'),
                ),
                const SizedBox(height: BsSpace.md),
                FilledButton(onPressed: _busy ? null : _sendCode, child: const Text('Send code')),
              ],
            ] else ...[
              Text('Enter the code sent to $_sentTo'),
              const SizedBox(height: BsSpace.md),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Code'),
              ),
              FilledButton(onPressed: _busy ? null : _verify, child: const Text('Continue')),
              TextButton(onPressed: _busy ? null : () => setState(() => _sentTo = null), child: Text(_useEmail ? 'Use a different email' : 'Use a different number')),
            ],
            if (_error != null) ...[
              const SizedBox(height: BsSpace.md),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Method { username, phone, email }
