import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_core/config.dart';
import 'package:bigshor_core/format.dart';
import 'package:bigshor_core/links.dart';
import 'package:bigshor_core/prefs.dart';
import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_design_system/theme/app_theme.dart';
import 'package:bigshor_design_system/theme/tokens.g.dart';
import 'package:bigshor_design_system/widgets/async_view.dart';
import 'package:bigshor_design_system/widgets/screen_header.dart';
import '../events/home_screen.dart';
import '../events/saved_searches.dart';
import '../tools/tools_prefs.dart';
import 'package:bigshor_localization/words.dart';

/// Signs out on this phone. Works offline too: the local session goes first, and tickets kept for
/// offline use are wiped so the next person on this phone can't open them.
Future<void> signOut(WidgetRef ref) async {
  final db = ref.read(supabaseProvider);
  final prefs = ref.read(prefsProvider);
  await TicketCache.clear(prefs);
  await clearPersonalData(prefs);
  for (final p in <ProviderOrFamily>[recentSearchesProvider, recentlyViewedProvider, starredSessionsProvider, checklistDoneProvider, draftsProvider, eventNotesProvider, savedSearchesProvider, homeCityProvider, helpVotesProvider, personNotesProvider, packedProvider, ownPackingProvider, keptCardsProvider, emergencyCardProvider, eveningBudgetProvider, splitProvider, eventBudgetProvider, hostChecksProvider]) {
    ref.invalidate(p);
  }
  try {
    await db.auth.signOut(scope: SignOutScope.local);
  } catch (_) {
    // The server couldn't be told, but this phone is signed out.
  }
}

Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final ok = await confirm(
    context,
    icon: Icons.logout_rounded,
    title: words.settingsSignOut,
    message: words.settingsYourTicketsWontOpenOn,
    action: words.settingsSignOut2,
    cancel: words.settingsStay,
  );
  if (ok) await signOut(ref);
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const pad = EdgeInsets.fromLTRB(BsSpace.lg, BsSpace.xl, BsSpace.lg, BsSpace.sm);
    const go = Icon(Icons.chevron_right_rounded);
    const out = Icon(Icons.open_in_new_rounded, size: 20);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(words.settingsSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: BsSpace.xxl),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(words.settingsAppearance, padding: pad),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: ThemeMode.system, label: Text(words.settingsAutomatic)),
                      ButtonSegment(value: ThemeMode.light, label: Text(words.settingsLight)),
                      ButtonSegment(value: ThemeMode.dark, label: Text(words.settingsDark)),
                    ],
                    selected: {ref.watch(themeModeProvider)},
                    onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
                  ),
                ),
                SectionTitle(words.settingsReadingAndMovement, padding: pad),
                Padding(
                  padding: const EdgeInsets.fromLTRB(BsSpace.lg, 0, BsSpace.lg, BsSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(words.settingsTextSize, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: BsSpace.sm),
                      Wrap(spacing: BsSpace.sm, runSpacing: BsSpace.xs, children: [
                        for (final s in TextSize.values)
                          ChoiceChip(label: Text(s.label), selected: ref.watch(textSizeProvider) == s, onSelected: (_) => ref.read(textSizeProvider.notifier).set(s)),
                      ]),
                    ],
                  ),
                ),
                RowGroup(children: [
                  _PrefSwitch(highContrastProvider, title: words.settingsStrongerContrast, subtitle: words.settingsBlackAndWhiteTextAnd),
                  _PrefSwitch(reduceMotionProvider, title: words.settingsTurnOffAnimations, subtitle: words.settingsScreensAndButtonsChangeWithout),
                  _PrefSwitch(clock24Provider, title: words.settings24HourClock, subtitle: words.settingsShows1900InsteadOf),
                ]),
                SectionTitle(words.settingsOnThisPhone, padding: pad),
                RowGroup(children: [
                  ListTile(
                    title: Text(words.settingsOpenTheAppOn),
                    trailing: DropdownButton<StartTab>(
                      value: ref.watch(startTabProvider),
                      underline: const SizedBox.shrink(),
                      items: [for (final t in StartTab.values) DropdownMenuItem(value: t, child: Text(t.label))],
                      onChanged: (t) => ref.read(startTabProvider.notifier).set(t!),
                    ),
                  ),
                  _PrefSwitch(dataSaverProvider, title: words.settingsDataSaver, subtitle: words.settingsShowsColoursInsteadOfDownloading),
                  _PrefSwitch(hapticsProvider, title: words.settingsVibration, subtitle: words.settingsSmallTapsYouCanFeel),
                  ListTile(
                    title: Text(words.settingsClearSearchesAndRecentlyViewed),
                    subtitle: Text(words.settingsYourTicketsAndSavedEvents),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await confirm(context, icon: Icons.cleaning_services_rounded, title: words.settingsClearYourHistory, message: words.settingsRecentSearchesAndRecentlyViewed, action: words.settingsClear, cancel: words.settingsKeepIt);
                      if (!ok) return;
                      clearHistory(ref);
                      messenger.showSnackBar(SnackBar(content: Text(words.settingsHistoryCleared)));
                    },
                  ),
                ]),
                SectionTitle(words.settingsAccount, padding: pad),
                RowGroup(children: [
                  ListTile(leading: const Icon(Icons.receipt_long_outlined), title: Text(words.settingsOrdersAndRefunds), trailing: go, onTap: () => context.push('/orders')),
                  ListTile(leading: const Icon(Icons.favorite_border_rounded), title: Text(words.settingsSavedEvents), trailing: go, onTap: () => context.push('/saved')),
                  ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(words.settingsNotifications), trailing: go, onTap: () => context.push('/settings/notifications')),
                  ListTile(leading: const Icon(Icons.download_outlined), title: Text(words.settingsDownloadMyData), trailing: go, onTap: () => context.push('/settings/data')),
                  ListTile(leading: const Icon(Icons.block_rounded), title: Text(words.settingsBlockedPeople), trailing: go, onTap: () => context.push('/settings/blocked')),
                  ListTile(
                    leading: const Icon(Icons.password_rounded),
                    title: Text(words.settingsChangePassword),
                    trailing: go,
                    onTap: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _PasswordSheet()),
                  ),
                ]),
                SectionTitle(words.settingsHelpAndAbout, padding: pad),
                RowGroup(children: [
                  ListTile(leading: const Icon(Icons.help_outline_rounded), title: Text(words.settingsHelp), trailing: go, onTap: () => context.push('/help')),
                  ListTile(leading: const Icon(Icons.support_agent_rounded), title: Text(words.settingsContactUs), trailing: go, onTap: () => context.push('/help/contact')),
                  ListTile(leading: const Icon(Icons.health_and_safety_outlined), title: Text(words.settingsSafetyTipsAndHelplines), trailing: go, onTap: () => context.push('/safety')),
                  ListTile(leading: const Icon(Icons.groups_outlined), title: Text(words.settingsCommunityGuidelines), trailing: go, onTap: () => context.push('/guidelines')),
                  ListTile(leading: const Icon(Icons.lock_outline_rounded), title: Text(words.settingsYourInformation), trailing: go, onTap: () => context.push('/your-data')),
                  ListTile(leading: const Icon(Icons.description_outlined), title: Text(words.settingsTerms), trailing: out, onTap: () => openLink(context, BigshorLinks.terms)),
                  ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(words.settingsPrivacyPolicy), trailing: out, onTap: () => openLink(context, BigshorLinks.privacy)),
                  ListTile(leading: const Icon(Icons.new_releases_outlined), title: Text(words.settingsWhatsNew), trailing: go, onTap: () => context.push('/whats-new')),
                  ListTile(
                    leading: const Icon(Icons.code_rounded),
                    title: Text(words.settingsOpenSourceLicences),
                    trailing: go,
                    onTap: () => showLicensePage(context: context, applicationName: 'BIGSHOR', applicationVersion: AppConfig.version),
                  ),
                ]),
                const SizedBox(height: BsSpace.xl),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                    onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _DeleteSheet()),
                    child: Text(words.settingsDeleteAccount),
                  ),
                ),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
                    // Handy when telling support which version has the problem.
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: words.settingsBigshor(AppConfig.version, defaultTargetPlatform.name)));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words.settingsVersionCopied)));
                    },
                    child: const Text('BIGSHOR ${AppConfig.version}'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefSwitch extends ConsumerWidget {
  const _PrefSwitch(this.pref, {required this.title, required this.subtitle});
  final BoolPrefProvider pref;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      SwitchListTile(title: Text(title), subtitle: Text(subtitle), value: ref.watch(pref), onChanged: ref.read(pref.notifier).set);
}

class _PasswordSheet extends ConsumerStatefulWidget {
  const _PasswordSheet();

  @override
  ConsumerState<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends ConsumerState<_PasswordSheet> {
  final _new = TextEditingController();
  final _again = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _new.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final problem = validateNewPassword(_new.text, _again.text);
    if (problem != null) return setState(() => _error = problem);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(supabaseProvider).auth.updateUser(UserAttributes(password: _new.text));
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(words.settingsPasswordChanged)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: BsSpace.md,
            children: [
              Text(words.settingsChangePassword, style: AppTheme.display(24)),
              TextField(
                controller: _new,
                obscureText: _hide,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: words.settingsNewPassword,
                  helperText: words.settingsAtLeast10Characters,
                  suffixIcon: IconButton(
                    tooltip: _hide ? words.settingsShowPassword : words.settingsHidePassword,
                    icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
              ),
              TextField(controller: _again, obscureText: _hide, autofillHints: const [AutofillHints.newPassword], decoration: InputDecoration(labelText: words.settingsTypeItAgain)),
              if (_error != null) Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
              FilledButton(onPressed: _busy ? null : _save, child: Text(words.settingsSavePassword)),
            ],
          ),
        ),
      );
}

