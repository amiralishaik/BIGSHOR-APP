import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor_localization/words.dart';

typedef Row = Map<String, dynamic>;

List<Row> _rows(Object? value) => ((value as List?) ?? const []).map((r) => (r as Map).cast<String, dynamic>()).toList();
Row _row(Object? value) => ((value as Map?) ?? const {}).cast<String, dynamic>();

/// Everything around an event that isn't the event itself: questions, polls, posts, following and
/// waiting lists. Reads give an empty answer on a server that doesn't have the feature yet, so the
/// page simply leaves that part out.
class CommunityRepository {
  CommunityRepository(this._db);
  final SupabaseClient _db;

  Future<Object?> _rpc(String name, [Map<String, dynamic>? params]) async => await _db.rpc(name, params: params);
  Future<List<Row>> _list(String name, [Map<String, dynamic>? params]) => orIfMissing(() async => _rows(await _rpc(name, params)), const []);

  // Event page
  Future<Row> social(String eventId) => orIfMissing(() async => _row(await _rpc('event_social', {'p_event': eventId})), const {});
  Future<Row> details(String eventId) =>
      orIfMissing(() async => (await _db.from('event_details').select().eq('event_id', eventId).maybeSingle()) ?? const {}, const {});
  Future<List<Row>> faqs(String eventId) =>
      orIfMissing(() => _db.from('event_faqs').select('id, question, answer, sort').eq('event_id', eventId).order('sort'), const []);
  Future<void> logView(String eventId) async {
    try {
      await _rpc('log_event_view', {'p_event': eventId});
    } catch (_) {
      // Only a counter for the organizer.
    }
  }

  // Questions
  Future<List<Row>> questions(String eventId) => _list('event_questions_list', {'p_event': eventId});
  Future<void> ask(String eventId, String body) => _rpc('ask_question', {'p_event': eventId, 'p_body': body.trim()});
  Future<void> toggleQuestionVote(String id) => _rpc('toggle_question_vote', {'p_question': id});
  Future<void> answer(String id, String answer) => _rpc('answer_question', {'p_question': id, 'p_answer': answer.trim()});
  Future<void> hideQuestion(String id) => _rpc('hide_question', {'p_question': id});
  Future<void> deleteQuestion(String id) => _db.from('event_questions').delete().eq('id', id);

  // Polls. Null means the polls are for ticket holders.
  Future<List<Row>> polls(String eventId) => _list('event_polls', {'p_event': eventId});
  Future<void> createPoll(String eventId, String question, List<String> options, DateTime? closesAt) =>
      _rpc('create_poll', {'p_event': eventId, 'p_question': question.trim(), 'p_options': options, 'p_closes_at': closesAt?.toUtc().toIso8601String()});
  Future<void> vote(String optionId) => _rpc('vote_poll', {'p_option': optionId});
  Future<void> closePoll(String id) => _rpc('close_poll', {'p_poll': id});

  // Feed
  Future<List<Row>> feed(String eventId) => _list('event_feed', {'p_event': eventId});
  Future<void> toggleLike(String postId) => _rpc('toggle_post_like', {'p_post': postId});
  Future<List<Row>> comments(String postId) => _list('post_comments_list', {'p_post': postId});
  Future<void> comment(String postId, String body) => _rpc('add_comment', {'p_post': postId, 'p_body': body.trim()});
  Future<void> deleteComment(String id) => _db.from('post_comments').delete().eq('id', id);
  Future<void> pin(String postId, bool pinned) => _rpc('pin_post', {'p_post': postId, 'p_pinned': pinned});

  // Notifications
  /// Removes my own notifications. A server that doesn't allow it yet removes nothing and gives no error, so that is checked.
  Future<void> clearNotifications(List<String> ids) async {
    if ((await _db.from('notifications').delete().inFilter('id', ids).select('id')).isEmpty) throw const PostgrestException(message: 'not_allowed');
  }

  // Following and waiting
  Future<void> setFollowing(String organizerId, String me, bool follow) => follow
      ? _db.from('organizer_follows').upsert({'organizer_id': organizerId, 'profile_id': me}, ignoreDuplicates: true)
      : _db.from('organizer_follows').delete().eq('organizer_id', organizerId).eq('profile_id', me);
  Future<void> joinWaitlist(String eventId) => _rpc('join_waitlist', {'p_event': eventId});
  Future<void> leaveWaitlist(String eventId, String me) => _db.from('waitlist_entries').delete().eq('event_id', eventId).eq('profile_id', me);
  Future<Row> organizerPage(String key) async => _row(await _rpc('organizer_page', {'p_key': key}));
  Future<List<Row>> followed() => _list('my_followed_organizers');

