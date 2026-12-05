import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase.dart';
import 'event_models.dart';

class EventRepository {
  EventRepository(this._db);
  final SupabaseClient _db;

  Future<List<EventSummary>> upcoming({String? city, int limit = 30}) async {
    var q = _db.from('events').select(EventSummary.selectColumns).eq('status', 'published').gt('ends_at', DateTime.now().toUtc().toIso8601String());
    if (city != null) q = q.eq('city', city);
    final rows = await q.order('starts_at').limit(limit);
    return rows.map(EventSummary.fromRow).toList();
  }

  /// Text search across title, summary and city (Postgres full-text search).
  Future<List<EventSummary>> search(String query) async {
    final rows = await _db
        .from('events')
        .select(EventSummary.selectColumns)
        .eq('status', 'published')
        .textSearch('search', query, type: TextSearchType.websearch, config: 'simple')
        .order('starts_at')
        .limit(50);
    return rows.map(EventSummary.fromRow).toList();
  }

  Future<EventSummary> byId(String id) async {
    final row = await _db.from('events').select(EventSummary.selectColumns).eq('id', id).single();
    return EventSummary.fromRow(row);
  }

  /// Attendees who opted in. Row-level security returns rows only to ticket holders while networking is open.
  Future<List<Map<String, dynamic>>> attendees(String eventId) async {
    final rows = await _db
        .from('event_attendance')
        .select('profile_id, show_sections, profiles(id, full_name, username, headline, avatar_url, is_verified)')
        .eq('event_id', eventId)
        .eq('visible_in_directory', true);
    return rows.where((r) => r['profiles'] != null).toList();
  }

  Future<Map<String, dynamic>?> myAttendance(String eventId, String userId) =>
      _db.from('event_attendance').select().eq('event_id', eventId).eq('profile_id', userId).maybeSingle();

  Future<void> setVisibility(String eventId, bool visible, List<String> sections) =>
      _db.rpc('set_attendee_visibility', params: {'p_event': eventId, 'p_visible': visible, 'p_sections': sections});

  Future<List<Map<String, dynamic>>> announcements(String eventId) =>
      _db.from('announcements').select().eq('event_id', eventId).order('created_at', ascending: false);

  Future<List<Map<String, dynamic>>> posts(String eventId) => _db
      .from('posts')
      .select('id, body, created_at, profiles(full_name, username, avatar_url)')
      .eq('event_id', eventId)
      .order('created_at', ascending: false)
      .limit(50);

  Future<void> addPost(String eventId, String authorId, String body) =>
      _db.from('posts').insert({'event_id': eventId, 'author_id': authorId, 'body': body});

  /// Reserve tickets and get Razorpay checkout details (see supabase/functions/checkout-create).
  Future<Map<String, dynamic>> startCheckout(String eventId, Selection selection, {String? promoCode}) async {
    final res = await _db.functions.invoke('checkout-create', body: {
      'event_id': eventId,
      'items': selection.toItems(),
      if (promoCode != null && promoCode.trim().isNotEmpty) 'promo_code': promoCode.trim(),
    });
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<void> sendConnectionRequest(String to, {String? note, String? eventId}) =>
      _db.rpc('send_connection_request', params: {'p_to': to, 'p_note': note, 'p_event': eventId});
}

final eventRepositoryProvider = Provider((ref) => EventRepository(ref.watch(supabaseProvider)));

final upcomingEventsProvider = FutureProvider((ref) => ref.watch(eventRepositoryProvider).upcoming());

final eventProvider = FutureProvider.family<EventSummary, String>((ref, id) => ref.watch(eventRepositoryProvider).byId(id));

final attendeesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).attendees(id),
);

final latestNewsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref
    .watch(supabaseProvider)
    .from('news_articles')
    .select('id, title, summary, url, image_url, published_at')
    .order('published_at', ascending: false)
    .limit(10));