/// Deleting an account can't be undone, so the username has to be typed.
class _DeleteSheet extends ConsumerStatefulWidget {
  const _DeleteSheet();

  @override
  ConsumerState<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends ConsumerState<_DeleteSheet> {
  final _typed = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      await ref.read(supabaseProvider).functions.invoke('account-delete');
      nav.pop();
      await signOut(ref);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final username = ref.watch(myProfileProvider).value?['username'] as String? ?? '';
    final matches = username.isNotEmpty && _typed.text.trim().toLowerCase() == username.toLowerCase();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(BsSpace.xl, 0, BsSpace.xl, MediaQuery.viewInsetsOf(context).bottom + BsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BsSpace.md,
        children: [
          Text(words.settingsDeleteYourAccount, style: AppTheme.display(24)),
          Text(
            words.settingsYourProfileConnectionsPostsAnd,
          ),
          TextField(
            controller: _typed,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: words.settingsTypeToConfirm(username)),
          ),
          if (_error != null) Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: scheme.error))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            onPressed: matches && !_busy ? _delete : null,
            child: Text(words.settingsDeleteAccount),
          ),
        ],
      ),
    );
  }
}

final _blockedProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) async => (await ref.watch(supabaseProvider).rpc('my_blocked_people') as List).cast<Map<String, dynamic>>(),
);

class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  Future<void> _unblock(BuildContext context, WidgetRef ref, Map<String, dynamic> p) async {
    final db = ref.read(supabaseProvider);
    final ok = await runWithFeedback(
      context,
      () => db.from('blocks').delete().eq('blocker_id', db.auth.currentUser!.id).eq('blocked_id', p['id'] as String),
      done: words.settingsIsUnblockedYouArentConnected(p['full_name']),
    );
    if (ok) ref.invalidate(_blockedProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(words.settingsBlockedPeople)),
        body: AsyncView(
          value: ref.watch(_blockedProvider),
          onRetry: () => ref.invalidate(_blockedProvider),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(icon: Icons.sentiment_satisfied_rounded, title: words.settingsYouHaventBlockedAnyone),
          builder: (l) => ListView(
            children: [
              for (final p in l)
                ListTile(
                  title: Text(p['full_name'] as String),
                  subtitle: Text(words.settingsBlocked(p['username'], timeAgo(DateTime.parse(p['blocked_at'] as String)))),
                  trailing: OutlinedButton(onPressed: () => _unblock(context, ref, p), child: Text(words.settingsUnblock)),
                ),
            ],
          ),
        ),
      );
}
