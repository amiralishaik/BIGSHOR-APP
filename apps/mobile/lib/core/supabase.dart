import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authStateProvider = StreamProvider<AuthState>((ref) => ref.watch(supabaseProvider).auth.onAuthStateChange);

final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser?.id;
});

/// The signed-in person's profile row, or null if they still need onboarding.
final myProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final id = ref.watch(currentUserIdProvider);
  if (id == null) return null;
  return ref.watch(supabaseProvider).from('profiles').select().eq('id', id).maybeSingle();
});

/// Turns errors raised by our database functions ("sold_out", "invalid_promo") into friendly text.
String friendlyError(Object error) {
  final message = switch (error) {
    PostgrestException e => e.message,
    FunctionException e => (e.details is Map ? (e.details as Map)['error']?.toString() : null) ?? e.reasonPhrase ?? '',
    AuthException e => e.message,
    _ => error.toString(),
  };
  return switch (message) {
    'sold_out' => 'Sorry, those tickets just sold out.',
    'invalid_promo' => 'That promo code isn\'t valid for this event.',
    'over_order_limit' => 'That\'s more tickets than one order allows.',
    'event_not_on_sale' || 'sales_ended' => 'Tickets aren\'t on sale right now.',
    'daily_request_limit' => 'You\'ve sent a lot of requests today. Try again tomorrow.',
    'already_requested_or_connected' => 'You\'re already connected or have a request pending.',
    'not_refundable_now' => 'This booking can\'t be refunded any more under the event\'s policy.',
    'payment_provider_unavailable' => 'Payments are having trouble. Please try again in a minute.',
    _ => 'Something went wrong. Please try again.',
  };
}
