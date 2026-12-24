import 'package:material_ui/material_ui.dart';

import 'package:bigshor_localization/content.g.dart';
import 'package:bigshor_localization/words.dart';

typedef CategoryLook = ({String label, String slug, IconData icon, RoundedPolygon shape, Color color});

/// How each category looks. The slugs match the database and the guides in packages/content.
List<CategoryLook> get categoryLooks => [
  (label: words.categoriesConcerts, slug: 'concerts', icon: Icons.music_note_rounded, shape: MaterialShapes.cookie6Sided, color: const Color(0xFF3B2FD9)),
  (label: words.categoriesComedy, slug: 'comedy', icon: Icons.sentiment_very_satisfied_rounded, shape: MaterialShapes.clover4Leaf, color: const Color(0xFFE8473B)),
  (label: words.categoriesBusiness, slug: 'business', icon: Icons.handshake_rounded, shape: MaterialShapes.gem, color: const Color(0xFF7B3FE4)),
  (label: words.categoriesWorkshops, slug: 'workshops', icon: Icons.auto_awesome_rounded, shape: MaterialShapes.pill, color: const Color(0xFFC77A00)),
  (label: words.categoriesMeetups, slug: 'meetups', icon: Icons.groups_rounded, shape: MaterialShapes.sunny, color: const Color(0xFF0B7FA3)),
  (label: words.categoriesSports, slug: 'sports', icon: Icons.sports_soccer_rounded, shape: MaterialShapes.arch, color: const Color(0xFF1F9D55)),
  (label: words.categoriesOutdoors, slug: 'outdoors', icon: Icons.terrain_rounded, shape: MaterialShapes.clover4Leaf, color: const Color(0xFF3B2FD9)),
  (label: words.categoriesExhibitions, slug: 'exhibitions', icon: Icons.museum_rounded, shape: MaterialShapes.cookie6Sided, color: const Color(0xFFE8473B)),
  (label: words.categoriesTechnology, slug: 'technology', icon: Icons.memory_rounded, shape: MaterialShapes.gem, color: const Color(0xFF0B7FA3)),
  (label: words.categoriesFood, slug: 'food-and-drink', icon: Icons.restaurant_rounded, shape: MaterialShapes.sunny, color: const Color(0xFFC2410C)),
  (label: words.categoriesTheatre, slug: 'theatre-and-dance', icon: Icons.theater_comedy_rounded, shape: MaterialShapes.arch, color: const Color(0xFF9D1F6A)),
  (label: words.categoriesWellness, slug: 'health-and-wellness', icon: Icons.self_improvement_rounded, shape: MaterialShapes.pill, color: const Color(0xFF1F7A5C)),
  (label: words.categoriesFestivals, slug: 'festivals', icon: Icons.celebration_rounded, shape: MaterialShapes.clover4Leaf, color: const Color(0xFFB45309)),
  (label: words.categoriesBooks, slug: 'books-and-talks', icon: Icons.menu_book_rounded, shape: MaterialShapes.cookie6Sided, color: const Color(0xFF4F46A5)),
];

typedef CategoryGuide = ({String slug, String name, String line, String expect, List<String> bring, String firstTime});
typedef CityGuide = ({String slug, String name, String gettingAround, String weather});

CategoryGuide? categoryGuide({String? slug, String? name}) =>
    BsContent.categoryGuides.where((g) => g.slug == slug || (name != null && g.name.toLowerCase() == name.toLowerCase())).firstOrNull;

/// The guide for a city. The old names people still use find it too.
CityGuide? cityGuide(String? city) {
  final c = city?.trim().toLowerCase() ?? '';
  final name = const {'bangalore': 'bengaluru', 'bombay': 'mumbai', 'new delhi': 'delhi', 'madras': 'chennai', 'calcutta': 'kolkata'}[c] ?? c;
  return BsContent.cityGuides.where((g) => g.slug == name).firstOrNull;
}
