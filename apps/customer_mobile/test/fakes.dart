import 'package:bigshor_api_client/supabase.dart';
import 'package:bigshor/features/connect/connect_screen.dart';
import 'package:bigshor/features/connect/inbox.dart';
import 'package:bigshor/features/events/community_repository.dart' hide Row;
import 'package:bigshor/features/events/event_filter.dart';
import 'package:bigshor_shared_models/event_models.dart';
import 'package:bigshor/features/events/event_repository.dart';
import 'package:bigshor/features/notifications/notifications_screen.dart';
import 'package:bigshor/features/organizer/host_math.dart';
import 'package:bigshor/features/organizer/organizer_repository.dart';
import 'package:bigshor/features/profile/profile_sections.dart';
import 'package:bigshor/features/tickets/orders_screen.dart';
import 'package:bigshor/features/tickets/tickets_screen.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// Sample data for every screen, so widget tests run without a server.
const me = 'me';
final now = DateTime.now();
String iso(Duration fromNow) => now.add(fromNow).toUtc().toIso8601String();

Map<String, dynamic> person(String id, String name, [String? headline]) => {'id': id, 'full_name': name, 'username': name.split(' ').first.toLowerCase(), 'headline': headline};

EventSummary sampleEvent({
  String id = 'e1',
  String title = 'Monsoon Beats Live',
  Duration startsIn = const Duration(days: 9),
  String status = 'published',
  String mode = 'offline',
  String category = 'Concerts',
  bool featured = false,
  List<TicketTier>? tiers,
}) =>
    EventSummary(
      id: id,
      title: title,
      summary: 'Six indie bands, one rooftop and a lot of rain.',
      description: 'Bring a jacket. Food trucks from 6 pm.',
      startsAt: now.add(startsIn),
      endsAt: now.add(startsIn + const Duration(hours: 4)),
      status: status,
      mode: mode,
      city: mode == 'online' ? null : 'Bengaluru',
      venueName: mode == 'online' ? null : 'The Hangar',
      venueAddress: mode == 'online' ? null : '12 Outer Ring Road',
      organizerName: 'Bangalore Builders',
      organizerId: 'o1',
      category: category,
      isFeatured: featured,
      cancelledReason: status == 'cancelled' ? 'Heavy rain is forecast.' : null,
      refundPolicy: const {
        'windows': [
          {'hours_before': 168, 'percent': 100},
          {'hours_before': 24, 'percent': 50},
        ],
      },
      tiers: tiers ??
          const [
            TicketTier(id: 't1', name: 'General', description: 'Standing', pricePaise: 49900, remaining: 120, maxPerOrder: 6),
            TicketTier(id: 't2', name: 'Front row', description: 'Seated, with a welcome drink', pricePaise: 149900, remaining: 4, maxPerOrder: 4),
            TicketTier(id: 't3', name: 'Early bird', pricePaise: 29900, remaining: 0, maxPerOrder: 2),
          ],
    );

class FakeEventRepository implements EventRepository {
  FakeEventRepository(this.events);
  final List<EventSummary> events;
  final saved = <String>{'e2'};
  final released = <String>[];
  bool failWrites = false;

  @override
  Future<EventSummary> byId(String id) async => events.firstWhere((e) => e.id == id);
  @override
  Future<List<EventSummary>> search(EventFilter f, {int limit = 100}) async =>
      f.refine(events.where((e) => e.title.toLowerCase().contains(f.text.toLowerCase())).toList());
  @override
  Future<List<EventSummary>> upcoming({int limit = 60}) async => events;
  @override
  Future<List<EventSummary>> byIds(Iterable<String> ids) async => events.where((e) => ids.contains(e.id)).toList();
  @override
  Future<List<EventCategory>> categories() async => const [(id: 1, name: 'Concerts', slug: 'concerts'), (id: 2, name: 'Comedy', slug: 'comedy'), (id: 3, name: 'Business', slug: 'business')];
  @override
  Future<Set<String>> savedEventIds(String userId) async => {...saved};
  @override
  Future<void> setSaved(String userId, String eventId, bool v) async {
    if (failWrites) throw Exception('no');
    v ? saved.add(eventId) : saved.remove(eventId);
  }

