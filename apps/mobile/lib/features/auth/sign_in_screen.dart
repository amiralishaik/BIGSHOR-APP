import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/format.dart';
import '../../core/supabase.dart';
import '../../core/theme/tokens.g.dart';

/// Phone or email + one-time code. Phone needs an SMS provider in Supabase; email works on the free plan.
/// Google and Apple sign-in buttons go here once their keys are set up.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _useEmail = false;
  final _code = TextEditingController();
  String? _sentTo;
  bool _busy = false;
  bool _agreed = false;
  String? _error;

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
      setState(() => _error = e is AuthException ? e.message : friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Phone'), icon: Icon(Icons.phone_android)),
                  ButtonSegment(value: true, label: Text('Email'), icon: Icon(Icons.mail_outline)),
                ],
                selected: {_useEmail},
                onSelectionChanged: (v) => setState(() {
                  _useEmail = v.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: BsSpace.lg),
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