  // Reviews and feedback
  Future<List<Row>?> reviews(String eventId) => orIfMissing<List<Row>?>(() async => _rows(await _rpc('event_reviews', {'p_event': eventId})), null);
  Future<void> sendFeedback(String eventId, String me, {required int score, String? best, String? improve}) =>
      _db.from('event_feedback').insert({'event_id': eventId, 'profile_id': me, 'score': score, 'best': _orNull(best), 'improve': _orNull(improve)});
  Future<bool> gaveFeedback(String eventId) =>
      orIfMissing(() async => (await _db.from('event_feedback').select('event_id').eq('event_id', eventId).maybeSingle()) != null, true);

  // Home
  Future<Row> discoverCounts() => orIfMissing(() async => _row(await _rpc('discover_counts')), const {});
  Future<List<Row>> recommended({int limit = 10}) => _list('recommended_events', {'p_limit': limit});
  Future<Row> homeBanner() => orIfMissing(() async {
        final row = await _db.from('platform_settings').select('value').eq('key', 'home_banner').maybeSingle();
        return _row(row?['value']);
      }, const {});

  // Me
  Future<Row> stats() => orIfMissing(() async => _row(await _rpc('my_stats')), const {});
  Future<Row> exportMyData() async => _row(await _rpc('export_my_data'));
  Future<List<({int id, String name, String group})>> interests() async => [
        for (final r in await _db.from('interests').select('id, name, category').order('name'))
          (id: r['id'] as int, name: r['name'] as String, group: (r['category'] as String?) ?? words.communityRepositoryOther),
      ];
  Future<Set<int>> myInterests(String me) async => {for (final r in await _db.from('profile_interests').select('interest_id').eq('profile_id', me)) r['interest_id'] as int};
  Future<void> setInterests(String me, Set<int> before, Set<int> after) async {
    final add = after.difference(before), remove = before.difference(after);
    if (add.isNotEmpty) await _db.from('profile_interests').insert([for (final i in add) {'profile_id': me, 'interest_id': i}]);
    if (remove.isNotEmpty) await _db.from('profile_interests').delete().eq('profile_id', me).inFilter('interest_id', remove.toList());
  }

  Future<Row> extras(String profileId) =>
      orIfMissing(() async => (await _db.from('profile_extras').select().eq('profile_id', profileId).maybeSingle()) ?? const {}, const {});
  Future<void> saveExtras(String me, Row values) => _db.from('profile_extras').upsert({'profile_id': me, ...values});
  Future<Row> notificationPreferences(String me) =>
      orIfMissing(() async => (await _db.from('notification_preferences').select().eq('profile_id', me).maybeSingle()) ?? const {}, const {});
  Future<void> saveNotificationPreferences(String me, Row values) => _db.from('notification_preferences').upsert({'profile_id': me, ...values});

  // People
  Future<Row> personContext(String personId) => orIfMissing(() async => _row(await _rpc('person_context', {'p_person': personId})), const {});
  Future<String?> contactNote(String otherId) =>
      orIfMissing(() async => (await _db.from('contact_notes').select('body').eq('other_id', otherId).maybeSingle())?['body'] as String?, null);
  Future<void> saveContactNote(String me, String otherId, String body) => body.trim().isEmpty
      ? _db.from('contact_notes').delete().eq('owner_id', me).eq('other_id', otherId)
      : _db.from('contact_notes').upsert({'owner_id': me, 'other_id': otherId, 'body': body.trim()});
  Future<void> setSilenced(String conversationId, bool silenced) => _rpc('set_conversation_silenced', {'p_conversation': conversationId, 'p_silenced': silenced});
  Future<void> react(String messageId, String me, String? emoji) => emoji == null
      ? _db.from('message_reactions').delete().eq('message_id', messageId).eq('profile_id', me)
      : _db.from('message_reactions').upsert({'message_id': messageId, 'profile_id': me, 'emoji': emoji});

  /// Every reaction in a conversation, by message, or null on a server that doesn't have them.
  Future<Map<String, List<Row>>?> reactions(String conversationId) => orIfMissing<Map<String, List<Row>>?>(() async {
        final out = <String, List<Row>>{};
        for (final r in await _db.from('message_reactions').select('message_id, profile_id, emoji, messages!inner(conversation_id)').eq('messages.conversation_id', conversationId).limit(1000)) {
          (out[r['message_id'] as String] ??= []).add(r);
        }
        return out;
      }, null);