  @override
  Future<List<Map<String, dynamic>>> sessions(String eventId) async => [
        {'id': 's1', 'title': 'Doors and food trucks', 'starts_at': iso(const Duration(days: 9)), 'location': 'Terrace', 'speaker_ids': const []},
        {'id': 's2', 'title': 'Opening set', 'starts_at': iso(const Duration(days: 9, hours: 1)), 'speaker_ids': const ['p1']},
      ];
  @override
  Future<List<Map<String, dynamic>>> speakers(String eventId) async => [
        {'id': 'p1', 'name': 'Nila Menon', 'title': 'Singer', 'bio': 'Plays the veena over loops.'},
      ];
  @override
  Future<List<Map<String, dynamic>>> reviews(String eventId) async => [
        {'id': 'r1', 'rating': 5, 'body': 'Best night of the year.', 'created_at': iso(const Duration(days: -1)), 'profile_id': 'u2', 'profiles': person('u2', 'Asha Rao')},
        {'id': 'r2', 'rating': 4, 'body': null, 'created_at': iso(const Duration(days: -2)), 'profile_id': 'u3', 'profiles': null},
      ];
  @override
  Future<List<Map<String, dynamic>>> attendees(String eventId) async => [
        {'profile_id': 'u2', 'profiles': person('u2', 'Asha Rao', 'Community builder')},
        {'profile_id': 'u3', 'profiles': person('u3', 'Ravi Kumar', 'Product designer')},
        {'profile_id': 'u4', 'profiles': person('u4', 'Meera Iyer', 'Founder, fintech')},
        {'profile_id': me, 'profiles': person(me, 'Amir Ali')},
      ];
  @override
  Future<Map<String, dynamic>?> myAttendance(String eventId, String userId) async => {'visible_in_directory': true, 'show_sections': ['personal']};
  @override
  Future<void> setVisibility(String eventId, bool visible, List<String> sections) async {
    if (failWrites) throw Exception('no');
  }

  @override
  Future<List<Map<String, dynamic>>> posts(String eventId) async => [
        {'id': 'x1', 'author_id': me, 'body': 'Anyone sharing a cab from Indiranagar?', 'created_at': iso(const Duration(minutes: -20)), 'profiles': person(me, 'Amir Ali')},
        {'id': 'x2', 'author_id': 'u9', 'body': 'See you there!', 'created_at': iso(const Duration(hours: -30)), 'profiles': null},
      ];
  @override
  Future<List<Map<String, dynamic>>> announcements(String eventId) async => [
        {'title': 'Doors open at 6', 'body': 'Come early for the food trucks.', 'created_at': iso(const Duration(hours: -2))},
      ];
  @override
  Future<Map<String, dynamic>> startCheckout(String eventId, Selection selection, {String? promoCode}) async => {
        'order_id': 'order1',
        'status': 'pending',
        'amount_paise': 102154,
        'currency': 'INR',
        'razorpay_order_id': 'rzp',
        'razorpay_key_id': 'key',
        'hold_expires_at': now.add(const Duration(minutes: 10)).toUtc().toIso8601String(),
        'breakdown': {'subtotal': 99800, 'discount': 0, 'convenience_fee': 1996, 'fee_tax': 358},
      };
  @override
  Future<void> releaseHold(String orderId) async => released.add(orderId);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Records what the organizer screens send, and serves two events: a draft and one on sale.
class FakeOrganizerRepository implements OrganizerRepository {
  final calls = <String>[];
  Map<String, dynamic>? lastValues;
  List<MyOrganizer> organizers = const [(id: 'o1', name: 'Bangalore Builders', slug: 'bangalore-builders', verified: false, role: 'owner')];

