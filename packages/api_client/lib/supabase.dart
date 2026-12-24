import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_core/errors.dart';

export 'package:bigshor_core/errors.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authStateProvider = StreamProvider<AuthState>((ref) => ref.watch(supabaseProvider).auth.onAuthStateChange);

final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser?.id;
});

/// The signed-in person's profile row, or null if they still need onboarding.
///
/// Birthday and consent settings are private columns, so they come from `my_profile()`.
/// Servers without that function still allow the plain select.
final myProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final id = ref.watch(currentUserIdProvider);
  if (id == null) return null;
  final db = ref.watch(supabaseProvider);
  try {
    final rows = (await db.rpc('my_profile') as List).cast<Map<String, dynamic>>();
    return rows.firstOrNull;
  } catch (e) {
    if (!isMissingOnServer(e)) rethrow;
    return db.from('profiles').select().eq('id', id).maybeSingle();
  }
});
