import 'package:material_ui/material_ui.dart';

import '../theme/tokens.g.dart';

/// Material window size classes, by width in logical pixels.
enum WindowSize {
  /// Phones: under 600.
  compact,

  /// Unfolded phones and small tablets: 600 to 839.
  medium,

  /// Tablets, desktop and web: 840 and up.
  expanded;

  static WindowSize of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w < 600 ? compact : (w < 840 ? medium : expanded);
  }
}

class AdaptiveDestination {
  const AdaptiveDestination({required this.icon, required this.selectedIcon, required this.label, this.badge = 0});
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Unread items to show on the icon. 0 hides the badge.
  final int badge;

  Widget _icon(IconData i) => badge == 0 ? Icon(i) : Badge.count(count: badge, child: Icon(i));
}

/// The app's tab shell. Phones get a floating pill-shaped bottom bar over the content;
/// wider windows get a navigation rail on the left (extended with labels from 840).
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.destinations,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<AdaptiveDestination> destinations;
  final Widget body;


  @override
  Widget build(BuildContext context) {
    final size = WindowSize.of(context);
    if (size == WindowSize.compact) {
      return Scaffold(body: body, bottomNavigationBar: _FloatingBar(this));
    }
    final theme = Theme.of(context);
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              extended: size == WindowSize.expanded,
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              labelType: size == WindowSize.expanded ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: BsSpace.lg),
                child: Text('B', style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary)),
              ),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(icon: d._icon(d.icon), selectedIcon: d._icon(d.selectedIcon), label: Text(d.label)),
              ],
            ),
          ),
          VerticalDivider(width: 1, color: theme.colorScheme.outline),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _FloatingBar extends StatelessWidget {
  const _FloatingBar(this.s);
  final AdaptiveScaffold s;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The bar is always dark so it reads over any content, with the light indigo indicator.
    const indicator = BsDarkColors.primary;
    final barColor = dark ? const Color(0xFF26253A) : BsLightColors.textPrimary;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(BsSpace.md, 0, BsSpace.md, BsSpace.md),
      child: Material(
        color: barColor,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 68,
            backgroundColor: Colors.transparent,
            indicatorColor: indicator,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
            iconTheme: WidgetStateProperty.resolveWith(
              (st) => IconThemeData(color: st.contains(WidgetState.selected) ? BsDarkColors.background : BsDarkColors.textSecondary),
            ),
          ),
          child: NavigationBar(
            selectedIndex: s.selectedIndex,
            onDestinationSelected: s.onSelect,
            destinations: [
              for (final d in s.destinations)
                NavigationDestination(icon: d._icon(d.icon), selectedIcon: d._icon(d.selectedIcon), label: d.label, tooltip: d.label),
            ],
          ),
        ),
      ),
    );
  }
}