  static const _tier = {'id': 't1', 'name': 'General', 'price_paise': 49900, 'quantity': 200, 'sold': 80, 'max_per_order': 6, 'sort': 0};

  @override
  Future<List<MyOrganizer>> mine(String userId) async => organizers;
  @override
  Future<void> create(String name, String slug, String kind) async => calls.add('create $slug $kind');
  @override
  Future<List<Map<String, dynamic>>> events(Iterable<String> ids) async => [
        {'id': 'live', 'title': 'Monsoon Beats Live', 'status': 'published', 'starts_at': iso(const Duration(days: 9)), 'ends_at': iso(const Duration(days: 9, hours: 4)), 'organizer_id': 'o1', 'ticket_tiers': const [_tier]},
        {'id': 'draft', 'title': 'Founders Mixer', 'status': 'draft', 'starts_at': iso(const Duration(days: 20)), 'ends_at': iso(const Duration(days: 20, hours: 2)), 'organizer_id': 'o1', 'ticket_tiers': const []},
      ];
  @override
  Future<Map<String, dynamic>> event(String id) async => {
        ...(await events(const ['o1'])).firstWhere((e) => e['id'] == id),
        'mode': 'offline',
        'summary': 'Six indie bands, one rooftop.',
        'description': 'Bring a jacket.',
        'city': 'Bengaluru',
        'timezone': 'Asia/Kolkata',
        'refund_policy': const {'windows': [{'hours_before': 168, 'percent': 100}, {'hours_before': 24, 'percent': 50}]},
        'venue_id': id == 'draft' ? null : 'v1',
        'category_id': 1,
        'venues': id == 'draft' ? null : const {'name': 'The Hangar', 'address': '12 Outer Ring Road'},
        'organizers': const {'id': 'o1', 'name': 'Bangalore Builders', 'kyc_status': 'pending'},
        'categories': const {'name': 'Concerts'},
      };
  @override
  Future<String> createEvent(Map<String, dynamic> values) async {
    calls.add('createEvent');
    lastValues = values;
    return 'draft';
  }

  @override
  Future<void> updateEvent(String id, Map<String, dynamic> values) async {
    calls.add('updateEvent $id');
    lastValues = values;
  }

  @override
  Future<void> saveTier(String eventId, Map<String, dynamic> values, {String? id}) async {
    calls.add('saveTier $id');
    lastValues = values;
  }

  @override
  Future<List<Map<String, dynamic>>> promoCodes(String eventId) async => [
        {'id': 'pc', 'code': 'FRIENDS20', 'kind': 'percent', 'value': 20, 'max_uses': 50, 'used': 3, 'valid_until': null},
      ];
  @override
  Future<String> submit(String eventId) async {
    calls.add('submit $eventId');
    return 'in_review';
  }

