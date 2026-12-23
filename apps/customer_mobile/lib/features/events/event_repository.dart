import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'event_filter.dart';
import 'package:bigshor_shared_models/event_models.dart';

class EventRepository {
  EventRepository(this._db);
  final SupabaseClient _db;

  /// Published events that haven't ended, soonest first.
  Future<List<EventSummary>> upcoming({int limit = 60}) => search(const EventFilter(), limit: limit);

  /// Upcoming events that match every part of [f]. Words match from their start, so "com" finds Comedy.
  Future<List<EventSummary>> search(EventFilter f, {int limit = 100}) async {
    var q = _db.from('events').select(EventSummary.selectColumns).eq('status', 'published').gt('ends_at', DateTime.now().toUtc().toIso8601String());
    final words = prefixQuery(f.text);
    if (words != null) q = q.textSearch('search', words, config: 'simple');
    if (f.categoryId != null) q = q.eq('category_id', f.categoryId!);
    if (f.onlineOnly) q = q.eq('mode', 'online');
    if (f.inPersonOnly) q = q.eq('mode', 'offline');
    if (f.city != null) q = q.eq('city', f.city!);
    final range = f.range(DateTime.now());
    if (range != null) {
      q = q.lt('starts_at', range.end.toUtc().toIso8601String()).gt('ends_at', range.start.toUtc().toIso8601String());
    }
    final rows = await q.order('starts_at').limit(limit);
    return f.refine(rows.map(EventSummary.fromRow).toList());
  }

  Future<List<EventCategory>> categories() async {
    final rows = await _db.from('categories').select('id, name, slug').order('sort');
    return [for (final r in rows) (id: r['id'] as int, name: r['name'] as String, slug: r['slug'] as String)];
  }

  /// Sessions in time order, with their speakers' names looked up by the caller.
  Future<List<Map<String, dynamic>>> sessions(String eventId) =>
      _db.from('event_sessions').select('id, title, description, starts_at, ends_at, location, speaker_ids').eq('event_id', eventId).order('starts_at');

  Future<List<Map<String, dynamic>>> speakers(String eventId) =>
      _db.from('speakers').select('id, name, title, bio, photo_url').eq('event_id', eventId).order('name');

  Future<List<Map<String, dynamic>>> reviews(String eventId) => _db
      .from('reviews')
      .select('id, rating, body, created_at, profile_id, profiles(id, full_name, avatar_url)')
      .eq('event_id', eventId)
      .order('created_at', ascending: false)
      .limit(50);

  Future<void> saveReview(String eventId, String userId, {required int rating, required String body, String? existingId}) {
    final values = {'rating': rating, 'body': body.trim().isEmpty ? null : body.trim()};
    return existingId == null
        ? _db.from('reviews').insert({'event_id': eventId, 'profile_id': userId, ...values})
        : _db.from('reviews').update(values).eq('id', existingId);
  }

  /// The join link of an online event. The server returns it only to ticket holders, from 30 minutes before the start.
  Future<String?> onlineLink(String eventId) async => await _db.rpc('event_online_link', params: {'p_event': eventId}) as String?;

  Future<Set<String>> savedEventIds(String userId) async {
    final rows = await _db.from('saved_items').select('item_id').eq('profile_id', userId).eq('item_type', 'event');
    return {for (final r in rows) r['item_id'] as String};
  }

  Future<void> setSaved(String userId, String eventId, bool saved) => saved
      ? _db.from('saved_items').upsert({'profile_id': userId, 'item_type': 'event', 'item_id': eventId})
      : _db.from('saved_items').delete().eq('profile_id', userId).eq('item_type', 'event').eq('item_id', eventId);

  Future<List<EventSummary>> byIds(Iterable<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _db.from('events').select(EventSummary.selectColumns).inFilter('id', ids.toList()).order('starts_at', ascending: false);
    return rows.map(EventSummary.fromRow).toList();
  }

  /// Staff only (row-level security). Ticket holders get a notification.
  Future<void> announce(String eventId, String authorId, String title, String body) =>
      _db.from('announcements').insert({'event_id': eventId, 'author_id': authorId, 'title': title.trim(), 'body': body.trim()});

  Future<void> deletePost(String postId) => _db.from('posts').delete().eq('id', postId);

  /// Gives reserved seats back when checkout is closed. Old servers don't have this; the hold then runs out by itself.
  Future<void> releaseHold(String orderId) async {
    try {
      await _db.rpc('release_my_hold', params: {'p_order': orderId});
    } catch (_) {
      // The hold ends on its own within minutes.
    }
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
      .select('id, body, created_at, author_id, profiles(id, full_name, username, avatar_url)')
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

final categoriesProvider = FutureProvider<List<EventCategory>>((ref) => ref.watch(eventRepositoryProvider).categories());

/// Ids of events I saved with the heart. Changes show at once and roll back if the server says no.
final savedEventsProvider = AsyncNotifierProvider<SavedEvents, Set<String>>(SavedEvents.new);

class SavedEvents extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final me = ref.watch(currentUserIdProvider);
    return me == null ? const {} : ref.watch(eventRepositoryProvider).savedEventIds(me);
  }

  Future<void> toggle(String eventId) async {
    final me = ref.read(currentUserIdProvider);
    if (me == null) return;
    final before = state.value ?? const <String>{};
    final saving = !before.contains(eventId);
    state = AsyncData(saving ? {...before, eventId} : ({...before}..remove(eventId)));
    try {
      await ref.read(eventRepositoryProvider).setSaved(me, eventId, saving);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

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
