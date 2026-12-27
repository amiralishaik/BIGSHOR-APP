import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'host_math.dart';

/// An organizer page I belong to, and what I may do there.
typedef MyOrganizer = ({String id, String name, String slug, bool verified, String role});

/// Everything the organizer screens read and write. Screens only talk to this class, so a new
/// backend means a new version of this file and nothing else.
class OrganizerRepository {
  OrganizerRepository(this._db);
  final SupabaseClient _db;

  Future<List<MyOrganizer>> mine(String userId) async {
    final rows = await _db.from('organizer_members').select('role, organizers(id, name, slug, kyc_status)').eq('profile_id', userId);
    return [
      for (final r in rows)
        if (r['organizers'] case final Map o)
          (id: o['id'] as String, name: o['name'] as String, slug: o['slug'] as String, verified: o['kyc_status'] == 'verified', role: r['role'] as String),
    ];
  }

  Future<void> create(String name, String slug, String kind) => _db.rpc('create_organizer', params: {'p_name': name, 'p_slug': slug, 'p_kind': kind});

  /// Events of these organizers, drafts included, newest start first.
  Future<List<Map<String, dynamic>>> events(Iterable<String> organizerIds) => _db
      .from('events')
      .select('id, title, status, starts_at, ends_at, organizer_id, ticket_tiers(quantity, sold, price_paise)')
      .inFilter('organizer_id', organizerIds.toList())
      .order('starts_at', ascending: false)
      .limit(200);

  /// One event with the columns the editor needs on top of what everyone sees.
  Future<Map<String, dynamic>> event(String id) =>
      _db.from('events').select('${EventSummary.selectColumns}, venue_id, category_id').eq('id', id).single();

  Future<String> createEvent(Map<String, dynamic> values) async => (await _db.from('events').insert({...values, 'status': 'draft'}).select('id').single())['id'] as String;

  Future<void> updateEvent(String id, Map<String, dynamic> values) => _db.from('events').update(values).eq('id', id);

  Future<List<Map<String, dynamic>>> venues(String search) {
    final q = search.replaceAll(RegExp(r'[%_,()]'), ' ').trim();
    final base = _db.from('venues').select('id, name, address, city, capacity');
    return (q.isEmpty ? base : base.or('name.ilike.%$q%,city.ilike.%$q%')).order('name').limit(30);
  }

  Future<Map<String, dynamic>> addVenue(Map<String, dynamic> values) => _db.from('venues').insert(values).select('id, name, address, city, capacity').single();

  Future<void> saveTier(String eventId, Map<String, dynamic> values, {String? id}) =>
      id == null ? _db.from('ticket_tiers').insert({'event_id': eventId, ...values}) : _db.from('ticket_tiers').update(values).eq('id', id);

  Future<List<Map<String, dynamic>>> promoCodes(String eventId) =>
      _db.from('promo_codes').select('id, code, kind, value, max_uses, used, valid_until').eq('event_id', eventId).order('code');

  Future<void> addPromo(String eventId, Map<String, dynamic> values) => _db.from('promo_codes').insert({'event_id': eventId, ...values});

  /// Stops a code from today. Codes aren't deleted, so past orders keep pointing at them.
  Future<void> endPromo(String id) => _db.from('promo_codes').update({'valid_until': DateTime.now().toUtc().toIso8601String()}).eq('id', id);

  Future<void> addSession(String eventId, Map<String, dynamic> values) => _db.from('event_sessions').insert({'event_id': eventId, ...values});
  Future<void> removeSession(String id) => _db.from('event_sessions').delete().eq('id', id);
  Future<void> addSpeaker(String eventId, Map<String, dynamic> values) => _db.from('speakers').insert({'event_id': eventId, ...values});
  Future<void> removeSpeaker(String id) => _db.from('speakers').delete().eq('id', id);

  /// Returns the new status: "published" for trusted organizers, "in_review" for everyone else.
  Future<String> submit(String eventId) async => await _db.rpc('publish_event', params: {'p_event': eventId}) as String;

