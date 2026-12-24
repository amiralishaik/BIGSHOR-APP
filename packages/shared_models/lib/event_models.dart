import 'package:bigshor_localization/words.dart';

/// Plain data classes read from Supabase rows. Money is in paise.
class TicketTier {
  const TicketTier({
    required this.id,
    required this.name,
    required this.pricePaise,
    required this.remaining,
    required this.maxPerOrder,
    this.description,
    this.salesStart,
    this.salesEnd,
  });

  final String id;
  final String name;
  final String? description;
  final int pricePaise;
  final int remaining;
  final int maxPerOrder;

  final DateTime? salesStart;
  final DateTime? salesEnd;

  bool get soldOut => remaining <= 0;
  bool get notStarted => salesStart != null && DateTime.now().isBefore(salesStart!);
  bool get salesOver => salesEnd != null && DateTime.now().isAfter(salesEnd!);
  bool get onSale => !soldOut && !notStarted && !salesOver;

  /// Worth warning about: 10 or fewer left.
  bool get runningLow => onSale && remaining <= 10;

  factory TicketTier.fromRow(Map<String, dynamic> r) => TicketTier(
        id: r['id'] as String,
        name: r['name'] as String,
        description: r['description'] as String?,
        pricePaise: r['price_paise'] as int,
        remaining: (r['quantity'] as int) - (r['sold'] as int),
        maxPerOrder: r['max_per_order'] as int,
        salesStart: DateTime.tryParse((r['sales_start'] as String?) ?? ''),
        salesEnd: DateTime.tryParse((r['sales_end'] as String?) ?? ''),
      );
}

/// Why someone can or can't book right now.
enum SaleState { onSale, notStarted, over, soldOut, cancelled, ended }

class EventSummary {
  const EventSummary({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    required this.mode,
    required this.tiers,
    this.summary,
    this.description,
    this.coverUrl,
    this.city,
    this.venueName,
    this.venueAddress,
    this.organizerName,
    this.organizerId,
    this.communitySettings = const {},
    this.refundPolicy = const {},
    this.category,
    this.isFeatured = false,
    this.cancelledReason,
    this.latitude,
    this.longitude,
    this.publishedAt,
    this.categorySlug,
  });

  final String id;
  final String title;
  final String? summary;
  final String? description;
  final String? coverUrl;
  final DateTime startsAt;
  final DateTime endsAt;
  final String status;
  final String mode;
  final String? city;
  final String? venueName;
  final String? venueAddress;
  final String? organizerName;
  final String? organizerId;
  final List<TicketTier> tiers;
  final Map<String, dynamic> communitySettings;
  final Map<String, dynamic> refundPolicy;
  final String? category;
  final bool isFeatured;
  final String? cancelledReason;
  final double? latitude;
  final double? longitude;
  final DateTime? publishedAt;
  final String? categorySlug;

  bool get isOnline => mode == 'online';

  /// "The Hangar, Bengaluru", or "Online".
  String get placeLine => isOnline ? words.eventModelsOnline : [?venueName, ?city].join(', ');

  SaleState get saleState {
    if (isCancelled) return SaleState.cancelled;
    if (isPast) return SaleState.ended;
    if (tiers.any((t) => t.onSale)) return SaleState.onSale;
    if (tiers.any((t) => t.notStarted && !t.soldOut)) return SaleState.notStarted;
    if (tiers.any((t) => t.salesOver && !t.soldOut)) return SaleState.over;
    return SaleState.soldOut;
  }

  /// Lowest price among tiers on sale now, or null if nothing can be bought.
  int? get fromPricePaise {
    final onSale = tiers.where((t) => t.onSale).map((t) => t.pricePaise).toList()..sort();
    return onSale.isEmpty ? null : onSale.first;
  }

  /// Tickets left across every type that's on sale.
  int get ticketsLeft => tiers.where((t) => t.onSale).fold(0, (n, t) => n + t.remaining);

  /// Started and not finished.
  bool get isLive => !isCancelled && !isPast && startsAt.isBefore(DateTime.now());

  /// Listed in the last three days.
  bool get isNew => publishedAt != null && DateTime.now().difference(publishedAt!) < const Duration(days: 3);

  bool get isCancelled => status == 'cancelled';
  bool get isPast => endsAt.isBefore(DateTime.now());
  bool get attendeeListEnabled => communitySettings['attendee_list'] != false;
  bool get chatOpen => (communitySettings['chat'] ?? 'open') == 'open';

  static const selectColumns =
      'id, title, summary, description, cover_url, starts_at, ends_at, status, mode, city, community_settings, '
      'organizer_id, is_featured, refund_policy, cancelled_reason, venues(name, address, latitude, longitude), organizers(name), categories(name, slug), published_at, '
      'ticket_tiers(id, name, description, price_paise, quantity, sold, max_per_order, sales_start, sales_end, sort)';

  factory EventSummary.fromRow(Map<String, dynamic> r) {
    final venue = r['venues'] as Map<String, dynamic>?;
    final org = r['organizers'] as Map<String, dynamic>?;
    final tiers = ((r['ticket_tiers'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .toList()
      ..sort((a, b) => ((a['sort'] as int?) ?? 0).compareTo((b['sort'] as int?) ?? 0));
    return EventSummary(
      id: r['id'] as String,
      title: r['title'] as String,
      summary: r['summary'] as String?,
      description: r['description'] as String?,
      coverUrl: r['cover_url'] as String?,
      startsAt: DateTime.parse(r['starts_at'] as String),
      endsAt: DateTime.parse(r['ends_at'] as String),
      status: r['status'] as String,
      mode: r['mode'] as String,
      city: r['city'] as String?,
      venueName: venue?['name'] as String?,
      venueAddress: venue?['address'] as String?,
      organizerName: org?['name'] as String?,
      organizerId: r['organizer_id'] as String?,
      tiers: tiers.map(TicketTier.fromRow).toList(),
      communitySettings: (r['community_settings'] as Map<String, dynamic>?) ?? const {},
      refundPolicy: (r['refund_policy'] as Map<String, dynamic>?) ?? const {},
      category: (r['categories'] as Map<String, dynamic>?)?['name'] as String?,
      isFeatured: (r['is_featured'] as bool?) ?? false,
      cancelledReason: r['cancelled_reason'] as String?,
      latitude: (venue?['latitude'] as num?)?.toDouble(),
      longitude: (venue?['longitude'] as num?)?.toDouble(),
      publishedAt: DateTime.tryParse((r['published_at'] as String?) ?? ''),
      categorySlug: (r['categories'] as Map<String, dynamic>?)?['slug'] as String?,
    );
  }
}

/// What the buyer picked on the Tickets tab, sent to the checkout-create function.
class Selection {
  const Selection(this.quantities);
  final Map<String, int> quantities; // tier id -> count

  int get count => quantities.values.fold(0, (a, b) => a + b);

  int subtotalPaise(List<TicketTier> tiers) =>
      tiers.fold(0, (sum, t) => sum + t.pricePaise * (quantities[t.id] ?? 0));

  List<Map<String, dynamic>> toItems() => [
        for (final e in quantities.entries)
          if (e.value > 0) {'tier_id': e.key, 'quantity': e.value},
      ];
}
