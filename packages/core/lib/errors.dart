import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bigshor_localization/words.dart';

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
  if (isOffline(error)) return words.errorsYoureOfflineCheckYourConnection;
  if (isMissingOnServer(error)) return words.errorsThisNeedsAServerUpdate;
  if (error is AuthException) return friendlyAuthError(error);
  if (error is PostgrestException && error.code == '23505') return words.errorsThatAlreadyExists;
  if (error is PostgrestException && error.code == '23514') return words.errorsOneOfTheAnswersIs;
  if (error is PostgrestException && error.code == '42501' && errorCode(error) == null) return words.errorsYouDontHavePermissionTo;
  return switch (errorCode(error)) {
    'sold_out' => words.errorsSorryThoseTicketsJustSold,
    'invalid_promo' => words.errorsThatPromoCodeIsntValid,
    'over_order_limit' => words.errorsThatsMoreTicketsThanOne,
    'order_too_large' => words.errorsThatOrderIsTooLarge,
    'too_many_holds' => words.errorsYouHaveSeveralUnpaidBookings,
    'event_not_on_sale' || 'sales_ended' => words.errorsTicketsArentOnSaleRight,
    'sales_not_started' => words.errorsTicketsForThisArentOn,
    'event_ended' => words.errorsThisEventHasEnded,
    'event_started' => words.errorsTheEventHasStartedSo,
    'account_not_active' => words.errorsYourAccountIsSuspendedContact,
    'daily_request_limit' => words.errorsYouveSentALotOf,
    'already_requested_or_connected' => words.errorsYoureAlreadyConnectedOrHave,
    'note_too_long' => words.errorsThatNoteIsTooLong,
    'slow_down' => words.errorsThatsALotInA,
    'not_refundable_now' => words.errorsThisBookingCantBeRefunded,
    'not_cancellable' => words.errorsThisBookingIsAlreadyCancelled,
    'already_used' => words.errorsATicketInThisBooking,
    'payment_provider_unavailable' => words.errorsPaymentsAreHavingTroublePlease,
    'has_upcoming_tickets' => words.errorsYouHaveTicketsForAn,
    'owns_organizer' => words.errorsYouOwnAnOrganizerPage,
    'admin_account' => words.errorsAdminAccountsCantBeDeleted,
    'poll_needs_options' => words.errorsAPollNeedsAQuestion,
    'poll_closed' => words.errorsThisPollHasClosed,
    'seats_available' => words.errorsTicketsAreAvailableRightNow,
    'no_such_member' => words.errorsNobodyHasThatUsernameCheck,
    'last_owner' => words.errorsAnOrganizerPageNeedsAt,
    'bad_role' => words.errorsPickARoleFromThe,
    'starts_in_past' => words.errorsTheStartTimeHasAlready,
    'venue_required' => words.errorsAddAVenueOrMake,
    'no_ticket_tiers' => words.errorsAddAtLeastOneTicket,
    'kyc_required_for_paid_events' => words.errorsPaidTicketsNeedAVerified,
    'not_a_draft' => words.errorsThisEventWasAlreadySent,
    'slug_taken' => words.errorsThatPageAddressIsTaken,
    'not_event_staff' => words.errorsYouArentOnThisEvents,
    'not_signed_in' => words.errorsPleaseSignInAgain,
    'not_allowed' => words.errorsYouCantDoThat,
    'not_found' => words.errorsWeCouldntFindThatIt,
    _ => words.errorsSomethingWentWrongPleaseTry,
  };
}

/// Sign-in errors in our own words.
String friendlyAuthError(AuthException e) {
  if (isOffline(e)) return words.errorsYoureOfflineCheckYourConnection;
  final m = e.message.toLowerCase();
  if (m.contains('invalid login credentials')) return words.errorsWrongUsernameOrPassword;
  if (m.contains('expired') || m.contains('invalid') && m.contains('token')) return words.errorsThatCodeIsWrongOr;
  if (e.statusCode == '429' || m.contains('rate limit') || m.contains('security purposes')) return words.errorsTooManyTriesWaitA;
  if (m.contains('password') && m.contains('different')) return words.errorsChooseAPasswordYouHavent;
  if (m.contains('password') && (m.contains('weak') || m.contains('at least') || m.contains('should contain'))) return words.errorsThatPasswordIsTooEasy;
  if (m.contains('phone') && (m.contains('provider') || m.contains('disabled') || m.contains('unsupported'))) return words.errorsPhoneCodesArentAvailableYet;
  return words.errorsCouldntSignYouInPlease;
}