  @override
  Future<Map<String, dynamic>> stats(String eventId) async => {
        'views': 1250, 'saves': 54, 'waitlist': 3, 'sold': 80, 'checked_in': 0, 'cancelled': 2, 'sales_paise': 3992000, 'discounts_paise': 49900,
        'tiers': const [{'name': 'General', 'sold': 80, 'quantity': 200, 'price_paise': 49900}],
        'daily': [for (var i = 13; i >= 0; i--) {'day': iso(Duration(days: -i)).substring(0, 10), 'tickets': i * 2}],
        'feedback': const {'count': 2, 'average': 8.5, 'comments': [{'best': 'The sound', 'improve': 'More water'}]},
      };
  @override
  Future<List<Map<String, dynamic>>> guests(String eventId) async => [
        {'ticket_id': 'aabbccdd-0000-0000-0000-000000000001', 'holder': 'Asha Rao', 'tier': 'General', 'status': 'checked_in', 'checked_in_at': iso(const Duration(minutes: -30)), 'booked_at': iso(const Duration(days: -3))},
        {'ticket_id': 'aabbccdd-0000-0000-0000-000000000002', 'holder': 'Ravi Kumar', 'tier': 'General', 'status': 'valid', 'checked_in_at': null, 'booked_at': iso(const Duration(days: -3))},
      ];
  @override
  Future<List<Map<String, dynamic>>> team(String organizerId) async => const [
        {'profile_id': me, 'full_name': 'Amir Ali', 'username': 'amiralishaik', 'role': 'owner'},
        {'profile_id': 'u2', 'full_name': 'Asha Rao', 'username': 'asha', 'role': 'scanner'},
      ];
  @override
  Future<void> addTeamMember(String organizerId, String username, String role) async => calls.add('add $username $role');
  @override
  Future<void> removeTeamMember(String organizerId, String profileId) async => calls.add('remove $profileId');
  @override
  Future<void> saveDetails(String eventId, Map<String, dynamic> values) async => lastValues = values;
  @override
  Future<void> saveFaq(String eventId, String question, String answer, {String? id, int sort = 0}) async => calls.add('faq $id $question=$answer');
  @override
  Future<void> replyToReview(String reviewId, String me, String text) async => calls.add('reply $reviewId $text');
  @override
  Future<void> cancel(String eventId, String reason) async => calls.add('cancel $eventId $reason');
  @override
  Future<FeeRates> rates() async => const FeeRates();

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// A server without the community features by default, so screens show what they did before.
/// With [full] it has some of everything. Writes are kept in [calls].
class FakeCommunityRepository implements CommunityRepository {
  FakeCommunityRepository({this.full = false});
  final bool full;
  final calls = <String>[];
  Map<String, dynamic>? lastValues;
  String? myVote;
  int waiting = 0;

  Future<T> _have<T>(T some, T none) async => full ? some : none;

  @override
  Future<void> logView(String eventId) async => calls.add('view $eventId');
  @override
  Future<Map<String, dynamic>> social(String eventId) => _have({'going': 128, 'saved': 54, 'followers': 900, 'following': false, 'waitlisted': waiting > 0, 'organizer_events': 12, 'organizer_rating': 4.6}, const {});
  @override
  Future<Map<String, dynamic>> details(String eventId) => _have({'event_id': eventId, 'min_age': 18, 'doors_open_minutes': 45, 'languages': ['Hindi', 'English'], 'parking': 'Free for two-wheelers'}, const {});
  @override
  Future<List<Map<String, dynamic>>> faqs(String eventId) => _have([{'id': 'f1', 'question': 'Can I come late?', 'answer': 'Yes, until 9 pm.', 'sort': 0}], const []);
  @override
  Future<List<Map<String, dynamic>>> questions(String eventId) => _have([{'id': 'q1', 'body': 'Is there parking?', 'asked_by': 'Meera', 'answer': null, 'votes': 1, 'is_mine': false, 'voted': false}], const []);
  @override
  Future<List<Map<String, dynamic>>> polls(String eventId) => _have([
        {
          'id': 'p1', 'question': 'What time suits you best?', 'closed': false, 'closes_at': iso(const Duration(days: 2)), 'my_option': myVote, 'total': 9 + (myVote == null ? 0 : 1),
          'options': [
            for (final (id, label, votes) in const [('o1', '6 pm', 3), ('o2', '7 pm', 6)]) {'id': id, 'label': label, 'votes': myVote == null ? null : votes + (myVote == id ? 1 : 0)},
          ],
        },
      ], const []);
  @override
  Future<void> vote(String optionId) async {
    calls.add('vote $optionId');
    myVote = optionId;
  }