  /// The conversations I quietened, or null on a server that doesn't have it.
  Future<Set<String>?> silenced(String me) => orIfMissing<Set<String>?>(
      () async => {for (final r in await _db.from('conversation_members').select('conversation_id').eq('profile_id', me).eq('silenced', true)) r['conversation_id'] as String}, null);

  // Support
  Future<List<Row>> mySupportRequests() =>
      orIfMissing(() => _db.from('support_requests').select().order('created_at', ascending: false).limit(50), const []);
  Future<void> contactSupport(String me, {required String topic, required String body, String? orderId, required String appVersion}) =>
      _db.from('support_requests').insert({'profile_id': me, 'topic': topic, 'body': body.trim(), 'order_id': orderId, 'app_version': appVersion});
}

String? _orNull(String? s) => (s ?? '').trim().isEmpty ? null : s!.trim();

final communityProvider = Provider((ref) => CommunityRepository(ref.watch(supabaseProvider)));

final eventSocialProvider = FutureProvider.autoDispose.family<Row, String>((ref, id) => ref.watch(communityProvider).social(id));
final eventDetailsProvider = FutureProvider.autoDispose.family<Row, String>((ref, id) => ref.watch(communityProvider).details(id));
final eventFaqsProvider = FutureProvider.autoDispose.family<List<Row>, String>((ref, id) => ref.watch(communityProvider).faqs(id));
final eventQuestionsProvider = FutureProvider.autoDispose.family<List<Row>, String>((ref, id) => ref.watch(communityProvider).questions(id));
final eventPollsProvider = FutureProvider.autoDispose.family<List<Row>, String>((ref, id) => ref.watch(communityProvider).polls(id));
final eventFeedProvider = FutureProvider.autoDispose.family<List<Row>, String>((ref, id) => ref.watch(communityProvider).feed(id));
final postCommentsProvider = FutureProvider.autoDispose.family<List<Row>, String>((ref, id) => ref.watch(communityProvider).comments(id));
final organizerPageProvider = FutureProvider.autoDispose.family<Row, String>((ref, key) => ref.watch(communityProvider).organizerPage(key));
final followedOrganizersProvider = FutureProvider.autoDispose<List<Row>>((ref) => ref.watch(communityProvider).followed());
final gaveFeedbackProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) => ref.watch(communityProvider).gaveFeedback(id));
final discoverCountsProvider = FutureProvider<Row>((ref) => ref.watch(communityProvider).discoverCounts());
final homeBannerProvider = FutureProvider<Row>((ref) => ref.watch(communityProvider).homeBanner());
final recommendedProvider = FutureProvider<List<Row>>((ref) async => ref.watch(currentUserIdProvider) == null ? const [] : ref.watch(communityProvider).recommended());
final myStatsProvider = FutureProvider.autoDispose<Row>((ref) => ref.watch(communityProvider).stats());
final interestListProvider = FutureProvider((ref) => ref.watch(communityProvider).interests());
final myInterestsProvider = FutureProvider.autoDispose<Set<int>>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  return me == null ? const {} : ref.watch(communityProvider).myInterests(me);
});
final profileExtrasProvider = FutureProvider.autoDispose.family<Row, String>((ref, id) => ref.watch(communityProvider).extras(id));
final notificationPreferencesProvider = FutureProvider.autoDispose<Row>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  return me == null ? const {} : ref.watch(communityProvider).notificationPreferences(me);
});
final personContextProvider = FutureProvider.autoDispose.family<Row, String>((ref, id) => ref.watch(communityProvider).personContext(id));
final contactNoteProvider = FutureProvider.autoDispose.family<String?, String>((ref, id) => ref.watch(communityProvider).contactNote(id));
final chatReactionsProvider = FutureProvider.autoDispose.family<Map<String, List<Row>>?, String>((ref, id) => ref.watch(communityProvider).reactions(id));
final silencedChatsProvider = FutureProvider<Set<String>?>((ref) async {
  final me = ref.watch(currentUserIdProvider);
  return me == null ? null : ref.watch(communityProvider).silenced(me);
});
final supportRequestsProvider = FutureProvider.autoDispose<List<Row>>((ref) => ref.watch(communityProvider).mySupportRequests());
