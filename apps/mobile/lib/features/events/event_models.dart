/// Plain data classes read from Supabase rows. Money is in paise.
class TicketTier {
  const TicketTier({
    required this.id,
    required this.name,
    required this.pricePaise,
    required this.remaining,
    required this.maxPerOrder,
    this.description,
  });

  final String id;
  final String name;
  final String? description;
  final int pricePaise;
  final int remaining;
  final int maxPerOrder;

  bool get soldOut => remaining <= 0;

  factory TicketTier.fromRow(Map<String, dynamic> r) => TicketTier(
        id: r['id'] as String,
        name: r['name'] as String,
        description: r['description'] as String?,
        pricePaise: r['price_paise'] as int,
        remaining: (r['quantity'] as int) - (r['sold'] as int),
        maxPerOrder: r['max_per_order'] as int,
      );
}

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

  /// Lowest price among tiers still on sale, or null if everything is sold out.
  int? get fromPricePaise {
    final onSale = tiers.where((t) => !t.soldOut).map((t) => t.pricePaise).toList()..sort();
    return onSale.isEmpty ? null : onSale.first;
  }

  bool get isCancelled => status == 'cancelled';
  bool get isPast => endsAt.isBefore(DateTime.now());
  bool get attendeeListEnabled => communitySettings['attendee_list'] != false;
  bool get chatOpen => (communitySettings['chat'] ?? 'open') == 'open';

  static const selectColumns =
      'id, title, summary, description, cover_url, starts_at, ends_at, status, mode, city, community_settings, '
      'organizer_id, venues(name, address), organizers(name), '
      'ticket_tiers(id, name, description, price_paise, quantity, sold, max_per_order, sort)';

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
