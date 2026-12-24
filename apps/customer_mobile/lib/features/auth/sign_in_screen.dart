import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_core/format.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import 'package:bigshor_localization/words.dart';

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
  Timer? _resend;
  int _resendIn = 0;

  bool get _useEmail => _method == _Method.email;

  @override
  void dispose() {
    _resend?.cancel();
    for (final c in [_username, _secret, _phone, _email, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _signInWithUsername() async {
    final username = _username.text.trim();
    if (username.isEmpty) return setState(() => _error = words.signInEnterYourUsername);
    if (_secret.text.isEmpty) return setState(() => _error = words.signInEnterYourPassword);
    await _run(() => ref
        .read(supabaseProvider)
        .auth
        .signInWithPassword(email: usernameSignInEmail(username), password: _secret.text));
    // The router sends signed-in users on; new users are taken to onboarding.
  }

  /// Codes can be asked for once a minute, so the button counts down.
  void _startResendTimer() {
    _resend?.cancel();
    _resendIn = 60;
    _resend = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) t.cancel();
    });
  }

  void _codeSent(String to) {
    if (!mounted) return;
    _code.clear();
    setState(() => _sentTo = to);
    _startResendTimer();
  }

  Future<void> _sendCode() async {
    if (_useEmail) {
      final email = _email.text.trim();
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return setState(() => _error = words.signInEnterAValidEmailAddress);
      if (!_agreed) return setState(() => _error = words.signInPleaseConfirmYouAre18);
      return _run(() async {
        await ref.read(supabaseProvider).auth.signInWithOtp(email: email);
        _codeSent(email);
      });
    }
    final phone = normalizeIndianPhone(_phone.text);
    if (phone == null) return setState(() => _error = words.signInEnterA10DigitIndian);
    if (!_agreed) return setState(() => _error = words.signInPleaseConfirmYouAre18);
    await _run(() async {
      await ref.read(supabaseProvider).auth.signInWithOtp(phone: phone);
      _codeSent(phone);
    });
  }

  Future<void> _verify() async {
    final auth = ref.read(supabaseProvider).auth;
    final token = _code.text.trim();
    if (token.length < 6) return setState(() => _error = words.signInEnterTheWholeCode);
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
      setState(() => _error = friendlyError(e));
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
            ContentWidth(
              maxWidth: 440,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            const SizedBox(height: BsSpace.xxl),
            const _Shapes(),
            const SizedBox(height: BsSpace.xl),
            Text('BIGSHOR', style: AppTheme.display(BsFontSize.display, color: theme.colorScheme.primary)),
            const SizedBox(height: BsSpace.xs),
            Text(words.signInLifeConnected, style: theme.textTheme.titleLarge),
            const SizedBox(height: BsSpace.xxl),
            if (_sentTo == null) ...[
              SegmentedButton<_Method>(
                segments: [
                  ButtonSegment(value: _Method.username, label: Text(words.signInUsername, maxLines: 1)),
                  ButtonSegment(value: _Method.phone, label: Text(words.signInPhone, maxLines: 1)),
                  ButtonSegment(value: _Method.email, label: Text(words.signInEmail, maxLines: 1)),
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
                  decoration: InputDecoration(labelText: words.signInUsername),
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
                    labelText: words.signInPassword,
                    suffixIcon: IconButton(
                      tooltip: _hideSecret ? words.signInShowPassword : words.signInHidePassword,
                      icon: Icon(_hideSecret ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _hideSecret = !_hideSecret),
                    ),
                  ),
                ),
                const SizedBox(height: BsSpace.lg),
                FilledButton(onPressed: _busy ? null : _signInWithUsername, child: Text(words.signInSignIn)),
              ] else ...[
                if (_useEmail)
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: words.signInEmailAddress),
                  )
                else
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumberNational],
                    decoration: InputDecoration(labelText: words.signInMobileNumber, prefixText: '+91 '),
                  ),
                if (_useEmail)
                  if (emailFix(_email.text) case final fixed?)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(onPressed: () => setState(() => _email.text = fixed), child: Text(words.signInDidYouMean(fixed))),
                    ),
                const SizedBox(height: BsSpace.md),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(words.signInIAm18OrOlder),
                ),
                const _LegalLinks(),
                const SizedBox(height: BsSpace.md),
                FilledButton(onPressed: _busy ? null : _sendCode, child: Text(words.signInSendCode)),
              ],
            ] else ...[
              Text(words.signInEnterTheCodeSentTo(_sentTo)),
              const SizedBox(height: BsSpace.md),
              TextField(
                controller: _code,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                onSubmitted: (_) => _busy ? null : _verify(),
                decoration: InputDecoration(labelText: words.signInCode),
              ),
              const SizedBox(height: BsSpace.lg),
              FilledButton(onPressed: _busy ? null : _verify, child: Text(words.signInContinue)),
              TextButton(
                onPressed: _busy || _resendIn > 0 ? null : _sendCode,
                child: Text(_resendIn > 0 ? words.signInSendANewCodeIn(_resendIn) : words.signInSendANewCode),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _sentTo = null;
                          _error = null;
                        }),
                child: Text(_useEmail ? words.signInUseADifferentEmail : words.signInUseADifferentNumber),
              ),
            ],
            const SizedBox(height: BsSpace.sm),
            TextButton(onPressed: () => context.push('/help/a/sign-in-help'), child: Text(words.signInNeedHelpSigningIn)),
            if (_error != null) ...[
              const SizedBox(height: BsSpace.md),
              Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: theme.colorScheme.error))),
            ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Method { username, phone, email }

/// The brand's shapes in a row, as on Home's categories.
class _Shapes extends StatelessWidget {
  const _Shapes();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          spacing: BsSpace.sm,
          children: [
            for (final (shape, color, icon) in [
              (MaterialShapes.cookie6Sided, const Color(0xFF3B2FD9), Icons.music_note_rounded),
              (MaterialShapes.clover4Leaf, const Color(0xFFE8473B), Icons.confirmation_number_rounded),
              (MaterialShapes.gem, const Color(0xFF7B3FE4), Icons.people_rounded),
            ])
              Container(
                width: 52,
                height: 52,
                decoration: ShapeDecoration(color: color, shape: MaterialShapeBorder(shape: shape)),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
          ],
        ),
      );
}

/// What the checkbox refers to, so it can be read before agreeing.
class _LegalLinks extends StatelessWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context) => Wrap(
        children: [
          TextButton(onPressed: () => openLink(context, BigshorLinks.terms), child: Text(words.signInTerms)),
          TextButton(onPressed: () => openLink(context, BigshorLinks.privacy), child: Text(words.signInPrivacy)),
          TextButton(onPressed: () => context.push('/guidelines'), child: Text(words.signInGuidelines)),
        ],
      );
}