  @override
  Future<void> createPoll(String eventId, String question, List<String> options, DateTime? closesAt) async => calls.add('poll $question ${options.join('/')} ${closesAt == null ? 'open' : 'closes'}');
  @override
  Future<void> closePoll(String id) async => calls.add('close $id');
  @override
  Future<List<Map<String, dynamic>>> feed(String eventId) => _have([
        {'id': 'x1', 'author_id': 'u7', 'author_name': 'Bangalore Builders', 'is_organizer': true, 'body': 'Doors at 6. Bring a jacket.', 'created_at': iso(const Duration(hours: -3)), 'pinned': true, 'likes': 14, 'liked': false, 'comments': 2},
        {'id': 'x2', 'author_id': me, 'author_name': 'Amir Ali', 'is_organizer': false, 'body': 'Anyone sharing a cab?', 'created_at': iso(const Duration(minutes: -20)), 'pinned': false, 'likes': 0, 'liked': false, 'comments': 0},
      ], const []);
  @override
  Future<void> toggleLike(String postId) async => calls.add('like $postId');
  @override
  Future<void> pin(String postId, bool pinned) async => calls.add('pin $postId $pinned');
  @override
  Future<List<Map<String, dynamic>>> comments(String postId) => _have([
        {'id': 'm1', 'author_id': 'u2', 'author_name': 'Asha Rao', 'body': 'Thanks, see you there', 'created_at': iso(const Duration(hours: -1))},
        {'id': 'm2', 'author_id': me, 'author_name': 'Amir Ali', 'body': 'Me too', 'created_at': iso(const Duration(minutes: -5))},
      ], const []);
  @override
  Future<void> comment(String postId, String body) async => calls.add('comment $postId $body');
  @override
  Future<void> clearNotifications(List<String> ids) async => calls.add('clear ${ids.join(',')}');
  @override
  Future<void> setFollowing(String organizerId, String me, bool follow) async => calls.add('follow $organizerId $follow');
  @override
  Future<void> joinWaitlist(String eventId) async {
    waiting++;
    calls.add('waitlist $eventId');
  }