  Future<void> cancel(String eventId, String reason) => _db.rpc('cancel_event', params: {'p_event': eventId, 'p_reason': reason});

  // Numbers and guests. A server that doesn't have these yet gives an empty answer.
  Future<Map<String, dynamic>> stats(String eventId) =>
      orIfMissing(() async => (await _db.rpc('organizer_event_stats', params: {'p_event': eventId}) as Map).cast<String, dynamic>(), const {});
  Future<List<Map<String, dynamic>>> guests(String eventId) =>
      orIfMissing(() async => (await _db.rpc('event_guest_list', params: {'p_event': eventId}) as List).cast<Map<String, dynamic>>(), const []);

  /// Copies an event with its tickets and agenda to a new start, as a draft. Returns the new id.
  Future<String> duplicate(String eventId, DateTime startsAt) async =>
      await _db.rpc('duplicate_event', params: {'p_event': eventId, 'p_starts_at': startsAt.toUtc().toIso8601String()}) as String;

  // The team
  Future<List<Map<String, dynamic>>> team(String organizerId) =>
      orIfMissing(() async => (await _db.rpc('team_members', params: {'p_organizer': organizerId}) as List).cast<Map<String, dynamic>>(), const []);
  Future<void> addTeamMember(String organizerId, String username, String role) =>
      _db.rpc('add_team_member', params: {'p_organizer': organizerId, 'p_username': username, 'p_role': role});
  Future<void> removeTeamMember(String organizerId, String profileId) => _db.rpc('remove_team_member', params: {'p_organizer': organizerId, 'p_profile': profileId});

  // What guests should know, and common questions
  Future<void> saveDetails(String eventId, Map<String, dynamic> values) => _db.from('event_details').upsert({'event_id': eventId, ...values});
  Future<void> saveFaq(String eventId, String question, String answer, {String? id, int sort = 0}) => id == null
      ? _db.from('event_faqs').insert({'event_id': eventId, 'question': question, 'answer': answer, 'sort': sort})
      : _db.from('event_faqs').update({'question': question, 'answer': answer}).eq('id', id);
  Future<void> removeFaq(String id) => _db.from('event_faqs').delete().eq('id', id);

  /// Replies to a review, or changes the reply. An empty text takes it back.
  Future<void> replyToReview(String reviewId, String me, String text) async {
    await _db.from('review_replies').delete().eq('review_id', reviewId);
    if (text.trim().isNotEmpty) await _db.from('review_replies').insert({'review_id': reviewId, 'author_id': me, 'body': text.trim()});
  }

  Future<FeeRates> rates() async => FeeRates.fromRows(
        await _db.from('platform_settings').select('key, value').inFilter('key', const ['commission_bps', 'convenience_fee_bps', 'convenience_fee_tax_bps', 'payout_tds_bps']),
      );
}

final organizerRepositoryProvider = Provider((ref) => OrganizerRepository(ref.watch(supabaseProvider)));

final eventStatsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, id) => ref.watch(organizerRepositoryProvider).stats(id));
final guestListProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(organizerRepositoryProvider).guests(id));
final teamProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(organizerRepositoryProvider).team(id));

final myOrganizersProvider = FutureProvider.autoDispose<List<MyOrganizer>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  return me == null ? const [] : ref.watch(organizerRepositoryProvider).mine(me);
});

final hostedEventsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final orgs = await ref.watch(myOrganizersProvider.future);
  return orgs.isEmpty ? const [] : ref.watch(organizerRepositoryProvider).events(orgs.map((o) => o.id));
});

final hostedEventProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, id) => ref.watch(organizerRepositoryProvider).event(id));

final promoCodesProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(organizerRepositoryProvider).promoCodes(id));

/// The fallback rates are used when the server can't be asked.
final feeRatesProvider = FutureProvider<FeeRates>((ref) async {
  try {
    return await ref.watch(organizerRepositoryProvider).rates();
  } catch (_) {
    return const FeeRates();
  }
});
