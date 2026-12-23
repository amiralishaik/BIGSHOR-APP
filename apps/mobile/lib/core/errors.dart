import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// True when the request never reached the server: no signal, no DNS, or it took too long.
bool isOffline(Object error) {
  if (error is SocketException || error is TimeoutException || error is AuthRetryableFetchException) return true;
  final text = error.toString();
  return text.contains('Failed host lookup') || text.contains('SocketException') || text.contains('Connection closed') || text.contains('Network is unreachable');
}

/// True when the app is newer than the server: a database or Edge Function it calls isn't there yet.
bool isMissingOnServer(Object error) => switch (error) {
      // A function, table or column this app knows about and the server doesn't yet.
      PostgrestException e => const {'PGRST202', 'PGRST204', 'PGRST205', '42883', '42P01'}.contains(e.code),
      FunctionException e => e.status == 404 && !(e.details is Map && (e.details as Map)['error'] != null),
      _ => false,
    };

/// Runs [load], and gives [fallback] when the server is too old to have what it asks for.
/// Real failures (offline, not allowed) still throw, so screens can say so.
Future<T> orIfMissing<T>(Future<T> Function() load, T fallback) async {
  try {
    return await load();
  } catch (e) {
    if (isMissingOnServer(e)) return fallback;
    rethrow;
  }
}

/// The short code our database and Edge Functions raise, such as "sold_out". Null for anything else.
String? errorCode(Object error) {
  final code = switch (error) {
    PostgrestException e => e.message,
    FunctionException e => e.details is Map ? (e.details as Map)['error']?.toString() : null,
    _ => null,
  };
  return code != null && RegExp(r'^[a-z][a-z_]+$').hasMatch(code) ? code : null;
}

/// Turns any error into something a person can act on. Never shows raw server text.
String friendlyError(Object error) {
  if (isOffline(error)) return 'You\'re offline. Check your connection and try again.';
  if (isMissingOnServer(error)) return 'This needs a server update that isn\'t live yet. Please try again later.';
  if (error is AuthException) return friendlyAuthError(error);
  if (error is PostgrestException && error.code == '23505') return 'That already exists.';
  if (error is PostgrestException && error.code == '23514') return 'One of the answers is too long, too short or not allowed. Check it and try again.';
  if (error is PostgrestException && error.code == '42501' && errorCode(error) == null) return 'You don\'t have permission to do that.';
  return switch (errorCode(error)) {
    'sold_out' => 'Sorry, those tickets just sold out.',
    'invalid_promo' => 'That promo code isn\'t valid for this event.',
    'over_order_limit' => 'That\'s more tickets than one order allows.',
    'order_too_large' => 'That order is too large to pay online. Try fewer tickets.',
    'too_many_holds' => 'You have several unpaid bookings open. Finish one, or wait 10 minutes.',
    'event_not_on_sale' || 'sales_ended' => 'Tickets aren\'t on sale right now.',
    'sales_not_started' => 'Tickets for this aren\'t on sale yet.',
    'event_ended' => 'This event has ended.',
    'event_started' => 'The event has started, so this booking can\'t be cancelled any more.',
    'account_not_active' => 'Your account is suspended. Contact support to find out more.',
    'daily_request_limit' => 'You\'ve sent a lot of requests today. Try again tomorrow.',
    'already_requested_or_connected' => 'You\'re already connected or have a request pending.',
    'note_too_long' => 'That note is too long. Keep it under 300 characters.',
    'slow_down' => 'That\'s a lot in a short time. Wait a minute and try again.',
    'not_refundable_now' => 'This booking can\'t be refunded any more under the event\'s policy.',
    'not_cancellable' => 'This booking is already cancelled or refunded.',
    'already_used' => 'A ticket in this booking was already used, so it can\'t be cancelled.',
    'payment_provider_unavailable' => 'Payments are having trouble. Please try again in a minute.',
    'has_upcoming_tickets' => 'You have tickets for an upcoming event. Cancel them, or wait until it\'s over.',
    'owns_organizer' => 'You own an organizer page. Hand it to someone else first, or contact support.',
    'admin_account' => 'Admin accounts can\'t be deleted from the app.',
    'poll_needs_options' => 'A poll needs a question and 2 to 6 different answers.',
    'poll_closed' => 'This poll has closed.',
    'seats_available' => 'Tickets are available right now, so there\'s no need to wait.',
    'no_such_member' => 'Nobody has that username. Check the spelling.',
    'last_owner' => 'An organizer page needs at least one owner. Make someone else an owner first.',
    'bad_role' => 'Pick a role from the list.',
    'starts_in_past' => 'The start time has already passed. Choose a later one.',
    'venue_required' => 'Add a venue, or make this an online event.',
    'no_ticket_tiers' => 'Add at least one ticket type first. It can be free.',
    'kyc_required_for_paid_events' => 'Paid tickets need a verified organizer. Contact support to verify, or make the tickets free.',
    'not_a_draft' => 'This event was already sent for review.',
    'slug_taken' => 'That page address is taken. Try another.',
    'not_event_staff' => 'You aren\'t on this event\'s team.',
    'not_signed_in' => 'Please sign in again.',
    'not_allowed' => 'You can\'t do that.',
    'not_found' => 'We couldn\'t find that. It may have been removed.',
    _ => 'Something went wrong. Please try again.',
  };
}

/// Sign-in errors in our own words.
String friendlyAuthError(AuthException e) {
  if (isOffline(e)) return 'You\'re offline. Check your connection and try again.';
  final m = e.message.toLowerCase();
  if (m.contains('invalid login credentials')) return 'Wrong username or password';
  if (m.contains('expired') || m.contains('invalid') && m.contains('token')) return 'That code is wrong or has expired. Check it, or send a new one.';
  if (e.statusCode == '429' || m.contains('rate limit') || m.contains('security purposes')) return 'Too many tries. Wait a minute, then try again.';
  if (m.contains('password') && m.contains('different')) return 'Choose a password you haven\'t used before.';
  if (m.contains('password') && (m.contains('weak') || m.contains('at least') || m.contains('should contain'))) return 'That password is too easy to guess. Try a longer one.';
  if (m.contains('phone') && (m.contains('provider') || m.contains('disabled') || m.contains('unsupported'))) return 'Phone codes aren\'t available yet. Use your email or username.';
  return 'Couldn\'t sign you in. Please try again.';
}