  @override
  Future<Map<String, dynamic>> organizerPage(String key) => _have({'id': 'o1', 'name': 'Bangalore Builders', 'slug': 'bangalore-builders', 'kind': 'company', 'description': 'Meetups for people who make things.', 'verified': true, 'since': iso(const Duration(days: -400)), 'followers': 900, 'following': false, 'events_held': 12, 'rating': 4.6, 'reviews': 88}, const {});
  @override
  Future<List<Map<String, dynamic>>> followed() => _have([{'id': 'o1', 'name': 'Bangalore Builders', 'slug': 'bangalore-builders', 'upcoming': 2}], const []);
  @override
  Future<List<Map<String, dynamic>>?> reviews(String eventId) => _have([
        {'id': 'r1', 'profile_id': 'u2', 'name': 'Asha', 'rating': 5, 'body': 'Best night of the year.', 'created_at': iso(const Duration(days: -1)), 'reply': 'Thank you, Asha.', 'reply_at': iso(Duration.zero)},
        {'id': 'r2', 'profile_id': 'u3', 'name': 'Ravi', 'rating': 2, 'body': 'Too loud.', 'created_at': iso(const Duration(days: -2)), 'reply': null, 'reply_at': null},
      ], null);
  @override
  Future<bool> gaveFeedback(String eventId) async => !full;
  @override
  Future<void> sendFeedback(String eventId, String me, {required int score, String? best, String? improve}) async => calls.add('feedback $eventId $score');
  @override
  Future<Map<String, dynamic>> discoverCounts() => _have({'cities': [{'name': 'Bengaluru', 'count': 6}], 'categories': const {}}, const {});
  @override
  Future<List<Map<String, dynamic>>> recommended({int limit = 10}) => _have([{'event_id': 'e2', 'reason': 'Matches your interests'}], const []);
  @override
  Future<Map<String, dynamic>> homeBanner() => _have({'active': true, 'title': 'New year, new people', 'body': 'See what is on this week.', 'link': '/explore'}, const {});
  @override
  Future<Map<String, dynamic>> stats() => _have({'attended': 7, 'upcoming': 2, 'connections': 31, 'cities': 3, 'reviews': 4, 'following': 5}, const {});
  @override
  Future<List<({int id, String name, String group})>> interests() async => const [(id: 1, name: 'Live music', group: 'Arts'), (id: 2, name: 'Hiking', group: 'Outdoors'), (id: 3, name: 'Startups', group: 'Work')];
  @override
  Future<Set<int>> myInterests(String me) async => {1};
  @override
  Future<void> setInterests(String me, Set<int> before, Set<int> after) async => calls.add('interests ${(after.toList()..sort()).join(',')}');
  @override
  Future<Map<String, dynamic>> extras(String profileId) => _have({'profile_id': profileId, 'pronouns': 'they/them'}, const {});
  @override
  Future<Map<String, dynamic>> notificationPreferences(String me) async => const {};
  @override
  Future<void> saveNotificationPreferences(String me, Map<String, dynamic> values) async => lastValues = values;
  @override
  Future<Map<String, dynamic>> personContext(String personId) async => const {};
  @override
  Future<String?> contactNote(String otherId) async => null;
  @override
  Future<Map<String, List<Map<String, dynamic>>>?> reactions(String conversationId) async => full ? const {} : null;
  @override
  Future<Set<String>?> silenced(String me) => _have({'k1'}, null);
  @override
  Future<List<Map<String, dynamic>>> mySupportRequests() => _have([{'id': 's1', 'topic': 'refund', 'body': 'Where is my refund?', 'status': 'answered', 'reply': 'It was sent on Monday.', 'created_at': iso(const Duration(days: -1))}], const []);
  @override
  Future<void> contactSupport(String me, {required String topic, required String body, String? orderId, required String appVersion}) async => calls.add('support $topic $body');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

List<EventSummary> sampleEvents() => [
      sampleEvent(featured: true),
      sampleEvent(id: 'e2', title: 'Founders Mixer', category: 'Business', startsIn: const Duration(days: 2), tiers: const [TicketTier(id: 'f', name: 'Free entry', pricePaise: 0, remaining: 40, maxPerOrder: 2)]),
      sampleEvent(id: 'e3', title: 'Stand-up Saturday', category: 'Comedy', startsIn: const Duration(days: 4)),
      sampleEvent(id: 'e4', title: 'Ask me anything: seed rounds', category: 'Business', mode: 'online', startsIn: const Duration(days: 5)),
      sampleEvent(id: 'e5', title: 'Skandagiri night trek', category: 'Outdoors', startsIn: const Duration(days: 6), tiers: const [TicketTier(id: 's', name: 'Trek', pricePaise: 89900, remaining: 0, maxPerOrder: 2)]),
      sampleEvent(id: 'e6', title: 'Clay and coffee', category: 'Workshops', startsIn: const Duration(days: 7)),
      sampleEvent(id: 'e7', title: 'Sunday football', category: 'Sports', startsIn: const Duration(days: 8)),
    ];

Map<String, dynamic> sampleTicket(String id, {String status = 'valid', bool cached = false, EventSummary? event}) {
  final e = event ?? sampleEvent();
  return {
    'id': id,
    'status': status,
    'order_id': 'o1',
    'ticket_tiers': {'name': 'General'},
    'orders': {'subtotal_paise': 99800, 'discount_paise': 0},
    'events': {
      'id': e.id,
      'title': e.title,
      'starts_at': e.startsAt.toUtc().toIso8601String(),
      'ends_at': e.endsAt.toUtc().toIso8601String(),
      'city': e.city,
      'refund_policy': e.refundPolicy,
      'venues': {'name': e.venueName},
    },
    if (cached) '_cached': true,
  };
}

/// Everything a signed-in person's screens need.
List<Override> signedIn(FakeEventRepository repo, {List<Map<String, dynamic>>? tickets, FakeOrganizerRepository? host, FakeCommunityRepository? community}) => [
      communityProvider.overrideWithValue(community ?? FakeCommunityRepository()),
      organizerRepositoryProvider.overrideWithValue(host ?? FakeOrganizerRepository()),
      currentUserIdProvider.overrideWithValue(me),
      eventRepositoryProvider.overrideWithValue(repo),
      liveUpdatesProvider.overrideWithValue(null),
      upcomingEventsProvider.overrideWith((ref) async => repo.events),
      latestNewsProvider.overrideWith((ref) async => [
            {'title': 'Bengaluru gets a new open-air stage', 'summary': 'Opens in January with a week of free shows.', 'url': 'https://news.bigshor.com/a', 'published_at': iso(const Duration(hours: -5))},
          ]),
      myProfileProvider.overrideWith((ref) async => {
            ...person(me, 'Amir Ali', 'Founder, BIGSHOR'),
            'username': 'amiralishaik',
            'city': 'Bengaluru',
            'is_verified': true,
            'discoverable': true,
          }),
      mySectionsProvider.overrideWith((ref) async => [
            {
              'id': 'w',
              'kind': 'work',
              'visibility': 'event_attendees',
              'data': {
                'items': [
                  {'title': 'Founder', 'place': 'BIGSHOR', 'years': '2024 to now'},
                  {'title': 'Designer', 'company': 'Acme', 'from': '2021'},
                ],
              },
            },
          ]),
      myTicketsProvider.overrideWith((ref) async => tickets ?? [sampleTicket('1a2b0000-0000-0000-0000-000000003c4d'), sampleTicket('2a2b0000-0000-0000-0000-000000003c4e')]),
      ticketQrProvider.overrideWith((ref, id) async => 'bigshor.$id.signed'),
      connectionsProvider.overrideWith((ref) async => [
            {'id': 'c1', 'status': 'accepted', 'requester_id': me, 'addressee_id': 'u2', 'requester': person(me, 'Amir Ali'), 'addressee': person('u2', 'Asha Rao', 'Community builder')},
            {'id': 'c2', 'status': 'pending', 'requester_id': me, 'addressee_id': 'u3', 'requester': person(me, 'Amir Ali'), 'addressee': person('u3', 'Ravi Kumar', 'Product designer')},
          ]),
      inboxProvider.overrideWith((ref) async => [
            {'conversation_id': 'k1', 'kind': 'direct', 'title': 'Asha Rao', 'other_id': 'u2', 'last_body': 'See you at the door?', 'last_at': iso(const Duration(minutes: -4)), 'unread': 2},
            {'conversation_id': 'k2', 'kind': 'event_group', 'event_id': 'e1', 'title': 'Monsoon Beats Live', 'last_body': 'Is there parking?', 'last_at': iso(const Duration(hours: -26)), 'unread': 0},
          ]),
      notificationsProvider.overrideWith((ref) async => [
            {'id': 'n1', 'kind': 'event_updated', 'payload': {'event_id': 'e1', 'title': 'Monsoon Beats Live', 'time_changed': true, 'starts_at': iso(const Duration(days: 9))}, 'read_at': iso(Duration.zero), 'created_at': iso(const Duration(hours: -3))},
            {'id': 'n2', 'kind': 'booking_confirmed', 'payload': {'event_id': 'e1'}, 'read_at': iso(Duration.zero), 'created_at': iso(const Duration(days: -2))},
          ]),
      ordersProvider.overrideWith((ref) async => [
            {
              'id': 'abcdef12-0000-0000-0000-000000000000',
              'status': 'partially_refunded',
              'subtotal_paise': 99800,
              'discount_paise': 0,
              'convenience_fee_paise': 1996,
              'fee_tax_paise': 358,
              'total_paise': 102154,
              'paid_at': iso(const Duration(days: -2)),
              'created_at': iso(const Duration(days: -2)),
              'events': {'title': 'Monsoon Beats Live'},
              'order_items': [
                {'quantity': 2, 'unit_price_paise': 49900, 'ticket_tiers': {'name': 'General'}},
              ],
              'refunds': [
                {'id': 'r', 'amount_paise': 49900, 'status': 'processed', 'created_at': iso(const Duration(days: -1))},
              ],
            },
          ]),
    ];
